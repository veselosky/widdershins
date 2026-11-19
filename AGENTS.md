# Agent instructions for this project

## General
- This is a Python/Django project. Read the `pyproject.toml` to ascertain target versions.
- Dependencies for this project are managed with `uv`, which is installed globally.
- This project uses pre-commit, which is installed globally. Ensure the git hooks are installed with `pre-commit install` in any worktree you create.
- Tools that may apply to multiple projects may be installed globally using `uv tool install`.
- Documentation is generated using Zensical. Sources are in the `docs` directory.

## Architecture
- Resources are primary. Databases index and coordinate them. Applications manipulate them. Protocols distribute them.
- For assets that are read more often than written, aim to generate on publish and serve from web storage.
- To keep dynamic web views responsive, offload work to background tasks.
- Occam's razor is your most valuable tool. If a simpler solution works, use it. Avoid overengineering.

## Django
- Develop apps in this repository, keeping each app self-contained for possible future packaging.
- Custom model managers should be declared in models.py near the models they manage, not in a separate managers.py.

## Testing
- We use `unittest`-style tests.
- We use the Django test runner. We do not use pytest.
- Tests will be placed in the top-level `tests` directory, not in app namespaces.
- Test classes should be derived from the appropriate Django TestCase classes, unless they are testing pure Python code unrelated to Django, in which case they may use `unittest.TestCase`.
- Do not mock database interactions in tests. Instead, create test data within the test if it applies only to that test. If data applies to multiple tests, use `setUpTestData` or `setUp` to create test data. For complex setups, such as an edge case bug requiring a specific database state, use a database fixture stored in a file.
- Tests that intentionally trigger errors or warnings must capture the expected exceptions, logs, or console output with scoped assertions (for example, `assertRaises` or `assertLogs`) so they do not write to the console. Preserve assertions on the expected behavior; do not globally suppress logging or hide unexpected failures.
- Run `uv run tox run` for project checks before submitting changes.
