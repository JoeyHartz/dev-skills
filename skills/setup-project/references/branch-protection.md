# Branch protection

Read this at setup-project's step 5. It holds the payload, the commands, how to read what GitHub sends back, and the web settings to give the owner when GitHub refuses the change. `gh api` fills `{owner}` and `{repo}` from the current repo, so show and run the commands with those placeholders as written; replace `<branch>` with the config's `Default branch`.

## 1. Read the current settings

```
gh api repos/{owner}/{repo}/branches/<branch>/protection
gh api repos/{owner}/{repo} --jq .allow_auto_merge
```

- **200:** the branch has protection. Note each setting it holds: `required_status_checks` (its `checks`, each a `context` name with its `app_id`, and `strict`), `required_pull_request_reviews`, `enforce_admins.enabled`, `restrictions`, `allow_force_pushes.enabled`, `allow_deletions.enabled`, and any other setting that is on, such as `required_linear_history`, `required_conversation_resolution` or `lock_branch`. `required_signatures` has its own endpoints, so the PUT leaves it as it is: show it as unchanged.
- **404 with `Branch not protected`:** the branch has no protection. Show required checks and required reviews as none, admins held to the same rules as off, and force pushes and deletion as allowed.
- **404 with `Not Found`, or 403:** the branch name is wrong, or this session can't read the settings. Check the branch name against `git ls-remote --symref origin HEAD`. When the name is right, treat it as a refusal (section 4).

Done when you hold every current setting, or know the branch has none, or have a refusal.

## 2. Build the proposal

Take the config's required checks as GitHub shows them: the same names ship reads, without notes such as "(the Check workflow)".

Confirm each name against the check runs and the commit statuses on the default branch's latest commit:

```
gh api "repos/{owner}/{repo}/commits/<branch>/check-runs?per_page=100" --jq '.check_runs[].name'
gh api "repos/{owner}/{repo}/commits/<branch>/status" --jq '.statuses[].context'
```

A name is confirmed when either list has it. A config name missing from both is flagged in the table for the owner. A wrong name blocks every merge, admins included; a matrix job, for example, reports `test (ubuntu-latest)`, not `test`. Recommend fixing the config's names first. When both lists are empty (a workflow that runs only on pull requests leaves no runs on the branch), say the names couldn't be confirmed.

The payload:

```json
{
  "required_status_checks": {"strict": false, "checks": [{"context": "<check>"}]},
  "enforce_admins": true,
  "required_pull_request_reviews": null,
  "restrictions": null,
  "allow_force_pushes": false,
  "allow_deletions": false
}
```

Add one `{"context": "<check>"}` entry per check. When the current protection already ties a check of the same name to an `app_id`, keep it in that check's entry: `{"context": "<check>", "app_id": <id>}`. Without one, GitHub picks the app that recently provided the check.

With no required checks in the config (`none` or empty), set `"required_status_checks": null` and keep the rest.

A PUT replaces the whole protection: any current setting the payload doesn't name is turned off. Show each one in the table as dropped. That includes required reviews, a required check the config doesn't list, a check's tie to an app, push restrictions and the other settings from section 1.

The table for the owner, one row per setting:

| Setting | Now | Proposed |
| --- | --- | --- |
| Required checks | <names with their app ids, or none> | <names from the config with kept app ids, each flagged when not seen on the branch, or none> |
| Branch must be up to date before merging | <on/off> | off |
| Required reviews | <count, or none> | none (dropped, when there were some) |
| Admins held to the same rules | <on/off> | on |
| Force pushes | <allowed/blocked> | blocked |
| Deletion | <allowed/blocked> | blocked |
| Auto-merge on the repo | <allowed/off> | allowed |
| <any other current setting> | on | dropped |

Leave out the last row when nothing else is dropped, and write "No current setting is dropped." under the table instead.

Done when the table covers every current setting and every proposed one.

## 3. Apply, after a yes

Run these only after the owner answers yes to "Apply these settings to <branch>, and allow auto-merge on the repo, now?"

```
gh api -X PUT repos/{owner}/{repo}/branches/<branch>/protection --input - <<'EOF' &&
<the payload from section 2>
EOF
gh api -X PATCH repos/{owner}/{repo} -F allow_auto_merge=true
```

The `&&` stops a refused PUT from still turning auto-merge on. It goes on the heredoc's first line, after `<<'EOF'`, not after the closing `EOF`.

Then run section 1's two commands again. The read-back matches when:

- `required_status_checks.checks` holds exactly the proposed names, each with the `app_id` that was kept, and `strict` is false, or `required_status_checks` is absent when none were proposed;
- `required_pull_request_reviews` and `restrictions` are absent;
- `enforce_admins.enabled` is true; `allow_force_pushes.enabled` and `allow_deletions.enabled` are false;
- `allow_auto_merge` prints `true`.

When a value differs, show the owner the row that differs and the response as GitHub gave it.

Done when the read-back matches, or a command was refused.

## 4. When GitHub refuses

A 403 or 404 from the PUT or the PATCH, such as `Resource not accessible by integration`, means this session can't change the settings; cloud sessions often can't. Quote GitHub's message, then give the owner the web settings.

A 422 (`Validation Failed`) means the payload is wrong. When the fix leaves every row of the table the owner saw unchanged (a syntax or placeholder fix), try once more. When it changes a row, such as dropping an `app_id`, show the owner the changed row and ask the question again. When the retry fails, quote the message and give the web settings. When the message says the plan doesn't include branch protection for this repo, say so: the web settings won't offer it either.

On github.com, in the repo:

1. **Settings → Branches.** Edit the classic protection rule for `<branch>`, or choose **Add classic branch protection rule** and enter `<branch>` as the branch name pattern.
   - Tick **Require status checks to pass before merging**, and add each check by name: <the names>. Leave **Require branches to be up to date before merging** unticked. With no required checks, leave this whole setting unticked.
   - Leave **Require a pull request before merging** unticked (no required reviews).
   - Tick **Do not allow bypassing the above settings**.
   - Leave **Allow force pushes** unticked.
   - Leave **Allow deletions** unticked.
   - Choose **Save changes**.
2. **Settings → General → Pull Requests.** Tick **Allow auto-merge**.

Done when the owner has the message and the web settings with the check names filled in.

## Hosts other than GitHub

List the same settings in words for the owner to set in the host's own settings: the required checks by name, branches don't have to be up to date, no required reviews, admins held to the same rules, no force pushes, no deletion of the branch, and auto-merge allowed.
