# SQL Project README

---

## SQL Migration Template

### Overview
`Migrate-Template.sql` is a standardized SQL Server migration script template.
It enforces a consistent structure for every schema or data change deployed across environments,
from a developer's local machine through to production.

---

### How It Works

#### Safety First
At the very top, the script checks `@@SERVERNAME` against the known production hostname.
If running on production, it fires a loud visual warning in the SSMS messages pane and can
optionally trigger a pre-migration database backup job via `msdb..sp_start_job` before any
changes are applied.

#### Execution Phases

| Phase | Purpose |
|---|---|
| **PRE-Changes** | Prepare the database: sync accounts, fix constraint names, clear stale data |
| **Migration Changes** | Your DDL/DML: `ALTER TABLE`, `CREATE TABLE`, data transforms, etc. |
| **POST-Changes** | Re-create scripted objects, run ETL/DataSync imports on dev machines |

#### Visual Banners
Two banner styles are used for readability in the SSMS messages pane:
- **Block banners** (`█`) mark the start and end of major phases.
- **Box banners** (`╔═╝`) mark individual sub-tasks within a phase.

All `RAISERROR` calls use `WITH NOWAIT` so output is streamed in real time rather than buffered.

---

### How to Use for a New Model Change

1. **Copy** `Migrate-Template.sql` and rename it following your project naming convention,
   e.g. `ADV-WORK.MIGRATE_042_AddCustomerIsActive.sql`.

2. **Replace all placeholders** — see the full placeholder table in `.github/copilot-instructions.md`.

3. **Add your migration logic** inside the `START MIGRATION CHANGES` block.
   Each logical change should have its own `╔═╝` box banner describing what it does.

4. **Uncomment the backup job** line if you want an automatic backup triggered on production
   before the migration runs.

5. **Add DataSync / ETL calls** (if applicable) inside the `IF @@SERVERNAME IN (...)` block
   at the bottom — list only developer machine hostnames here, never production or staging.

6. **Test locally** before deploying to staging or production.

---

### Key Conventions

- Always use `GO` to separate batches.
- Commented-out code is preferred over deletion — leave template examples in place as reference.
- The `MIGRATE_999_END_SCRIPT_OBJECTS.sql` post-change script must always execute last to
  re-sync any scripted database objects affected by the migration.

---

### File Naming Convention

```
<PROJECT>.MIGRATE_<NNN>_<ShortDescription>.sql
```

**Example:** `ADV-WORK.MIGRATE_042_AddCustomerIsActive.sql`

The sequence number `<NNN>` determines execution order and must be unique per project.
Reserve `000` for pre-change setup scripts and `999` for post-change object scripting.

---

### AI / Copilot Usage
A Copilot instruction file is maintained at `.github/copilot-instructions.md`.
It tells GitHub Copilot (and compatible AI tools) to always scaffold new migration scripts
using this template's structure, banner style, and execution order automatically.