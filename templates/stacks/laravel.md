# Stack Guidance: Laravel / PHP

Use this file with the shared workflow in `AGENTS.md`. Follow the installed project version and conventions; the commands below are defaults to confirm against the repository.

## Project conventions

- Inspect `composer.json`, `package.json`, `phpunit.xml`, project configuration, and nearby code before choosing a pattern.
- Prefer Laravel-native validation, authorization, queues, database transactions, and framework conventions already used in the project.
- Treat migrations and persistent data changes as Level 3 or 4 work according to their risk.
- Add or update tests for changed behavior using the project's existing test framework.

## Verification commands

Discover the scripts that actually exist before running them. Common Laravel checks include:

```bash
php artisan test --compact <relevant-test-paths>
vendor/bin/pint --dirty --format agent
```

Run the project's static analysis and frontend type-check commands when configured and when the changed code requires them. Do not assume PHPStan, a JavaScript package manager, or a particular frontend exists.
