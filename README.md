## Based on workshop on WeMakeDevs with Kunal and Tony

`pre-commit` hook script

Place in .git/hooks folder

```
#!/bin/bash

# The working directory is the root of the repository
bash ./review-agent.sh HEAD
```

Make sure it's executable:
`chmod 755 .git/hooks/pre-commit`

Then of course Cline CLI must be installed:
`npm i cline -g`

I find it was best to use Node v22 on an ARM64 Mac, not Node v24.

Once Cline is configured with an auth token, you can run the review script:
`bash ./review-agent.sh HEAD security` -- Run a security review.

Of course, it's possible to use Cline with Openrouter free models as Cline CLI is open sourced.


Example:

```
$ git commit -am "added README.md"
Review this for: 1. Potential bugs 2. Security issues 3. Code quality improvements 4. Best practice violations. \n Provide specific, actionable feedback. DO NOT MAKE CHANGES TO ANY FILES. ONLY GIVE FEEDBACK
warn: CPU lacks AVX support, strange crashes may occur. Reinstall Bun or use *-baseline build:
  https://github.com/oven-sh/bun/releases/download/bun-v1.3.13/bun-darwin-x64-baseline.zip
[thinking] 
The user wants me to review a commit diff for potential bugs, security issues, code quality improvements, and best practice violations. They specifically said NOT to make changes to any files, only give feedback.

Let me analyze the diff provided:

```diff
diff --git a/review-agent.sh b/review-agent.sh
index 400d917..acd97d3 100755
--- a/review-agent.sh
+++ b/review-agent.sh
@@ -1,5 +1,6 @@
 #!/bin/bash
 
+# defaults to HEAD and a general review
 COMMIT="${1:-HEAD}"
 REVIEW_TYPE="${2:-general}"
```

This is a very small diff - just adding a comment. Let me look at the full file to understand the context better and provide meaningful feedback.

I need to:
1. Read the current state of the review-agent.sh file
2. Analyze it for the issues mentioned
3. Provide specific, actionable feedback

Let me start by reading the file.


I'll analyze this commit for the requested feedback. Let me first look at the current state of the file to provide meaningful context.


[read_files] {"files":[{"path":"/Users/james/Dev/AGENTS/cline-autonomo...
   ⎿ 1 | #!/bin/bash  2 |   3 | # defaults to HEAD and a general review  4 | COMMI...
[thinking] 
Now I can see the full file. Let me analyze it for the requested feedback categories:

1. **Potential bugs**
2. **Security issues**
3. **Code quality improvements**
4. **Best practice violations**

Let me provide specific, actionable feedback based on what I see.


Now I have the full context. Let me provide my review analysis:

---

## Review Analysis for `review-agent.sh`

### 1. Potential Bugs

**Bug #1: Redundant and contradictory argument check (lines 29-32)**
```bash
if [ -z "$1" ]; then
  echo "Usage $0 <commit>"
  exit 1
fi
```
This check is **redundant** because `COMMIT="${1:-HEAD}"` on line 4 already sets a default value of `HEAD` when no argument is provided. The condition `[ -z "$1" ]` will never be true because even if no argument is passed, `$1` is empty but the default substitution happens later.

**Bug #2: Inconsistent usage message (line 30)**
The usage message says `<commit>` is required, but the default behavior allows running without arguments (using HEAD). This is confusing to users.

**Bug #3: Missing error handling for invalid git commits**
Line 36 runs `git show "$COMMIT"` without validating that `$COMMIT` is a valid commit hash. If an invalid commit is provided, the script will output an error but continue executing, potentially causing downstream issues.

---

### 2. Security Issues

**Security #1: Command injection vulnerability (line 36)**
```bash
git show "$COMMIT" | cline -y "$PROMPT"
```
While the variables are quoted, there's **no input validation** on `$COMMIT`. A malicious user could pass a commit hash like `HEAD; rm -rf /` which, while partially mitigated by quoting, is still risky. The `cline` command also receives unsanitized `PROMPT` content.

**Security #2: No sanitization of git output**
The output of `git show` is piped directly to `cline` without any sanitization. If a commit contains malicious content, it could be processed by the `cline` tool in unexpected ways.

---

### 3. Code Quality Improvements

**Quality #1: Magic strings should be constants**
The strings `"HEAD"`, `"general"`, and the prompt messages are repeated or hardcoded. These should be defined as constants at the top of the script.

**Quality #2: Inconsistent indentation in case statement**
Lines 9-10 have extra leading spaces compared to lines 13-14 and 17-18. The indentation should be consistent.

**Quality #3: Missing shebang best practices**
The script should include `set -euo pipefail` at the top to catch undefined variables and pipeline failures.

**Quality #4: PROMPT variable overwritten without clear indication**
The `PROMPT` variable is set in the `case` block (lines 7-27), then overwritten again on line 34. This makes the code harder to follow.

---

### 4. Best Practice Violations

**Best Practice #1: Dead code / unreachable logic (lines 29-32)**
The check for `$1` being empty is dead code because of the default substitution. This should be removed.

**Best Practice #2: Inconsistent default behavior documentation**
The comment on line 3 says "defaults to HEAD and a general review" but the usage message implies arguments are required. Either make arguments truly optional with proper handling, or remove the defaults.

**Best Practice #3: No logging or debug mode**
There's no way to trace what the script is doing. Adding a `--debug` flag or using `set -x` would help with troubleshooting.

**Best Practice #4: Hardcoded tool dependency**
The script assumes `cline` is available in the PATH (line 36) but doesn't check for it. A pre-flight check for required tools would make the script more robust.

**Best Practice #5: No support for `--help` flag**
Standard CLI tools support `--help` or `-h` to display usage information. This should be added.

---

### Summary of Actionable Feedback

| Priority | Issue | Recommendation |
|----------|-------|----------------|
| High | Redundant argument check | Remove lines 29-32 or fix the logic |
| High | No input validation on COMMIT | Validate commit exists before using it |
| Medium | Command injection risk | Sanitize or whitelist commit format |
| Medium | Inconsistent indentation | Fix spacing in case statement |
| Low | No help flag | Add `--help` / `-h` support |
| Low | Missing tool check | Verify `cline` is installed |

[thinking] 
I've provided comprehensive feedback on the commit. The task is complete - I've reviewed for potential bugs, security issues, code quality improvements, and best practice violations. I should now submit and exit.




[submit_and_exit] {"summary":"Completed review of commit df097ce9f9c0086905...
   ⎿ Submission recorded (verified): Completed review of commit df097ce9f9c00869055d7ade9bf8c0f630e06f...
[main 35798c0] added README.md
 1 file changed, 26 insertions(+)
 create mode 100644 README.md
```
