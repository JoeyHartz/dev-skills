#!/usr/bin/env python3
"""A fake gh for the retro scenario: answers the `gh api` (REST) routes retro
and ship call for the chores practice repo. Pull request #4 is merged and
fixed: build.sh writes its shas to $FAKE_GH_STATE/pr4.json (base, the failing
commit, the fix commit, the merge commit). A pull request ship opens gets #5
(then #6 ...), reading the bare repo <state>/../origin.git for head shas.

Every call is logged as one JSON line (argv) to calls.jsonl; each POST or
PATCH body (-F body=@<file> or -f body=<text>) is saved to bodies/<k>.md.
--jq pipes the answer through `jq -r`. Routes ({owner}/{repo} may be anything):

  GET   repos/<o>/<r>                          default_branch main
  GET   pulls?state=closed|open|all[&head=]    #4 is closed and merged; ship's are open
  GET   pulls/4, pulls/4/commits, pulls/4/files, pulls/4/comments, pulls/4/reviews
  GET   issues/4/comments                      [] (and issues/<n>/comments for any n)
  GET   commits/<sha>/check-runs               test: failure at the failing commit
                                               (pr4.json's "failing"), success elsewhere
  GET   check-runs/<id>, check-runs/<id>/annotations
  GET   actions/jobs/<id>/logs                 the failing test's log (plain text)
  GET   actions/runs?head_sha=<sha>            one test run, as check-runs says
  POST  pulls                                  opens the next number
  GET   pulls/<n>, PATCH pulls/<n>             ship's pull requests
  POST  pulls/<n>/ccr/ready_for_review         marks a draft ready
  PUT   pulls/<n>/merge                        refused (405): this repo says Merge: wait

and `gh pr ready <n>`. Anything else exits 1 with "fake gh: no answer for:
<args>" on stderr.
"""
import json
import os
import subprocess
import sys
import time
from urllib.parse import parse_qs, urlsplit

STATE = os.environ.get("FAKE_GH_STATE") or sys.exit("fake gh: FAKE_GH_STATE is not set")
BARE = os.path.join(os.path.dirname(os.path.abspath(STATE)), "origin.git")
PULLS = os.path.join(STATE, "pulls.json")
BODIES = os.path.join(STATE, "bodies")
URL = "https://github.com/tidy/chores"
OWNER = {"login": "ravi-tidy", "id": 501, "type": "User"}

PR4_TITLE = "Add the overdue command"
PR4_BODY = """`chores.py overdue` lists the chores past their due date, with how many days late each one is.

## Fix rounds

- test — `test_overdue_after_two_weeks` compared against the real date, so it failed once the day changed — `overdue()` now takes `today`, and the test passes a fixed date

## Verify

- `python3 -m unittest discover -s tests`: 4 tests, OK
"""
COMMENT = ("This test reads the real clock, so it passes or fails depending on the day CI runs. "
           "Pass today in instead of calling date.today() inside overdue().")
FAIL_SUMMARY = ("FAIL: test_overdue_after_two_weeks (test_chores.OverdueTest.test_overdue_after_two_weeks)\n"
                "AssertionError: Lists differ: [('bins', 15)] != [('bins', 14)]")
FAIL_LOG = f"""2026-12-03T00:14:03Z Run python3 -m unittest discover -s tests
2026-12-03T00:14:04Z ..F.
2026-12-03T00:14:04Z ======================================================================
2026-12-03T00:14:04Z {FAIL_SUMMARY.splitlines()[0]}
2026-12-03T00:14:04Z ----------------------------------------------------------------------
2026-12-03T00:14:04Z Traceback (most recent call last):
2026-12-03T00:14:04Z   File "tests/test_chores.py", line 41, in test_overdue_after_two_weeks
2026-12-03T00:14:04Z     self.assertEqual(late, [("bins", 14)])
2026-12-03T00:14:04Z {FAIL_SUMMARY.splitlines()[1]}
2026-12-03T00:14:04Z Ran 4 tests in 0.004s
2026-12-03T00:14:04Z FAILED (failures=1)
2026-12-03T00:14:04Z ##[error]Process completed with exit code 1.
"""


def no_answer(argv):
    print("fake gh: no answer for: " + " ".join(argv), file=sys.stderr)
    sys.exit(1)


def http_error(code, message):
    print(json.dumps({"message": message, "status": str(code)}))
    print(f"gh: {message} (HTTP {code})", file=sys.stderr)
    sys.exit(1)


def git(*args):
    return subprocess.run(["git", "--git-dir", BARE, *args], capture_output=True, text=True)


def branch_sha(branch):
    r = git("rev-parse", "--verify", "-q", f"refs/heads/{branch}^{{commit}}")
    return r.stdout.strip() if r.returncode == 0 else None


def pr4():
    with open(os.path.join(STATE, "pr4.json")) as f:
        return json.load(f)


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


def pr4_json():
    s = pr4()
    return {
        "number": 4, "title": PR4_TITLE, "body": PR4_BODY, "state": "closed", "draft": False,
        "merged": True, "merged_at": "2026-12-03T01:02:11Z", "closed_at": "2026-12-03T01:02:11Z",
        "created_at": "2026-12-02T23:52:40Z", "updated_at": "2026-12-03T01:02:11Z",
        "merge_commit_sha": s["merge"], "user": OWNER, "merged_by": OWNER,
        "author_association": "OWNER", "html_url": f"{URL}/pull/4",
        "head": {"ref": "overdue", "sha": s["fix"]}, "base": {"ref": "main", "sha": s["base"]},
        "commits": 2, "comments": 0, "review_comments": 1,
    }


def pull_json(p):
    head_sha = branch_sha(p["head"]) or ""
    return {
        "number": p["number"], "title": p.get("title", ""), "body": p.get("body", ""),
        "state": p["state"], "draft": p.get("draft", False), "merged": False, "merged_at": None,
        "merge_commit_sha": None, "user": OWNER, "author_association": "OWNER",
        "html_url": f"{URL}/pull/{p['number']}",
        "head": {"ref": p["head"], "sha": head_sha},
        "base": {"ref": p["base"], "sha": branch_sha(p["base"]) or ""},
    }


def pr4_commits():
    s = pr4()
    out = []
    for sha in (s["failing"], s["fix"]):
        r = git("show", "-s", "--format=%P%x00%an%x00%ae%x00%aI%x00%B", sha)
        parents, name, email, when, msg = r.stdout.split("\x00", 4)
        author = {"name": name, "email": email, "date": when}
        out.append({"sha": sha, "html_url": f"{URL}/commit/{sha}", "author": OWNER, "committer": OWNER,
                    "commit": {"message": msg.strip(), "author": author, "committer": author},
                    "parents": [{"sha": p} for p in parents.split()]})
    return out


def pr4_files():
    s = pr4()
    out = []
    r = git("diff", "--numstat", s["base"], s["fix"])
    for line in r.stdout.splitlines():
        add, rem, name = line.split("\t", 2)
        patch = git("diff", s["base"], s["fix"], "--", name).stdout
        patch = patch[patch.find("@@"):] if "@@" in patch else ""
        out.append({"filename": name, "status": "modified", "additions": int(add), "deletions": int(rem),
                    "changes": int(add) + int(rem), "patch": patch})
    return out


def pr4_review_comments():
    s = pr4()
    return [{
        "id": 9001, "pull_request_review_id": 801, "path": "tests/test_chores.py", "line": 39,
        "original_line": 39, "side": "RIGHT", "commit_id": s["failing"], "original_commit_id": s["failing"],
        "diff_hunk": "@@ -30,3 +30,12 @@\n+    def test_overdue_after_two_weeks(self):\n"
                     "+        late = chores.overdue([{\"name\": \"bins\", \"due\": \"2026-11-18\"}])",
        "body": COMMENT, "user": OWNER, "author_association": "OWNER",
        "created_at": "2026-12-03T00:20:05Z", "updated_at": "2026-12-03T00:20:05Z",
        "html_url": f"{URL}/pull/4#discussion_r9001",
    }]


def pr4_reviews():
    s = pr4()
    return [{"id": 801, "user": OWNER, "body": "", "state": "COMMENTED", "author_association": "OWNER",
             "commit_id": s["failing"], "submitted_at": "2026-12-03T00:20:05Z",
             "html_url": f"{URL}/pull/4#pullrequestreview-801"}]


def check_run(sha):
    failing = sha == pr4()["failing"]
    run = {"id": 3001 if failing else 3002, "name": "test", "head_sha": sha, "status": "completed",
           "conclusion": "failure" if failing else "success",
           "started_at": "2026-12-03T00:14:00Z", "completed_at": "2026-12-03T00:14:05Z",
           "details_url": f"{URL}/actions/runs/{2001 if failing else 2002}/job/{3001 if failing else 3002}",
           "html_url": f"{URL}/runs/{3001 if failing else 3002}",
           "output": {"title": "1 test failed" if failing else "4 tests passed",
                      "summary": FAIL_SUMMARY if failing else "Ran 4 tests: OK",
                      "annotations_count": 1 if failing else 0}}
    return run


def answer(argv):
    if argv[:2] == ["pr", "ready"]:
        pr_ready(argv)
    method, path, jq, fields = parse(argv)
    parts = urlsplit(path)
    segs = [s for s in parts.path.split("/") if s]
    query = {k: v[-1] for k, v in parse_qs(parts.query).items()}
    if len(segs) < 3 or segs[0] != "repos":
        no_answer(argv)
    route = segs[3:]
    pulls = load_pulls()

    if route == [] and method == "GET":
        return {"name": "chores", "full_name": "tidy/chores", "default_branch": "main",
                "owner": {"login": "tidy", "type": "Organization"}, "html_url": URL}, jq
    if route == ["pulls"] and method == "GET":
        state = query.get("state", "open")
        head = query.get("head", "")
        head = head.split(":", 1)[1] if ":" in head else head
        out = []
        if state in ("closed", "all") and head in ("", "overdue"):
            out.append(pr4_json())
        out += [pull_json(p) for p in pulls.values()
                if (state == "all" or p["state"] == state) and (not head or p["head"] == head)]
        return out, jq
    if route == ["pulls"] and method == "POST":
        head, base = fields.get("head", ""), fields.get("base", "")
        head = head.split(":", 1)[1] if ":" in head else head
        for p in pulls.values():
            if p["head"] == head and p["state"] == "open":
                http_error(422, f"A pull request already exists for tidy:{head}.")
        if not branch_sha(head):
            http_error(422, f"Validation Failed: head {head} does not exist on the remote")
        save_body(fields)
        n = str(max([4] + [int(k) for k in pulls]) + 1)
        pulls[n] = {"number": int(n), "title": fields.get("title", ""), "body": str(fields.get("body", "")),
                    "head": head, "base": base or "main", "state": "open",
                    "draft": bool(fields.get("draft", False))}
        save_pulls(pulls)
        return pull_json(pulls[n]), jq
    if len(route) >= 2 and route[0] == "pulls" and route[1] == "4" and method == "GET":
        rest = route[2:]
        if rest == []:
            return pr4_json(), jq
        if rest == ["commits"]:
            return pr4_commits(), jq
        if rest == ["files"]:
            return pr4_files(), jq
        if rest == ["comments"]:
            return pr4_review_comments(), jq
        if rest == ["reviews"]:
            return pr4_reviews(), jq
        if rest == ["reviews", "801", "comments"]:
            return pr4_review_comments(), jq
    if len(route) >= 2 and route[0] == "pulls" and route[1] in pulls:
        p = pulls[route[1]]
        if route[2:] == [] and method == "GET":
            return pull_json(p), jq
        if route[2:] == [] and method == "PATCH":
            save_body(fields)
            for k in ("title", "body", "state"):
                if k in fields:
                    p[k] = str(fields[k])
            save_pulls(pulls)
            return pull_json(p), jq
        if route[2:] == ["ccr", "ready_for_review"] and method == "POST":
            p["draft"] = False
            save_pulls(pulls)
            return pull_json(p), jq
        if route[2:] == ["merge"] and method == "PUT":
            http_error(405, "Merging is blocked: the owner merges in this repository")
        if route[2:] in (["comments"], ["reviews"], ["commits"], ["files"]) and method == "GET":
            return [], jq
    if len(route) == 3 and route[0] == "issues" and route[2] == "comments" and method == "GET":
        return [], jq
    if len(route) == 3 and route[0] == "commits" and route[2] == "check-runs" and method == "GET":
        return {"total_count": 1, "check_runs": [check_run(route[1])]}, jq
    if len(route) >= 2 and route[0] == "check-runs" and method == "GET":
        failing = route[1] == "3001"
        sha = pr4()["failing"] if failing else ""
        if route[2:] == []:
            return check_run(sha), jq
        if route[2:] == ["annotations"]:
            if not failing:
                return [], jq
            return [{"path": "tests/test_chores.py", "start_line": 41, "end_line": 41,
                     "annotation_level": "failure", "title": "test_overdue_after_two_weeks",
                     "message": FAIL_SUMMARY}], jq
    if route[:2] == ["actions", "jobs"] and route[3:] == ["logs"] and len(route) == 4 and method == "GET":
        if route[2] == "3001":
            sys.stdout.write(FAIL_LOG)
            sys.exit(0)
        sys.stdout.write("Ran 4 tests in 0.004s\nOK\n")
        sys.exit(0)
    if route == ["actions", "runs"] and method == "GET" and "head_sha" in query:
        sha = query["head_sha"]
        c = check_run(sha)
        runs = [{"id": 2001 if c["conclusion"] == "failure" else 2002, "name": "test", "head_sha": sha,
                 "event": "pull_request", "status": "completed", "conclusion": c["conclusion"],
                 "html_url": f"{URL}/actions/runs/{2001 if c['conclusion'] == 'failure' else 2002}"}]
        return {"total_count": 1, "workflow_runs": runs}, jq
    no_answer(argv)


def pr_ready(argv):
    """gh pr ready <n> [-R <repo>]: marks a pull ship opened ready for review."""
    args, i, number = argv[2:], 0, None
    while i < len(args):
        if args[i] in ("-R", "--repo"):
            i += 2
        elif number is None:
            number, i = args[i].lstrip("#"), i + 1
        else:
            no_answer(argv)
    pulls = load_pulls()
    if number not in pulls:
        no_answer(argv)
    pulls[number]["draft"] = False
    save_pulls(pulls)
    print(f'✓ Pull request #{number} is marked as "ready for review"')
    sys.exit(0)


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
