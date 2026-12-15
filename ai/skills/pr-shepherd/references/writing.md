# PR and user-facing writing review

Read the current title and description with `gh pr view <n> --repo <owner>/<repo> --json title,body`.
They can change without a new commit. Review the title even if the description
is empty. For user-facing text in the patch, read nearby lines for context.

Apply both skills to all three sources in one audit. Use the installed `write-words-good`
skill or load its [pinned SKILL.md](https://github.com/arthurdedeus/dotfiles/blob/02199d98ac2c341b7fe5740c6735cea08f1ec12a/skills/write-words-good/SKILL.md).
Load `no-slop` from the PostHog skills store in Detect mode. If either skill
is unavailable, run the other and report the gap.

Combine duplicate findings in the summary. Identify each by PR title,
description heading or excerpt, or file and line. Explain the issue and
suggest wording that preserves the author’s meaning and voice. Never edit
the PR or files as part of this audit.
