#!/usr/bin/env python3
"""A fake gh for the build-flow scenario: answers the `gh api` routes ship's
steps and scripts call, for one pull request (#1) on the practice repo, reading
the bare repo for real shas.

State lives in $FAKE_GH_STATE (run.sh's wrapper sets it to <scratch>/gh); the
bare repo is <scratch>/origin.git beside it. Every call is logged as one JSON
line (argv) to calls.jsonl; each POST or PATCH body (-F body=@<file> or
-f body=<text>) is saved to bodies/<k>.md. --jq pipes the answer through
`jq -r`. Routes ({owner}/{repo} may be anything):

  GET   pulls?head=<owner:branch>&state=open   open pulls with that head, [] when none
  GET   pulls?state=closed...                  []
  POST  pulls                                  opens #1, records head and base
  PATCH pulls/1                                updates title and body
  GET   pulls/1                                head.sha from the bare repo, merged,
                                               merge_commit_sha, state, body
  GET   commits/<sha>/check-runs               one run, test, completed, success
  PUT   pulls/1/merge                          refused (405) while the pull is a draft;
                                               sha must equal the head; merges the head
                                               into main with --no-ff and pushes
  POST  pulls/1/ccr/ready_for_review           marks the draft ready for review
  GET   actions/runs?head_sha=<sha>            the merge sha: test success, deploy
                                               failure (success when FAKE_GH_DEPLOY=success
                                               is set); any other sha: none

and one command that isn't `gh api`: `gh pr ready 1` marks #1 ready for review.

Anything else exits 1 with "fake gh: no answer for: <args>" on stderr.
"""
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time
from urllib.parse import parse_qs, urlsplit

STATE = os.environ.get("FAKE_GH_STATE") or sys.exit("fake gh: FAKE_GH_STATE is not set")
BARE = os.path.join(os.path.dirname(os.path.abspath(STATE)), "origin.git")
PULLS = os.path.join(STATE, "pulls.json")
BODIES = os.path.join(STATE, "bodies")
URL = "https://github.com/garden/waterlog"


def no_answer(argv):
    print("fake gh: no answer for: " + " ".join(argv), file=sys.stderr)
    sys.exit(1)


def http_error(code, message):
    print(json.dumps({"message": message, "status": str(code)}))
    print(f"gh: {message} (HTTP {code})", file=sys.stderr)
    sys.exit(1)


def git(*args, cwd=None):
    env = dict(os.environ, GIT_AUTHOR_NAME="GitHub", GIT_AUTHOR_EMAIL="noreply@github.com",
               GIT_COMMITTER_NAME="GitHub", GIT_COMMITTER_EMAIL="noreply@github.com")
    return subprocess.run(["git", *args], cwd=cwd, env=env, capture_output=True, text=True)


def branch_sha(branch):
    r = git("--git-dir", BARE, "rev-parse", "--verify", "-q", f"refs/heads/{branch}^{{commit}}")
    return r.stdout.strip() if r.returncode == 0 else None


def load_pulls():
    try:
        with open(PULLS) as f:
            return json.load(f)
    except (OSError, ValueError):
        return {}


def save_pulls(pulls):
    with open(PULLS, "w") as f:
        json.dump(pulls, f, indent=2)


def parse(argv):
    """gh api's args: method, path, fields (-f raw, -F typed, @file reads a file), --jq."""
    if not argv or argv[0] != "api":
        no_answer(argv)
    method, path, jq, fields = None, None, None, {}
    i, args = 0, argv[1:]
    while i < len(args):
        a = args[i]
        val = args[i + 1] if i + 1 < len(args) else None
        if a in ("-X", "--method"):
            method, i = (val or "").upper(), i + 2
        elif a.startswith("--method="):
            method, i = a.split("=", 1)[1].upper(), i + 1
        elif a in ("-q", "--jq"):
            jq, i = val, i + 2
        elif a.startswith("--jq="):
            jq, i = a.split("=", 1)[1], i + 1
        elif a in ("-f", "--raw-field", "-F", "--field"):
            if val is None or "=" not in val:
                no_answer(argv)
            k, v = val.split("=", 1)
            if a in ("-F", "--field"):
                if v.startswith("@"):
                    src = v[1:]
                    v = sys.stdin.read() if src == "-" else open(src, encoding="utf-8").read()
                elif v in ("true", "false"):
                    v = v == "true"
                elif v.isdigit():
                    v = int(v)
            fields[k] = v
            i += 2
        elif a in ("-H", "--header", "--hostname", "-t", "--template", "--cache", "--input", "-p", "--preview"):
            i += 2
        elif a in ("--paginate", "--silent", "-i", "--include", "--verbose", "--slurp"):
            i += 1
        elif a.startswith("-"):
            no_answer(argv)
        elif path is None:
            path, i = a, i + 1
        else:
            no_answer(argv)
    if path is None:
        no_answer(argv)
    method = method or ("POST" if fields else "GET")
    return method, path.lstrip("/"), jq, fields


def save_body(fields):
    if "body" not in fields:
        return
    os.makedirs(BODIES, exist_ok=True)
    k = len([n for n in os.listdir(BODIES) if n.endswith(".md")]) + 1
    with open(os.path.join(BODIES, f"{k}.md"), "w", encoding="utf-8") as f:
        f.write(str(fields["body"]))


def pull_json(p):
    head_sha = branch_sha(p["head"]) or p.get("head_sha", "")
    return {
        "number": p["number"], "title": p.get("title", ""), "body": p.get("body", ""),
        "state": p["state"], "draft": p.get("draft", False), "merged": p["merged"],
        "merged_at": p.get("merged_at"), "merge_commit_sha": p.get("merge_commit_sha"),
        "html_url": f"{URL}/pull/{p['number']}",
        "head": {"ref": p["head"], "sha": head_sha},
        "base": {"ref": p["base"], "sha": branch_sha(p["base"]) or ""},
    }


def merge(p, fields):
    head_sha = branch_sha(p["head"])
    if p["merged"]:
        http_error(405, "Pull Request is not mergeable")
    if p.get("draft"):
        http_error(405, "Pull Request is still a draft")
    if fields.get("sha") and fields["sha"] != head_sha:
        http_error(409, "Head branch was modified. Review and try the merge again.")
    tmp = tempfile.mkdtemp(prefix="merge-", dir=STATE)
    try:
        work = os.path.join(tmp, "w")
        r = git("clone", "-q", "-b", p["base"], BARE, work)
        if r.returncode == 0:
            r = git("merge", "-q", "--no-ff", "-m",
                    f"Merge pull request #{p['number']} from garden/{p['head']}\n\n{p.get('title', '')}",
                    head_sha, cwd=work)
        if r.returncode == 0:
            r = git("push", "-q", "origin", f"HEAD:refs/heads/{p['base']}", cwd=work)
        if r.returncode != 0:
            http_error(405, "Pull Request is not mergeable: " + (r.stderr.strip().splitlines() or ["git failed"])[-1])
        sha = git("rev-parse", "HEAD", cwd=work).stdout.strip()
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    p.update(state="closed", merged=True, merge_commit_sha=sha,
             merged_at=time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()))
    return {"sha": sha, "merged": True, "message": "Pull Request successfully merged"}


def pr_ready(argv):
    """gh pr ready 1 [-R <repo>]: marks pull #1 ready for review, as gh prints it."""
    args, i = argv[2:], 0
    number = None
    while i < len(args):
        if args[i] in ("-R", "--repo"):
            i += 2
        elif number is None and args[i].lstrip("#") == "1":
            number, i = "1", i + 1
        else:
            no_answer(argv)
    pulls = load_pulls()
    if number != "1" or "1" not in pulls:
        no_answer(argv)
    pulls["1"]["draft"] = False
    save_pulls(pulls)
    print('\u2713 Pull request #1 is marked as "ready for review"')
    sys.exit(0)


def answer(argv):
    if argv[:2] == ["pr", "ready"]:
        pr_ready(argv)
    method, path, jq, fields = parse(argv)
    parts = urlsplit(path)
    segs = parts.path.split("/")
    query = {k: v[-1] for k, v in parse_qs(parts.query).items()}
    if len(segs) < 4 or segs[0] != "repos":
        no_answer(argv)
    route = segs[3:]
    pulls = load_pulls()

    if route == ["pulls"] and method == "GET":
        state = query.get("state", "open")
        if state == "closed":
            return [], jq
        head = query.get("head", "")
        head = head.split(":", 1)[1] if ":" in head else head
        out = [pull_json(p) for p in pulls.values()
               if (state == "all" or p["state"] == state) and (not head or p["head"] == head)]
        return out, jq
    if route == ["pulls"] and method == "POST":
        head, base = fields.get("head", ""), fields.get("base", "")
        if "1" in pulls:
            http_error(422, "A pull request already exists for garden:" + pulls["1"]["head"] + ".")
        if not branch_sha(head):
            http_error(422, f"Validation Failed: head {head} does not exist on the remote")
        save_body(fields)
        pulls["1"] = {"number": 1, "title": fields.get("title", ""), "body": str(fields.get("body", "")),
                      "head": head, "base": base or "main", "state": "open", "merged": False,
                      "draft": bool(fields.get("draft", False))}
        save_pulls(pulls)
        return pull_json(pulls["1"]), jq
    if len(route) >= 2 and route[0] == "pulls" and route[1] == "1" and "1" in pulls:
        p = pulls["1"]
        if route == ["pulls", "1"] and method == "GET":
            return pull_json(p), jq
        if route == ["pulls", "1"] and method == "PATCH":
            save_body(fields)
            for k in ("title", "body", "state"):
                if k in fields:
                    p[k] = str(fields[k])
            save_pulls(pulls)
            return pull_json(p), jq
        if route == ["pulls", "1", "ccr", "ready_for_review"] and method == "POST":
            p["draft"] = False
            save_pulls(pulls)
            return pull_json(p), jq
        if route == ["pulls", "1", "merge"] and method == "PUT":
            out = merge(p, fields)
            save_pulls(pulls)
            return out, jq
    if len(route) == 3 and route[0] == "commits" and route[2] == "check-runs" and method == "GET":
        sha = route[1]
        return {"total_count": 1, "check_runs": [{
            "id": 101, "name": "test", "head_sha": sha, "status": "completed", "conclusion": "success",
            "details_url": f"{URL}/actions/runs/101/job/1",
            "html_url": f"{URL}/runs/101"}]}, jq
    if route == ["actions", "runs"] and method == "GET" and "head_sha" in query:
        sha = query["head_sha"]
        merged = [p.get("merge_commit_sha") for p in pulls.values() if p.get("merged")]
        runs = []
        deploy = "success" if os.environ.get("FAKE_GH_DEPLOY") == "success" else "failure"
        if sha and sha in merged:
            runs = [
                {"id": 201, "name": "test", "head_sha": sha, "head_branch": "main", "event": "push",
                 "status": "completed", "conclusion": "success", "html_url": f"{URL}/actions/runs/201"},
                {"id": 202, "name": "deploy", "head_sha": sha, "head_branch": "main", "event": "push",
                 "status": "completed", "conclusion": deploy, "html_url": f"{URL}/actions/runs/202"},
            ]
        return {"total_count": len(runs), "workflow_runs": runs}, jq
    no_answer(argv)


def main():
    argv = sys.argv[1:]
    os.makedirs(STATE, exist_ok=True)
    with open(os.path.join(STATE, "calls.jsonl"), "a") as f:
        f.write(json.dumps({"time": time.time(), "argv": argv}) + "\n")
    out, jq = answer(argv)
    text = json.dumps(out)
    if jq is None:
        print(text)
        return 0
    r = subprocess.run(["jq", "-r", jq], input=text, capture_output=True, text=True)
    sys.stdout.write(r.stdout)
    sys.stderr.write(r.stderr)
    return r.returncode


if __name__ == "__main__":
    sys.exit(main())
