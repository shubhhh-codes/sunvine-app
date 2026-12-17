# Local tooling

- `dart run tool/setup.dart`: verify pinned SDK, preserve conflicting hook configuration, install local hooks, resolve existing Flutter dependencies.
- `dart run tool/check.dart`: policy scan of tracked and nonignored untracked files, formatting check, Flutter analysis, tests.
- `dart run tool/check.dart --policies`: only source/file policies.
- `dart run tool/check.dart --format`: explicitly run the tool-owned Dart formatter; does not organize imports.
- `dart run tool/check.dart --pre-commit`: staged-policy scan, staged whitespace check, formatting, index/working-tree consistency, workspace policies, analysis.
- `dart run tool/check.dart --pre-push`: tracked working-tree policy scan, formatting check, analysis, tests.

The source-policy scanner checks all recognized code files against a 300-physical-line ceiling, including blank lines/comments. It also detects obvious empty/comment-only catches and several common secret signatures. Documentation is not line-limited. Filename checks block common private configuration/signing material even if forcibly staged despite `.gitignore`.

This lightweight scanner is intentionally bounded. It does not parse every programming language, recognize every possible credential, detect every hidden fallback, or prove import order has been preserved. Review enforces those broader rules. Secret matches report paths, not credential values. Examples bypass filename restrictions, not content-signature scans.

No hook stages files automatically. Partial staging of a path with unstaged changes is rejected by pre-commit so analysis cannot silently validate a different version of that path. Hooks analyze the working tree; they are not verification of arbitrary historical commits or a substitute for remote CI.

No third-party tooling package was added. Tools use Dart's standard library and the existing Flutter test dependency.
