# Repository-local hooks

Install with `dart run tool/setup.dart`. Verify with `git config --local --get core.hooksPath`; expected result: `.githooks`.

Git for Windows supplies the shell used by these hooks. Flutter and Dart must be available on PATH for the Git process, including IDE-launched Git.

- Pre-commit checks staged paths/content for source policies and whitespace, formats tracked/nonignored Dart source using `dart format`, stops if formatting changed any staged path, and runs analysis. It never runs `git add`.
- Pre-push checks committed/tracked content policies and runs the complete local verification suite.
- Run `dart run tool/check.dart` before handoff to check both tracked and nonignored untracked files.

Hooks are local developer checks, not a security sandbox or server-side enforcement. New clones need setup. A future remote CI configuration must run equivalent checks; no remote has been configured for this foundation.

Formatting updates the working tree, never the index. Review and restage changes yourself. The rule to preserve existing import order remains in effect: Dart formatting does not organize imports.
