# Stack Guidance: Laravel / PHP

Use this file together with `<multi-agent-workflow>` in `AGENTS.md`. Always confirm the installed package versions, scripts, and conventions inside the repository rather than assuming optional tooling exists.

## Project Conventions

- Inspect `composer.json`, `package.json`, `phpunit.xml`, `phpstan.neon*` (or `phpstan.neon.dist`), and sibling files before choosing patterns.
- Scaffold new classes and files with `php artisan make:... --no-interaction` when appropriate.
- Follow existing Laravel validation (`FormRequest`), authorization (Policies / Gates / middleware), queue, and database transaction conventions.
- Treat database migrations, destructive schema changes, and persistent data migrations as **Level 3 or Level 4** work according to risk.
- Add or update automated tests (Pest or PHPUnit, matching the repository) for every changed behavior.

## Verification Commands

Confirm which scripts and binaries are installed in the repository before running them:

- **Scoped tests**: `php artisan test --compact <relevant-test-paths>` (or `--filter=<name>`)
- **Full test suite** (run at user discretion on completion): `php artisan test --compact`
- **Formatting / code style**: `vendor/bin/pint --dirty --format agent`
- **Static analysis** (when configured, e.g., Larastan / PHPStan): `vendor/bin/phpstan analyse`
- **Frontend / type check** (when a frontend script exists in `package.json`): `npm run types:check` (or the repository's configured script)

Never report a check as passing unless it ran after your final edit and succeeded.

## Optional Laravel Boost Integration

If `<laravel-boost-guidelines>` is present in `AGENTS.md` or the `laravel-boost` MCP server is connected:

- Follow the repository's `<laravel-boost-guidelines>` alongside `<multi-agent-workflow>`.
- During **Analysis & Planning** and **QA**, use `laravel-boost` MCP tools (`search-docs`, `database-schema`, `database-query`, `application-info`, `read-log-entries`, `last-error`, `browser-logs`) when available.
