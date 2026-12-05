# Agent instructions for this project

## General
- This is a Python/Django project. Read `pyproject.toml` to ascertain target versions.
- Dependencies are managed with `uv`, which is installed globally.
- This project uses pre-commit, which is installed globally. Ensure the git hooks are installed with `pre-commit install` in any worktree you create.
- Tools that may apply to multiple projects may be installed globally using `uv tool install`.
- Documentation is generated using Zensical. Sources are in the `docs` directory.

## Architecture
- Before starting work, read the [architecture overview](docs/developer/architecture.md) to orient yourself.
- Occam's razor is your most valuable tool. If a simpler solution works, use it. Avoid overengineering.

## Django
- Develop apps in this repository, keeping each app self-contained for possible future packaging.
- Custom model managers should be declared in models.py near the models they manage, not in a separate managers.py.

## Testing
- Use `unittest`-style tests.
- Use the Django test runner. Do not use pytest.
- Tests belong in the top-level `tests` directory, not in app namespaces.
- Test classes should be derived from the appropriate Django TestCase classes, unless they are testing pure Python code unrelated to Django, in which case they may use `unittest.TestCase`.
- Do not mock database interactions in tests. Instead, create test data within the test if it applies only to that test. If data applies to multiple tests, use `setUpTestData` or `setUp` to create test data. For complex setups, such as an edge case bug requiring a specific database state, use a database fixture stored in a file.
- Tests that intentionally trigger errors or warnings must capture the expected exceptions, logs, or console output with scoped assertions (for example, `assertRaises` or `assertLogs`) so they do not write to the console. Preserve assertions on the expected behavior; do not globally suppress logging or hide unexpected failures.
- Run `uv run tox run` for project checks before submitting changes.
