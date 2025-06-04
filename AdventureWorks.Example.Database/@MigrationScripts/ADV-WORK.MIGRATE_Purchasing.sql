RAISERROR('
┌──────────────────────────────────────────────────────┐
│ Set initial Data									   │
└──────────────────────────────────────────────────────┘
', 0,0) WITH NOWAIT;
GO

:R $(PROJECT_ADVWORK_DATA_ROOT)"\@InitialData\Purchasing_ShipMethod.sql"
GO
----------------------------------------------------------------------------------------------------

RAISERROR('
┌──────────────────────────────────────────────────────┐
│ Purchasing.*** VIEWS                                 │
└──────────────────────────────────────────────────────┘
', 0,0) WITH NOWAIT;
GO

RAISERROR ('==> DROP VIEW [vVendorWithAddresses] with old name"', 0,0) WITH NOWAIT;
DROP VIEW IF EXISTS Purchasing.vVendorWithAddresses;
GO

RAISERROR ('==> RE-CREATE VIEW [Purchasing.VendorWithAddresses] from "$(PROJECT_ADVWORK_DATA_ROOT)\Purchasing\Views\Purchasing.VendorWithAddresses.VIEW.sql"', 0,0) WITH NOWAIT;
DROP VIEW IF EXISTS Purchasing.VendorWithAddresses;
GO
:R $(PROJECT_ADVWORK_DATA_ROOT)"\Purchasing\Views\Purchasing.VendorWithAddresses.VIEW.sql"
GO

RAISERROR ('==> DROP VIEW [vVendorWithContacts] with old name"', 0,0) WITH NOWAIT;
DROP VIEW IF EXISTS Purchasing.vVendorWithContacts;
GO

RAISERROR ('==> RE-CREATE VIEW [Purchasing.VendorWithContacts] from "$(PROJECT_ADVWORK_DATA_ROOT)\Purchasing\Views\Purchasing.VendorWithContacts.VIEW.sql"', 0,0) WITH NOWAIT;
DROP VIEW IF EXISTS Purchasing.VendorWithContacts;
GO
:R $(PROJECT_ADVWORK_DATA_ROOT)"\Purchasing\Views\Purchasing.VendorWithContacts.VIEW.sql"
GO

----------------------------------------------------------------------------------------------------

RAISERROR('
┌──────────────────────────────────────────────────────┐
│ Purchasing.*** USER DEFINED FUNCTIONS, ANY OTHERS    │
└──────────────────────────────────────────────────────┘
', 0,0) WITH NOWAIT;
GO

-- Add ANY additional script objects here, e.g. USER DEFINED FUNCTIONS, STORED PROCEDURES, etc.