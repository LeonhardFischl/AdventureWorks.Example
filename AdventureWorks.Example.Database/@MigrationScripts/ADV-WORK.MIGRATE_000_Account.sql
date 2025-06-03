RAISERROR('
┌──────────────────────────────────────────────────────┐
│ Local <Account> Migration                            │
└──────────────────────────────────────────────────────┘
', 0,0) WITH NOWAIT;
GO

DECLARE @sql1 NVARCHAR(MAX);
RAISERROR('--> Reset data for table [<SCHEMA-Account>].[<Account>]',0,1) WITH NOWAIT;
SET @sql1 = N'
DECLARE @INSTANCE SYSNAME = CASE @@SERVERNAME
	WHEN ''<your-production-server-name>''			THEN ''PROD''
	WHEN ''<your-stage-server-name>''				THEN ''STAGE''
	-- PCs
	ELSE ''LOCAL''
END;
--
IF DB_NAME() != N''<your-database>-Debug'' BEGIN
	GRANT EXECUTE ON SCHEMA::[<yout-schema>]		TO [<your-IIS-APPPOOL-name>]
	GRANT EXECUTE ON SCHEMA::[<yout-schema>]		TO [<your-IIS-APPPOOL-name>]
	GRANT EXECUTE ON SCHEMA::[<yout-schema>]		TO [<your-IIS-APPPOOL-name>]
END;

-- Naming convention for PK and PK constraints: <Schema>.<Table>.<ConstraintType>.PK.TableID, e.g. Perspn.Address.PK.AddressID
-- Naming convention for PK and FK constraints: <Schema>.<Table>.<ConstraintType>.<FK-TABLE>.<ColumnName>, e.g. Person.Address.FK.StateProvince.StateProvinceID
IF NOT EXISTS (SELECT * FROM [<SCHEMA-Account>].[<TABLE-Account>] WHERE <Account>ID = 0)
BEGIN
	RAISERROR(''==> INSERT Technical account SYSTEM'', 0,0) WITH NOWAIT;
	SET IDENTITY_INSERT [<SCHEMA-Account>].[Account] ON;
	INSERT INTO [<SCHEMA-Account>].[Account] (AccountID, IsActive, Email, LastChangeDate)
	VALUES (0, 0, ''SYSTEM@SYSTEM'', GETDATE());
	SET IDENTITY_INSERT [<SCHEMA-Account>].[Account] OFF;
END;

-- Ensure that the SYSTEM account has the correct role
IF NOT EXISTS (SELECT * FROM [<SCHEMA-Account>].[<Account2Role>] WHERE <Account>ID = 0)
BEGIN
	RAISERROR(''==> INSERT Role <your-admin-role> to Account SYSTEM'', 0,0) WITH NOWAIT;
	INSERT INTO [<SCHEMA-Account>].[<Account>2Role] ([<Account>ID], [RoleID], [IsCurrent])
	VALUES (0, 2, 1);
END;


DECLARE @AccountIDs TABLE(AccountID BIGINT, Email VARCHAR(64));

IF @INSTANCE = ''PROD''
BEGIN
	RAISERROR(''==> Get ID of accounts to restore'', 0,0) WITH NOWAIT;
	INSERT INTO @AccountIDs
	SELECT AccountID, Email FROM [<SCHEMA-Account>].[<Account>]
	WHERE 1=1
	AND (1=0
		OR Email LIKE ''<your-special-production-account>@<yourdomain>.com''
		OR Email LIKE ''<your-backup-production-account>@<yourdomain>.com''
		OR Email LIKE ''<your-test-account>@<yourdomain>.com''
	)
	ORDER BY 1;
END
ELSE IF @INSTANCE IN (''STAGE'', ''TEST'', ''LOCAL'')
BEGIN
	RAISERROR(''==> Get ID of accounts to restore'', 0,0) WITH NOWAIT;
	INSERT INTO @AccountIDs
	SELECT <Account>ID, Email FROM [<SCHEMA-Account>].[<Account>]
	WHERE 1=1
	AND (1=0
		OR Email LIKE ''<your-special-production-account>@<yourdomain>.com''
		OR Email LIKE ''<your-backup-production-account>@<yourdomain>.com''
		OR Email LIKE ''<your-test-account>@<yourdomain>.com''
		-- Test accounts for test-domain (account role, A01, ... A20)
		OR Email LIKE ''test-account-__@test-domain.de''

		-- Test accounts for customers (customer role, C01, ... C20)
		OR Email LIKE ''test-customer-__@test-customer-__.com''

		-- Test accounts (admin)
		OR Email LIKE ''test-admin@test-domain-_.de''

		-- Test accounts (special role SA1, SA2, SA3)
		OR Email LIKE ''special-account@test-domain-_.de''
		OR Email LIKE ''special-account@test-domain-_.de''
		OR Email LIKE ''special-account@test-domain-_.de''
		
		-- Test accounts (special role B1, B2)
		OR Email LIKE ''special-account@test-domain-_.com''
		OR Email LIKE ''special-account@test-domain-_.com''

		-- Test accounts (system-admin in context of the product)
		OR Email LIKE ''admin@<your-domain>.<de, com, etc.>''
	)
	ORDER BY 1;
END;

-- Ensure that the (SYSTEM or TEST) accounts are active
UPDATE [<SCHEMA-Account>].[<Account>]
SET IsActive = 1,
	LastChangeDate = GETDATE()
WHERE <Account>ID IN
(SELECT <Account>ID FROM @AccountIDs);

-- Optionally, reset additional info for the test-accounts - for testing purposes ONLY!
-- ...

';
EXEC(@sql1);
RAISERROR('<-- Reset data for table [<SCHEMA-Account>].[<Account>]', 0,0) WITH NOWAIT;
