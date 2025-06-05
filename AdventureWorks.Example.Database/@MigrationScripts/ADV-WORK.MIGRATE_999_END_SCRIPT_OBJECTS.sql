RAISERROR('
┌──────────────────────────────────────────────────────┐
│ REBUILD ANY Script Objects                           │
└──────────────────────────────────────────────────────┘
', 0,0) WITH NOWAIT;
GO

-- ...

RAISERROR('
╔══════════════════════════════════════════════════════╗
║ [Purchasing] Script Objects                          ║ <== $(PROJECT_ADVWORK_DATA_ROOT)\Security\ADV-WORK.MIGRATE_Purchasing.sql
', 0,0) WITH NOWAIT;
:R $(PROJECT_ADVWORK_DATA_ROOT)"\@MigrationScripts\ADV-WORK.MIGRATE_Purchasing.sql"
RAISERROR('
║ [Purchasing] Script Objects                          ║
╚══════════════════════════════════════════════════════╝
', 0,0) WITH NOWAIT;
GO

-- ...

RAISERROR('==> EXEC Rebuild_Script_Objects

', 0,0) WITH NOWAIT;
EXEC dbo.Rebuild_Script_Objects @Prefix = N'   --> ';

GO
RAISERROR('==> Correct DEFAULT constraint names', 0,0) WITH NOWAIT;
EXEC dbo.Correct_Default_Constraint_Names @Prefix = N'   --> ';

GO
RAISERROR('
┌──────────────────────────────────────────────────────┐
│ REBUILD ANY Script Objects DONE                      │
└──────────────────────────────────────────────────────┘
', 0,0) WITH NOWAIT;
GO
