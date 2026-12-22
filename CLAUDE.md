# CLAUDE.md

Guidance for Claude Code when working in this repository. The rules for data-model changes are in `README.md` and in the team's development methodology (chpl-documentation `docs/development_methodology.md`, "Data-model"). This file points to them and adds what isn't written down there.

## Project

The PostgreSQL 15 data model for CHPL (Certified Health IT Product List): the `openchpl` database and its `openchpl`, `audit`, `ff4j`, `quartz` and `shared_store` schemas. There's no application code and no test runner. A deployment applies the SQL in this repo to a live database, and on DEV, QA and STG that happens on every build. The deployment and build plans are described in chpl-documentation `docs/ghcr_container_images.md`.

## Layout

| Path | What it holds |
|---|---|
| `changes/ocd-nnnn.sql` | Changes to tables and data for ticket OCD-nnnn, run on every deployment until the next release |
| `changes/ocd-nnnn-dummy-data.sql` | Rows that exist only for testing (see "Dummy data") |
| `dev/openchpl_views.sql` | Every view and SQL function, dropped and recreated on each deployment |
| `dev/openchpl_soft-delete.sql` | The soft-delete trigger functions and triggers, recreated on each deployment |
| `dev/openchpl_grant-all.sql` | Grants for the `openchpl` role, run on each deployment |
| `dev/openchpl_ff4j*.sql`, `dev/openchpl_quartz*.sql`, `dev/openchpl_shared_store.sql` | The FF4j, Quartz and shared store schemas, for building a database from scratch |
| `dev/openchpl_database.sql`, `dev/openchpl_role-template.sql` | Database and role creation for a new local database |
| `maint/` | Local backup and load scripts. The backups and user files there are gitignored |
| `v<version>.sql` | The combined script for the latest release, written by the release script |
| `RELEASE_NOTES.md` | Release notes, written at each release from the `!` commits |

**There's no file of table definitions.** `dev/openchpl_data-model.sql` was removed in 2022, so table structure exists only in the production backup plus the change scripts that followed it. To see a table's current shape, read the latest change scripts that touch it, the release scripts in history (`git log -p -- 'v*.sql'`), or a local database loaded from a recent backup.

## Where a change goes

Follow `README.md` and the methodology. In short:

- **Tables and data:** `changes/ocd-nnnn.sql`, named for the branch's ticket. Add to the existing file if the ticket already has one.
- **Views and functions:** edit `dev/openchpl_views.sql` in place. **Soft-delete triggers:** edit `dev/openchpl_soft-delete.sql` in place. Never put these in a change script.
- **Test-only rows:** `changes/ocd-nnnn-dummy-data.sql`.
- **A change that must wait a release,** such as dropping a column after its data has moved: `changes/ocd-nnnn-part2.sql`, as the methodology describes. It isn't run until someone moves it into a regular change file.

## Writing change scripts

Every change script runs again on every deployment until the next release, so the second and later runs must change nothing. The methodology has the general rule; these are the patterns the history uses:

- **Inserts:** `INSERT INTO openchpl.t (...) SELECT ... WHERE NOT EXISTS (SELECT * FROM openchpl.t WHERE ...)`.
- **Updates:** set columns to fixed values (`SET end_day = '2026-12-31' WHERE certification_criterion_id = 28`), so running twice gives the same result. Never write an update that builds on the current value, such as `SET x = x + 1` or appending text.
- **New tables:** `CREATE TABLE IF NOT EXISTS`, in the `openchpl` schema, with the standard columns: `creation_date` and `last_modified_date` (`timestamp without time zone NOT NULL DEFAULT now()`), `last_modified_user bigint`, `last_modified_sso_user uuid` and `deleted boolean NOT NULL DEFAULT false`. Add the 3 standard triggers, copying an existing table's set:
  - `<table>_audit`: `AFTER INSERT OR UPDATE OR DELETE`, running `audit.if_modified_func()`
  - `<table>_timestamp`: `BEFORE UPDATE`, running `openchpl.update_last_modified_date_column()`
  - `<table>_last_modified_user_constraint`: a deferred constraint trigger running `openchpl.last_modified_user_constraint()`. `CREATE CONSTRAINT TRIGGER` has no `OR REPLACE`, so precede it with `DROP TRIGGER IF EXISTS`.

  A new table that should follow its parent's soft delete also needs a line in `dev/openchpl_soft-delete.sql`.
- **Renames aren't re-runnable as written.** `ALTER TRIGGER ... RENAME` and `ALTER TABLE ... RENAME COLUMN` fail on the second run, and `ALTER TABLE IF EXISTS old RENAME TO new` fails too when the same script then creates a new table under the old name. Wrap renames in a `DO $$ ... $$` block that checks `information_schema` or `pg_trigger` first. A rename takes only the bare new name (`RENAME TO new_name`), not a schema-qualified one.
- **Qualify every name with its schema** (`openchpl.`, `audit.`).
- **Comment hard-coded IDs.** The history names each criterion before its update (`-- b7`), because the ID alone means nothing to a reader.
- **`report_metadata` rows are per environment:** a Power BI report usually needs one row each for `'DEV'`, `'QA'`, `'STG'` and `'PROD'`, each with that environment's URL.
- **Test it twice:** run the script locally, then run it again and check that the second run changes nothing and raises no errors.

## Dummy data

`changes/ocd-nnnn-dummy-data.sql` files hold rows that exist only so DEV, QA and the AQA environments can be tested. They load there and locally, but not on STG or PROD. A common use is moving a date earlier so testers can see a change before its real date. For example, `ocd-5418-dummy-data.sql` sets the HTI-5 criteria end dates in November 2026, while the real ones are in December 2026.

The release script doesn't remove dummy data files. They stay until someone deletes them in a later ticket, so check `changes/` for an existing dummy data file that already covers the same rows before adding one.

## Running locally

The README covers building a local database from a backup. To apply this branch's changes to an existing local database, run `./load-pending-changes.sh` (add `-d` to skip dummy data). It runs, in order:

1. `changes/ocd-????.sql`
2. `changes/ocd-????-dummy-data.sql`
3. `dev/openchpl_soft-delete.sql`
4. `dev/openchpl_views.sql`
5. `dev/openchpl_grant-all.sql`

Run it as `openchpl_dev`, the owner. The application connects as `openchpl`, which is why grant-all runs last. The local Docker setup in chpl-documentation `local/README.md` builds from this repo's `Dockerfile`.

Don't run SQL against a shared database (DEV, QA, STG or PROD). Running SQL locally also needs the developer's go-ahead each time.

## Releases

`prod-data-model.sh`, run by the team at a PROD release:

- concatenates every `changes/ocd-????.sql` file into `v<version>.sql`, adding a `;` after each file
- appends an insert into `openchpl.data_model_version` and the soft-delete, views and grant-all includes
- deletes those change files and the previous `v*.sql`
- adds the staged notes to `RELEASE_NOTES.md`

Don't edit `v*.sql` or `RELEASE_NOTES.md` on a ticket branch. Don't run the workflow scripts (`prod-data-model.sh`, `ready-for-*.sh`, `reset-*.sh`, `update-pr.sh`) unless asked to in that moment. The copies in this repo's root are gitignored duplicates of the canonical scripts in chpl-documentation `scripts/`.

## Commits

The workspace `CLAUDE.md` in chpl-documentation covers the commit format and the `[#OCD-nnnn]` tag rule. Specific to this repo:

- **`data` / `data!`** is this repo's own prefix, for changes to data rather than structure. `data!` puts the commit in the release notes and bumps the patch version. Use `feat` or `fix` for structure, views and functions.
- **Capitalize the first word after a `!` prefix,** since the subject becomes a release-notes line: `data!: Add report metadata for the RWT Results chart`. Without `!`, lowercase is fine: `fix: use correct trigger names`.
- **The tag hook works here.** `.git/hooks/prepare-commit-msg` is a wrapper around the chpl-documentation hook, and it adds the branch tag. Check it with `git hook run prepare-commit-msg -- <file>` before relying on it, and leave the tag out of the message when it fires.

## Secrets and the public repo

This repo is public. Never read, print or commit `dev/openchpl_role.sql` (it holds the database passwords; the template is the committed version), `dev/openchpl_api-key.sql`, or anything in `maint/` that's gitignored (`openchpl.backup`, `users.sql`). Don't put internal hostnames, database IPs or credentials in scripts, comments or commit messages.

## Gotchas

- **`load-pending-changes.sh` and `prod-data-model.sh` match exactly 4 digits** (`ocd-????.sql`). A 5-digit ticket's file would be skipped without any error, and so are `ocd-nnnn-part2.sql` files.
- **Change scripts run before the views are dropped.** `dev/openchpl_views.sql` drops and recreates every view, but only after the change scripts. So a change script that drops or changes a column a view uses fails, because the view still exists. Drop the dependent view in the change script first; the views file recreates it.
- **A failing statement doesn't stop the load.** `load-pending-changes.sh` runs `psql -f` without `ON_ERROR_STOP`, so psql reports the error and carries on with the rest of the file. Read the output for `ERROR` lines.
- Line endings: keep LF. The `Dockerfile` converts the scripts with `dos2unix`, and the shell scripts start with `set -o igncr` for Git Bash.
