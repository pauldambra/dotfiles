# User-facing text review

Read nearby lines for context. Run both writing skills as one audit. Use the installed `write-words-good`
skill or load its [pinned SKILL.md](https://github.com/arthurdedeus/dotfiles/blob/02199d98ac2c341b7fe5740c6735cea08f1ec12a/skills/write-words-good/SKILL.md).
Load `no-slop` from the PostHog skills store in Detect mode. The changed text
is the draft. Use both skills' criteria and combine duplicate findings. For
each finding, give the file and line, the issue, and a brief suggestion that
preserves the author's meaning and voice. Leave edits to the author. If a
skill is unavailable, run the other and report which check could not run.
