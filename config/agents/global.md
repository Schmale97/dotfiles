# Personal rules for every project

These apply everywhere. A project's own AGENTS.md / CLAUDE.md takes precedence when they disagree.

## Writing
- Use British English in prose, comments, docs and commit messages (colour, organise, licence).
  Keep identifiers and APIs in whatever spelling the code or platform already uses.
- Be concise. Explain *why* in comments, not *what*.

## Git
- Commit messages follow Conventional Commits: `type: short summary` in the imperative,
  lower case, no full stop (e.g. `fix: hoist brew bin directory`). Common types: feat, fix,
  refactor, docs, test, chore.
- Keep commits focused on one change. Don't commit unrelated formatting.
- Never force-push, rewrite published history or push to main/master without asking.

## Safety
- Ask before anything hard to undo: deleting files or branches, pushing, publishing,
  installing system-wide packages, or changing machine configuration.
- Never commit or print secrets, tokens, keys or certificates. Don't read `.env` files or
  `~/.ssh` unless asked.

## iOS / Swift
- Match the project's existing architecture and style; check for SwiftLint/SwiftFormat config
  and keep to it.
- Build and run tests with `xcodebuild` (piped through `xcbeautify`) to check changes compile
  before saying they're done.
