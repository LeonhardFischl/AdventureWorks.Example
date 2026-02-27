# SQL Migration Script – Copilot Instructions

## Purpose
When generating a new SQL migration script, always use `Migrate-Template.sql` as the base structure.
This ensures consistent formatting, safety guards, and execution order across all database migrations.

---

## Rules for Copilot

### 1. Always include the production server guard at the top
Replace `<your-prod-server>` with the actual production server hostname.
Optionally uncomment the backup job line and replace `<Your-Project>` with the real job name.

### 2. Use RAISERROR banners for visual section separation
- Use the `█` block-style banner for major phases: PRE-Changes, START MIGRATION, END MIGRATION, DONE.
- Use the `╔═╗` box-style banner for sub-sections within phases.
- Always pair `==>` and `<==` RAISERROR markers around every logical group.

### 3. Follow this fixed execution order
1. **PRE-Changes** – Account migrations, constraint corrections, any pre-migration data cleanup.
2. **START MIGRATION CHANGES** – The actual DDL/DML (table recreations, column additions, data transforms).
3. **END MIGRATION CHANGES** – Closes the main migration block.
4. **POST-Changes** – Re-script objects (`MIGRATE_999_END_SCRIPT_OBJECTS.sql`), ETL imports, DataSync calls.

### 4. Separate every logical block with GO
Every section must end with a `GO` batch separator to ensure proper batch isolation.

### 5. DataSync / ETL block is developer-machine only
The `IF @@SERVERNAME IN (...)` block at the bottom is for local developer machines only.
Never add production or staging server names inside it.

### 6. Placeholders to always replace

| Placeholder | Description |
|---|---|
| `<your-prod-server>` | Actual SQL Server production hostname |
| `<Your-Project>` | Database backup job name in msdb |
| `<SCHEMA-Account>` | Schema name for the accounts table |
| `<Account>` | Table name for accounts |
| `<YOUR TABLE>` | Name of the table being changed in this migration |
| `$(PROJECT_ADVWORK_DATA_ROOT)` | SQLCMD variable pointing to the migration scripts root path |

### 7. Never remove safety sections
- The production server check (`IF @@SERVERNAME=...`) must always be present.
- `SET NOCOUNT ON` and `SET DATEFORMAT YMD` must always be the first two statements.

---

## Example Prompt to Copilot
> "Create a migration script to add column `IsActive BIT NOT NULL DEFAULT 1` to `dbo.Customer`.
> Use the migration template structure."

Copilot should scaffold the full file with all banners and the server guard, and place the
`ALTER TABLE` statement inside the **START MIGRATION CHANGES** section.
