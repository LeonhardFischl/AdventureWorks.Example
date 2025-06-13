SET NOCOUNT ON;
GO
SET DATEFORMAT YMD;
GO

-- checks if the current hostname is <your-prod-server>, e.g. 'SRV-SQL-PROD-01'
IF @@SERVERNAME='<your-prod-server>' BEGIN
RAISERROR('
█▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀█
█ !!! PROD INSTANCE - BACKUP STARTED                                                                                   █
█▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄█
', 0,0) WITH NOWAIT;
-- REPLACE <Your-Project> with your backuo database job, e.g. 'AdventureWorks2022'
--EXEC msdb..sp_start_job @job_name = '<Your-Project>-Prod: BACKUP DB';
END;
GO


RAISERROR('
╔═════════════════════════════════════════════════════════════════════════════════════════════════╗
║ Common PRE-Changes                                                                              ║
╚═════════════════════════════════════════════════════════════════════════════════════════════════╝
', 0,1) WITH NOWAIT;
GO
RAISERROR('==> Accounts Migration', 0,0) WITH NOWAIT;
-- Example and template for preparing any migrations about Accounts
-- This script is currently NOT ready to use. You have to adjust it with your own kind of schema and table names.
--:R $(PROJECT_ADVWORK_DATA_ROOT)"\@MigrationScripts\ADV-WORK.MIGRATE_000_Account.sql"
RAISERROR('<== Accounts Migration', 0,0) WITH NOWAIT;
GO

RAISERROR('==> Correct DEFAULT Constraint Names', 0,0) WITH NOWAIT;
EXEC dbo.Correct_Default_Constraint_Names @top=1;
GO


RAISERROR('
╔═════════════════════════════════════════════════════════════════════════════════════════════════╗
║ Clear ANY data BEFORE migration																  ║
╚═════════════════════════════════════════════════════════════════════════════════════════════════╝
', 0,0) WITH NOWAIT;
GO
RAISERROR('==> Clear ANY data BEFORE migration', 0,0) WITH NOWAIT;
-- If you have to manage ANY logins yourself, check if you have to reset them before / during the migration
--UPDATE [<SCHEMA-Account>].[<Account>]
--SET	<COLUMN NAME 1> = NULL,
--		<COLUMN NAME 2> = NULL;
RAISERROR('<== Clear ANY data BEFORE migration DONE', 0,0) WITH NOWAIT;

GO


RAISERROR('
█▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀█
█ START MIGRATION CHANGES                                                                                              █
█▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄█
', 0,0) WITH NOWAIT;
GO

RAISERROR('
╔═════════════════════════════════════════════════════════════════════════════════════════════════╗
║ STORY - SHORT DESC - WHAT TO CHANGE, e.g. ADD BASE TABLE [Production].[Config]                  ║
╚═════════════════════════════════════════════════════════════════════════════════════════════════╝
', 0,1) WITH NOWAIT;
GO
--Check if TABLE Production.Config exists
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA + '.' + TABLE_NAME= N'Production.Config')
BEGIN
	BEGIN TRANSACTION;
	RAISERROR('==> CREATE BASE TABLE [Production].[Config].', 0,0) WITH NOWAIT;
	-----
	CREATE TABLE Production.Config 
	(
		ConfigID bigint NOT NULL IDENTITY (1, 1),
		AdminEmail varchar(64) NOT NULL CONSTRAINT DF_Config_AdminEmail DEFAULT 'admin@example.com',
		CONSTRAINT [Production.Config.PK.ConfigID] PRIMARY KEY CLUSTERED ([ConfigID] ASC)
	);
	
	IF NOT EXISTS(SELECT * FROM Production.Config)
	BEGIN
		RAISERROR('==> Adding DEFAULT VALUES to TABLE [Production].[Config].', 0,0) WITH NOWAIT;
		EXEC('INSERT INTO Production.Config DEFAULT VALUES');
		RAISERROR('<== Adding DEFAULT VALUES to TABLE [Production].[Config] DONE.', 0,0) WITH NOWAIT;
	END;
	-----
	COMMIT;
	RAISERROR('<== CREATE BASE TABLE [Production].[Config] DONE.', 0,0) WITH NOWAIT;
	-----
END ELSE BEGIN
	RAISERROR('<== TABLE TABLE [Production].[Config] already exists.', 0,0) WITH NOWAIT;
END;


RAISERROR('
╔═════════════════════════════════════════════════════════════════════════════════════════════════╗
║ STORY - SHORT DESC - WHAT TO CHANGE, e.g. RENAME all CONSTRAINTs for TABLE Product              ║
╚═════════════════════════════════════════════════════════════════════════════════════════════════╝
', 0,1) WITH NOWAIT;
GO
BEGIN TRANSACTION
	-----
	-- FOREIGN KEYs
	IF EXISTS ( SELECT TOP 1 CONSTRAINT_NAME 
				FROM [INFORMATION_SCHEMA].[TABLE_CONSTRAINTS] 
				WHERE 1=1 AND CONSTRAINT_SCHEMA = 'Production' AND CONSTRAINT_NAME = 'FK_Product_ProductModel_ProductModelID' AND TABLE_NAME = 'Product')
	BEGIN
		-- does exist
		RAISERROR('	--> FK RENAMED from [Production.FK_Product_ProductModel_ProductModelID] to [Production.Product.FK.ProductModel.ProductModelID]', 0,0) WITH NOWAIT;
		EXEC sp_rename 'Production.FK_Product_ProductModel_ProductModelID', 'Production.Product.FK.ProductModel.ProductModelID';
		RAISERROR('	<-- FK RENAMED from [Production.FK_Product_ProductModel_ProductModelID] to [Production.Product.FK.ProductModel.ProductModelID] DONE', 0,0) WITH NOWAIT;
	END ELSE BEGIN
		-- does not exist
		RAISERROR('	<--> FK already RENAMED from [Production.FK_Product_ProductModel_ProductModelID] to [Production.Product.FK.ProductModel.ProductModelID]', 0,0) WITH NOWAIT;
	END

	IF EXISTS (SELECT TOP 1 CONSTRAINT_NAME 
				FROM [INFORMATION_SCHEMA].[TABLE_CONSTRAINTS] 
			WHERE 1=1 AND CONSTRAINT_SCHEMA = 'Production' AND CONSTRAINT_NAME = 'FK_Product_ProductSubcategory_ProductSubcategoryID' AND TABLE_NAME = 'Product')
	BEGIN
		-- does exist
		RAISERROR('	--> FK RENAMED from [Production.FK_Product_ProductSubcategory_ProductSubcategoryID] to [Production.Product.FK.ProductSubcategory.ProductSubcategoryID]', 0,0) WITH NOWAIT;
		EXEC sp_rename 'Production.FK_Product_ProductSubcategory_ProductSubcategoryID', 'Production.Product.FK.ProductSubcategory.ProductSubcategoryID';
		RAISERROR('	<-- FK RENAMED from [Production.FK_Product_ProductSubcategory_ProductSubcategoryID] to [Production.Product.FK.ProductSubcategory.ProductSubcategoryID] DONE', 0,0) WITH NOWAIT;
	END ELSE BEGIN
		-- does not exist
		RAISERROR('	<--> FK already RENAMED from [Production.FK_Product_ProductSubcategory_ProductSubcategoryID] to [Production.Product.FK.ProductSubcategory.ProductSubcategoryID]', 0,0) WITH NOWAIT;
	END

	IF EXISTS ( SELECT TOP 1 CONSTRAINT_NAME 
				FROM [INFORMATION_SCHEMA].[TABLE_CONSTRAINTS] 
				WHERE 1=1 AND CONSTRAINT_SCHEMA = 'Production' AND CONSTRAINT_NAME = 'FK_Product_UnitMeasure_SizeUnitMeasureCode' AND TABLE_NAME = 'Product')
	BEGIN
		-- does exist
		RAISERROR('	--> FK RENAMED from [Production.FK_Product_UnitMeasure_SizeUnitMeasureCode] to [Production.Product.FK.UnitMeasure.SizeUnitMeasureCode]', 0,0) WITH NOWAIT;
		EXEC sp_rename 'Production.FK_Product_UnitMeasure_SizeUnitMeasureCode', 'Production.Product.FK.UnitMeasure.SizeUnitMeasureCode';
		RAISERROR('	<-- FK RENAMED from [Production.FK_Product_UnitMeasure_SizeUnitMeasureCode] to [Production.Product.FK.UnitMeasure.SizeUnitMeasureCode] DONE', 0,0) WITH NOWAIT;
	END ELSE BEGIN
		-- does not exist
		RAISERROR('	<--> FK already RENAMED from [Production.FK_Product_UnitMeasure_SizeUnitMeasureCode] to [Production.Product.FK.UnitMeasure.SizeUnitMeasureCode]', 0,0) WITH NOWAIT;
	END

	IF EXISTS ( SELECT TOP 1 CONSTRAINT_NAME 
				FROM [INFORMATION_SCHEMA].[TABLE_CONSTRAINTS] 
				WHERE 1=1 AND CONSTRAINT_SCHEMA = 'Production' AND CONSTRAINT_NAME = 'FK_Product_UnitMeasure_WeightUnitMeasureCode' AND TABLE_NAME = 'Product')
	BEGIN
		-- does exist
		EXEC sp_rename 'Production.FK_Product_UnitMeasure_WeightUnitMeasureCode', 'Production.Product.FK.UnitMeasure.WeightUnitMeasureCode';
		RAISERROR('	--> FK RENAMED from [Production.FK_Product_UnitMeasure_WeightUnitMeasureCode] to [Production.Product.FK.UnitMeasure.WeightUnitMeasureCode]', 0,0) WITH NOWAIT;
	END ELSE BEGIN
		-- does not exist
		RAISERROR('	<--> FK already RENAMED from [Production.FK_Product_UnitMeasure_WeightUnitMeasureCode] to [Production.Product.FK.UnitMeasure.WeightUnitMeasureCode]', 0,0) WITH NOWAIT;
	END
	
	-----
	-- CHECK CONSTRAINTs
	IF EXISTS ( SELECT TOP 1 CONSTRAINT_NAME 
				FROM [INFORMATION_SCHEMA].[TABLE_CONSTRAINTS] 
				WHERE 1=1 AND CONSTRAINT_SCHEMA = 'Production' AND CONSTRAINT_NAME = 'CK_Product_Class' AND TABLE_NAME = 'Product')
	BEGIN
		-- does exist
		RAISERROR('	--> FK RENAMED from [Production.CK_Product_Class] to [Production.Product.CK.Class]', 0,0) WITH NOWAIT;
		EXEC sp_rename 'Production.CK_Product_Class', 'Production.Product.CK.Class';
		RAISERROR('	<-- FK RENAMED from [Production.CK_Product_Class] to [Production.Product.CK.Class] DONE', 0,0) WITH NOWAIT;
	END ELSE BEGIN
		-- does not exist
		RAISERROR('	<--> FK already RENAMED from [Production.CK_Product_Class] to [Production.Product.CK.Class]', 0,0) WITH NOWAIT;
	END
	
	IF EXISTS ( SELECT TOP 1 CONSTRAINT_NAME 
				FROM [INFORMATION_SCHEMA].[TABLE_CONSTRAINTS] 
				WHERE 1=1 AND CONSTRAINT_SCHEMA = 'Production' AND CONSTRAINT_NAME = 'CK_Product_DaysToManufacture' AND TABLE_NAME = 'Product')
	BEGIN
		-- does exist
		RAISERROR('	--> FK RENAMED from [Production.CK_Product_DaysToManufacture] to [Production.Product.CK.DaysToManufacture]', 0,0) WITH NOWAIT;
		EXEC sp_rename 'Production.CK_Product_DaysToManufacture', 'Production.Product.CK.DaysToManufacture';
		RAISERROR('	<-- FK RENAMED from [Production.CK_Product_DaysToManufacture] to [Production.Product.CK.DaysToManufacture] DONE', 0,0) WITH NOWAIT;
	END ELSE BEGIN
		-- does not exist
		RAISERROR('	<--> FK already RENAMED from [Production.CK_Product_DaysToManufacture] to [Production.Product.CK.DaysToManufacture]', 0,0) WITH NOWAIT;
	END
	
	IF EXISTS ( SELECT TOP 1 CONSTRAINT_NAME 
				FROM [INFORMATION_SCHEMA].[TABLE_CONSTRAINTS] 
				WHERE 1=1 AND CONSTRAINT_SCHEMA = 'Production' AND CONSTRAINT_NAME = 'CK_Product_ListPrice' AND TABLE_NAME = 'Product')
	BEGIN
		-- does exist
		RAISERROR('	--> FK RENAMED from [Production.CK_Product_ListPrice] to [Production.Product.CK.ListPrice]', 0,0) WITH NOWAIT;
		EXEC sp_rename 'Production.CK_Product_ListPrice', 'Production.Product.CK.ListPrice';
		RAISERROR('	<-- FK RENAMED from [Production.CK_Product_ListPrice] to [Production.Product.CK.ListPrice] DONE', 0,0) WITH NOWAIT;
	END ELSE BEGIN
		-- does not exist
		RAISERROR('	<--> FK already RENAMED from [Production.CK_Product_ListPrice] to [Production.Product.CK.ListPrice]', 0,0) WITH NOWAIT;
	END
	
	IF EXISTS ( SELECT TOP 1 CONSTRAINT_NAME 
				FROM [INFORMATION_SCHEMA].[TABLE_CONSTRAINTS] 
				WHERE 1=1 AND CONSTRAINT_SCHEMA = 'Production' AND CONSTRAINT_NAME = 'CK_Product_ProductLine' AND TABLE_NAME = 'Product')
	BEGIN
		-- does exist
		RAISERROR('	--> FK RENAMED from [Production.CK_Product_ProductLine] to [Production.Product.CK.ProductLine]', 0,0) WITH NOWAIT;
		EXEC sp_rename 'Production.CK_Product_ProductLine', 'Production.Product.CK.ProductLine';
		RAISERROR('	<-- FK RENAMED from [Production.CK_Product_ProductLine] to [Production.Product.CK.ProductLine] DONE', 0,0) WITH NOWAIT;
	END ELSE BEGIN
		-- does not exist
		RAISERROR('	<--> FK already RENAMED from [Production.CK_Product_ProductLine] to [Production.Product.CK.ProductLine]', 0,0) WITH NOWAIT;
	END
	
	IF EXISTS ( SELECT TOP 1 CONSTRAINT_NAME 
				FROM [INFORMATION_SCHEMA].[TABLE_CONSTRAINTS] 
				WHERE 1=1 AND CONSTRAINT_SCHEMA = 'Production' AND CONSTRAINT_NAME = 'CK_Product_ReorderPoint' AND TABLE_NAME = 'Product')
	BEGIN
		-- does exist
		RAISERROR('	--> FK RENAMED from [Production.CK_Product_ReorderPoint] to [Production.Product.CK.ReorderPoint]', 0,0) WITH NOWAIT;
		EXEC sp_rename 'Production.CK_Product_ReorderPoint', 'Production.Product.CK.ReorderPoint';
		RAISERROR('	<-- FK RENAMED from [Production.CK_Product_ReorderPoint] to [Production.Product.CK.ReorderPoint] DONE', 0,0) WITH NOWAIT;
	END ELSE BEGIN
		-- does not exist
		RAISERROR('	<--> FK already RENAMED from [Production.CK_Product_ReorderPoint] to [Production.Product.CK.ReorderPoint]', 0,0) WITH NOWAIT;
	END
	
	IF EXISTS ( SELECT TOP 1 CONSTRAINT_NAME 
				FROM [INFORMATION_SCHEMA].[TABLE_CONSTRAINTS] 
				WHERE 1=1 AND CONSTRAINT_SCHEMA = 'Production' AND CONSTRAINT_NAME = 'CK_Product_SafetyStockLevel' AND TABLE_NAME = 'Product')
	BEGIN
		-- does exist
		RAISERROR('	--> FK RENAMED from [Production.CK_Product_SafetyStockLevel] to [Production.Product.CK.SafetyStockLevel]', 0,0) WITH NOWAIT;
		EXEC sp_rename 'Production.CK_Product_SafetyStockLevel', 'Production.Product.CK.SafetyStockLevel';
		RAISERROR('	<-- FK RENAMED from [Production.CK_Product_SafetyStockLevel] to [Production.Product.CK.SafetyStockLevel] DONE', 0,0) WITH NOWAIT;
	END ELSE BEGIN
		-- does not exist
		RAISERROR('	<--> FK already RENAMED from [Production.CK_Product_SafetyStockLevel] to [Production.Product.CK.SafetyStockLevel]', 0,0) WITH NOWAIT;
	END
	
	IF EXISTS ( SELECT TOP 1 CONSTRAINT_NAME 
				FROM [INFORMATION_SCHEMA].[TABLE_CONSTRAINTS] 
				WHERE 1=1 AND CONSTRAINT_SCHEMA = 'Production' AND CONSTRAINT_NAME = 'CK_Product_SellEndDate' AND TABLE_NAME = 'Product')
	BEGIN
		-- does exist
		RAISERROR('	--> FK RENAMED from [Production.CK_Product_SellEndDate] to [Production.Product.CK.SellEndDate]', 0,0) WITH NOWAIT;
		EXEC sp_rename 'Production.CK_Product_SellEndDate', 'Production.Product.CK.SellEndDate';
		RAISERROR('	<-- FK RENAMED from [Production.CK_Product_SellEndDate] to [Production.Product.CK.SellEndDate] DONE', 0,0) WITH NOWAIT;
	END ELSE BEGIN
		-- does not exist
		RAISERROR('	<--> FK already RENAMED from [Production.CK_Product_SellEndDate] to [Production.Product.CK.SellEndDate]', 0,0) WITH NOWAIT;
	END
	
	IF EXISTS ( SELECT TOP 1 CONSTRAINT_NAME 
				FROM [INFORMATION_SCHEMA].[TABLE_CONSTRAINTS] 
				WHERE 1=1 AND CONSTRAINT_SCHEMA = 'Production' AND CONSTRAINT_NAME = 'CK_Product_StandardCost' AND TABLE_NAME = 'Product')
	BEGIN
		-- does exist
		RAISERROR('	--> FK RENAMED from [Production.CK_Product_StandardCost] to [Production.Product.CK.StandardCost]', 0,0) WITH NOWAIT;
		EXEC sp_rename 'Production.CK_Product_StandardCost', 'Production.Product.CK.StandardCost';
		RAISERROR('	<-- FK RENAMED from [Production.CK_Product_StandardCost] to [Production.Product.CK.StandardCost] DONE', 0,0) WITH NOWAIT;
	END ELSE BEGIN
		-- does not exist
		RAISERROR('	<--> FK already RENAMED from [Production.CK_Product_StandardCost] to [Production.Product.CK.StandardCost]', 0,0) WITH NOWAIT;
	END
	
	IF EXISTS ( SELECT TOP 1 CONSTRAINT_NAME 
				FROM [INFORMATION_SCHEMA].[TABLE_CONSTRAINTS] 
				WHERE 1=1 AND CONSTRAINT_SCHEMA = 'Production' AND CONSTRAINT_NAME = 'CK_Product_Style' AND TABLE_NAME = 'Product')
	BEGIN
		-- does exist
		RAISERROR('	--> FK RENAMED from [Production.CK_Product_Style] to [Production.Product.CK.Style]', 0,0) WITH NOWAIT;
		EXEC sp_rename 'Production.CK_Product_Style', 'Production.Product.CK.Style';
		RAISERROR('	<-- FK RENAMED from [Production.CK_Product_Style] to [Production.Product.CK.Style] DONE', 0,0) WITH NOWAIT;
	END ELSE BEGIN
		-- does not exist
		RAISERROR('	<--> FK already RENAMED from [Production.CK_Product_Style] to [Production.Product.CK.Style]', 0,0) WITH NOWAIT;
	END
	
	IF EXISTS ( SELECT TOP 1 CONSTRAINT_NAME 
				FROM [INFORMATION_SCHEMA].[TABLE_CONSTRAINTS] 
				WHERE 1=1 AND CONSTRAINT_SCHEMA = 'Production' AND CONSTRAINT_NAME = 'CK_Product_Weight' AND TABLE_NAME = 'Product')
	BEGIN
		-- does exist
		RAISERROR('	--> FK RENAMED from [Production.CK_Product_Weight] to [Production.Product.CK.Weight]', 0,0) WITH NOWAIT;
		EXEC sp_rename 'Production.CK_Product_Weight', 'Production.Product.CK.Weight';
		RAISERROR('	<-- FK RENAMED from [Production.CK_Product_Weight] to [Production.Product.CK.Weight] DONE', 0,0) WITH NOWAIT;
	END ELSE BEGIN
		-- does not exist
		RAISERROR('	<--> FK already RENAMED from [Production.CK_Product_Weight] to [Production.Product.CK.Weight]', 0,0) WITH NOWAIT;
	END	

	-----
	-- INDICES
	RAISERROR('	--> RE-CREATE INDEX from [Production.AK_Product_Name] to [Production.Product.AK.Name]', 0,0) WITH NOWAIT;
	DROP INDEX IF EXISTS [AK_Product_Name] ON [Production].[Product];
	DROP INDEX IF EXISTS [Production.Product.AK.Name] ON [Production].[Product];
	CREATE UNIQUE NONCLUSTERED INDEX [Production.Product.AK.Name] ON [Production].[Product] ( [Name] ASC );
	RAISERROR('	<-- RE-CREATE INDEX from [Production.AK_Product_Name] to [Production.Product.AK.Name] DONE', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> RE-CREATE INDEX from [Production.AK_Product_ProductNumber] to [Production.Product.AK.ProductNumber]', 0,0) WITH NOWAIT;
	DROP INDEX IF EXISTS [AK_Product_ProductNumber] ON [Production].[Product];
	DROP INDEX IF EXISTS [Production.Product.AK.ProductNumber] ON [Production].[Product];
	CREATE UNIQUE NONCLUSTERED INDEX [Production.Product.AK.ProductNumber] ON [Production].[Product] ( [ProductNumber] ASC );
	RAISERROR('	<-- RE-CREATE INDEX from [Production.AK_Product_ProductNumber] to [Production.Product.AK.ProductNumber] DONE', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> RE-CREATE INDEX from [Production.AK_Product_rowguid] to [Production.Product.AK.rowguid]', 0,0) WITH NOWAIT;
	DROP INDEX IF EXISTS [AK_Product_rowguid] ON [Production].[Product];
	DROP INDEX IF EXISTS [Production.Product.AK.rowguid] ON [Production].[Product];
	CREATE UNIQUE NONCLUSTERED INDEX [Production.Product.AK.rowguid] ON [Production].[Product] ( [rowguid] ASC );
	RAISERROR('	<-- RE-CREATE INDEX from [Production.AK_Product_rowguid] to [Production.Product.AK.rowguid] DONE', 0,0) WITH NOWAIT;
	-----
COMMIT;
--ROLLBACK;
GO




RAISERROR('
╔═════════════════════════════════════════════════════════════════════════════════════════════════╗
║ STORY - SHORT DESC - WHAT TO CHANGE, e.g. ADD NEW COLUMNS to TABLE [Production].[Config]        ║
╚═════════════════════════════════════════════════════════════════════════════════════════════════╝
', 0,1) WITH NOWAIT;
GO
--Check if TABLE Production.Config exists
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA + '.' + TABLE_NAME + '.' + COLUMN_NAME = N'Production.Config.VAT_Upcoming_ValidFrom')
BEGIN
	BEGIN TRANSACTION;
	RAISERROR('==> Adding new COLUMNS to TABLE [Production].[Config].', 0,0) WITH NOWAIT;
	-----
	ALTER TABLE Production.Config ADD
		AdminEmail_ProcessA varchar(64) NOT NULL CONSTRAINT DF_Config_AdminEmail_ProcessA DEFAULT ('admin-process-a@my-domain.com'),
		AdminEmail_ProcessB varchar(64) NOT NULL CONSTRAINT DF_Config_AdminEmail_ProcessB DEFAULT ('admin-process-b@my-domain.com'),
		AdminEmail_ProcessC varchar(64) NOT NULL CONSTRAINT DF_Config_AdminEmail_ProcessC DEFAULT ('admin-process-c@my-domain.com'),
		Product_LastAllowedOrderingDayOfCurrentMonth tinyint NOT NULL CONSTRAINT DF_Config_Product_LastAllowedOrderingDayOfCurrentMonth DEFAULT 25,
		Product_Expiration_ReminderIntervalInDays tinyint NOT NULL CONSTRAINT DF_Config_Product_Expiration_ReminderIntervalInDays DEFAULT 7,
		Product_Expired_DefermentPeriodInDays tinyint NOT NULL CONSTRAINT DF_Config_Product_Expired_DefermentPeriodInDays DEFAULT 90,
		Product_Expired_Admin_General_DefermentPeriodInDays tinyint NOT NULL CONSTRAINT DF_Config_Product_Expired_Admin_General_DefermentPeriodInDays DEFAULT 180,
		VAT smallmoney NOT NULL CONSTRAINT DF_Config_VAT DEFAULT 0.19,
		VAT_Plus smallmoney NOT NULL CONSTRAINT DF_Config_VAT_Plus DEFAULT 1.19,
		VAT_Upcoming smallmoney NULL,
		VAT_Upcoming_ValidFrom date NULL
	COMMIT;
	--ROLLBACK;
	RAISERROR('<== Adding new COLUMNS to TABLE [Production].[Config] DONE.', 0,0) WITH NOWAIT;
	-----
END ELSE BEGIN
	RAISERROR('<== New COLUMNS for TABLE [Production].[Config] have alredy been added.', 0,0) WITH NOWAIT;
END;
GO


RAISERROR('
╔═════════════════════════════════════════════════════════════════════════════════════════════════╗
║ STORY - SHORT DESC - WHAT TO CHANGE, e.g. ADDED COLUMN ColorCodeHEX to TABLE [Product]          ║
╚═════════════════════════════════════════════════════════════════════════════════════════════════╝
', 0,1) WITH NOWAIT;
GO
--Check if COLUMN ColorCodeHEX exists
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA + '.' + TABLE_NAME + '.' + COLUMN_NAME = N'Production.Product.ColorCodeHEX')
BEGIN
	RAISERROR('<== COLUMN [Production].[Product].ColorCodeHEX for TABLE [Production].[Product] already exists.', 0,0) WITH NOWAIT;
END ELSE BEGIN
	RAISERROR('==> RE-CREATE TABLE [Production].[Product] AND dependent VIEWs', 0,0) WITH NOWAIT;
	BEGIN TRANSACTION;
	DECLARE @v sql_variant;
	-----
	RAISERROR('	==> DROP VIEW dependencies', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> DROP INDICES CONSTRAINTs', 0,0) WITH NOWAIT;
	DROP INDEX IF EXISTS [IX_vProductAndDescription] ON [Production].[vProductAndDescription];
	RAISERROR('	<-- DROP INDICES CONSTRAINTs DONE', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> DROP VIEW [vProductAndDescription]', 0,0) WITH NOWAIT;
	-----
	DROP VIEW IF EXISTS [Production].[vProductAndDescription];
	-----
	RAISERROR('	--> DROP VIEW [vProductAndDescription] DONE', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	<== DROP VIEW dependencies DONE', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> DROP FK CONSTRAINTs', 0,0) WITH NOWAIT;
	-- DROP FK by original name to ensures that there is no error thrown
	ALTER TABLE Production.[Product] DROP CONSTRAINT IF EXISTS FK_Product_ProductModel_ProductModelID;
	ALTER TABLE Production.[Product] DROP CONSTRAINT IF EXISTS FK_Product_ProductSubcategory_ProductSubcategoryID;
	ALTER TABLE Production.[Product] DROP CONSTRAINT IF EXISTS FK_Product_UnitMeasure_SizeUnitMeasureCode;
	ALTER TABLE Production.[Product] DROP CONSTRAINT IF EXISTS FK_Product_UnitMeasure_WeightUnitMeasureCode;
	-----
	-- DROP FK by renamed CONSTRAINT name to ensures that there is no error thrown
	ALTER TABLE Production.[Product] DROP CONSTRAINT IF EXISTS [Production.Product.FK.ProductModel.ProductModelID];
	ALTER TABLE Production.[Product] DROP CONSTRAINT IF EXISTS [Production.Product.FK.ProductSubcategory.ProductSubcategoryID];
	ALTER TABLE Production.[Product] DROP CONSTRAINT IF EXISTS [Production.Product.FK.UnitMeasure.SizeUnitMeasureCode];
	ALTER TABLE Production.[Product] DROP CONSTRAINT IF EXISTS [Production.Product.FK.UnitMeasure.WeightUnitMeasureCode];
	-----
	-- Optionally rename the FK of other tables...
	-- We don`t do this here to stay as simple as possible
	ALTER TABLE Production.BillOfMaterials			DROP CONSTRAINT IF EXISTS FK_BillOfMaterials_Product_ProductAssemblyID;
	ALTER TABLE Production.BillOfMaterials			DROP CONSTRAINT IF EXISTS FK_BillOfMaterials_Product_ComponentID;
	ALTER TABLE Production.ProductCostHistory		DROP CONSTRAINT IF EXISTS FK_ProductCostHistory_Product_ProductID;
	ALTER TABLE Production.ProductDocument			DROP CONSTRAINT IF EXISTS FK_ProductDocument_Product_ProductID;
	ALTER TABLE Production.ProductInventory			DROP CONSTRAINT IF EXISTS FK_ProductInventory_Product_ProductID;
	ALTER TABLE Production.ProductListPriceHistory	DROP CONSTRAINT IF EXISTS FK_ProductListPriceHistory_Product_ProductID;
	ALTER TABLE Production.ProductProductPhoto		DROP CONSTRAINT IF EXISTS FK_ProductProductPhoto_Product_ProductID;
	ALTER TABLE Production.ProductReview			DROP CONSTRAINT IF EXISTS FK_ProductReview_Product_ProductID;
	ALTER TABLE Production.TransactionHistory		DROP CONSTRAINT IF EXISTS FK_TransactionHistory_Product_ProductID;
	ALTER TABLE Production.WorkOrder				DROP CONSTRAINT IF EXISTS FK_WorkOrder_Product_ProductID;
	ALTER TABLE Purchasing.ProductVendor			DROP CONSTRAINT IF EXISTS FK_ProductVendor_Product_ProductID;
	ALTER TABLE Purchasing.PurchaseOrderDetail		DROP CONSTRAINT IF EXISTS FK_PurchaseOrderDetail_Product_ProductID;
	ALTER TABLE Sales.ShoppingCartItem				DROP CONSTRAINT IF EXISTS FK_ShoppingCartItem_Product_ProductID;
	ALTER TABLE Sales.SpecialOfferProduct			DROP CONSTRAINT IF EXISTS FK_SpecialOfferProduct_Product_ProductID;
	RAISERROR('	<-- DROP FK CONSTRAINTs DONE', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> DROP CHECK CONSTRAINTs', 0,0) WITH NOWAIT;
	ALTER TABLE [Purchasing].[PurchaseOrderDetail] DROP CONSTRAINT IF EXISTS [CK_PurchaseOrderDetail_UnitPrice];
	ALTER TABLE [Purchasing].[PurchaseOrderDetail] DROP CONSTRAINT IF EXISTS [CK_PurchaseOrderDetail_RejectedQty];
	ALTER TABLE [Purchasing].[PurchaseOrderDetail] DROP CONSTRAINT IF EXISTS [CK_PurchaseOrderDetail_ReceivedQty];
	ALTER TABLE [Purchasing].[PurchaseOrderDetail] DROP CONSTRAINT IF EXISTS [CK_PurchaseOrderDetail_OrderQty];
	RAISERROR('	<-- DROP CHECK CONSTRAINTs DONE', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> DROP DEFAULT CONSTRAINTs', 0,0) WITH NOWAIT;
	ALTER TABLE Production.[Product] DROP CONSTRAINT IF EXISTS [Production.Product.DF.MakeFlag];
	ALTER TABLE Production.[Product] DROP CONSTRAINT IF EXISTS [Production.Product.DF.FinishedGoodsFlag];
	ALTER TABLE Production.[Product] DROP CONSTRAINT IF EXISTS [Production.Product.DF.rowguid];
	ALTER TABLE Production.[Product] DROP CONSTRAINT IF EXISTS [Production.Product.DF.ModifiedDate];
	RAISERROR('	<-- DROP DEFAULT CONSTRAINTs DONE', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> DROP INDICES CONSTRAINTs', 0,0) WITH NOWAIT;
	DROP INDEX IF EXISTS [Production.Product.AK.Name] ON [Purchasing].[PurchaseOrderDetail];
	DROP INDEX IF EXISTS [Production.Product.AK.ProductNumber] ON [Purchasing].[PurchaseOrderDetail];
	DROP INDEX IF EXISTS [Production.Product.AK.rowguid] ON [Purchasing].[PurchaseOrderDetail];
	DROP INDEX IF EXISTS [IX_PurchaseOrderDetail_ProductID] ON [Purchasing].[PurchaseOrderDetail];
	RAISERROR('	<-- DROP INDICES CONSTRAINTs DONE', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> DROP PK CONSTRAINT', 0,0) WITH NOWAIT;
	ALTER TABLE [Production].[Product] DROP CONSTRAINT IF EXISTS [PK_Product_ProductID]; -- old name
	ALTER TABLE [Production].[Product] DROP CONSTRAINT IF EXISTS [Production.Product.PK.ProductID]; -- new name
	RAISERROR('	<-- DROP PK CONSTRAINT DONE', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> CREATE temp table', 0,0) WITH NOWAIT;
	-----
	CREATE TABLE Production.Tmp_Product
	(
		ProductID int NOT NULL IDENTITY (1, 1),
		ProductModelID int NULL,
		ProductSubcategoryID int NULL,
		SizeUnitMeasureCode nchar(3) NULL,
		WeightUnitMeasureCode nchar(3) NULL,
		Name dbo.Name NOT NULL,
		ProductNumber nvarchar(25) NOT NULL,
		MakeFlag dbo.Flag NOT NULL,
		FinishedGoodsFlag dbo.Flag NOT NULL,
		Color nvarchar(15) NULL,
		ColorCodeHEX nvarchar(6) NULL,
		SafetyStockLevel smallint NOT NULL,
		ReorderPoint smallint NOT NULL,
		StandardCost money NOT NULL,
		ListPrice money NOT NULL,
		Size nvarchar(5) NULL,
		Weight decimal(8, 2) NULL,
		DaysToManufacture int NOT NULL,
		ProductLine nchar(2) NULL,
		Class nchar(2) NULL,
		Style nchar(2) NULL,
		SellStartDate datetime NOT NULL,
		SellEndDate datetime NULL,
		DiscontinuedDate datetime NULL,
		rowguid uniqueidentifier NOT NULL ROWGUIDCOL,
		ModifiedDate datetime NOT NULL,
		CONSTRAINT [Production.Product.PK.ProductID] PRIMARY KEY CLUSTERED ([ProductID] ASC )
	);
	-----
	RAISERROR('	--> CREATE temp table done', 0,0) WITH NOWAIT;
	------
	RAISERROR('	<--> Adding extended properties not necessary', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	<-- ADD DEFAULT CONSTRAINTs', 0,0) WITH NOWAIT;
	ALTER TABLE Production.Tmp_Product ADD CONSTRAINT [Production.Product.DF.MakeFlag]			DEFAULT ((1)) FOR MakeFlag;
	ALTER TABLE Production.Tmp_Product ADD CONSTRAINT [Production.Product.DF.FinishedGoodsFlag] DEFAULT ((1)) FOR FinishedGoodsFlag;
	ALTER TABLE Production.Tmp_Product ADD CONSTRAINT [Production.Product.DF.rowguid]			DEFAULT (newid()) FOR rowguid;
	ALTER TABLE Production.Tmp_Product ADD CONSTRAINT [Production.Product.DF.ModifiedDate]		DEFAULT (getdate()) FOR ModifiedDate;
	-----
	RAISERROR('	<-- ADD DEFAULT CONSTRAINTs DONE', 0,0) WITH NOWAIT;
	-----
	SET IDENTITY_INSERT Production.Tmp_Product ON;
	IF EXISTS(SELECT * FROM Production.Product)
		EXEC('INSERT INTO Production.Tmp_Product 
					(ProductID, ProductModelID, ProductSubcategoryID, SizeUnitMeasureCode, WeightUnitMeasureCode, Name, ProductNumber, MakeFlag, FinishedGoodsFlag, Color, ColorCodeHEX, SafetyStockLevel, ReorderPoint, StandardCost, ListPrice, Size, Weight, DaysToManufacture, ProductLine, Class, Style, SellStartDate, SellEndDate, DiscontinuedDate, rowguid, ModifiedDate)
			SELECT	 ProductID, ProductModelID, ProductSubcategoryID, SizeUnitMeasureCode, WeightUnitMeasureCode, Name, ProductNumber, MakeFlag, FinishedGoodsFlag, Color, NULL,		 SafetyStockLevel, ReorderPoint, StandardCost, ListPrice, Size, Weight, DaysToManufacture, ProductLine, Class, Style, SellStartDate, SellEndDate, DiscontinuedDate, rowguid, ModifiedDate 
			FROM Production.Product WITH (HOLDLOCK TABLOCKX)');
	SET IDENTITY_INSERT Production.Tmp_Product OFF;
	-----
	RAISERROR('	<-- INSERT INTO temp table DONE', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> DROP TABLE Production.Product', 0,0) WITH NOWAIT;
	DROP TABLE Production.[Product]
	RAISERROR('	<-- DROP TABLE Production.Product DONE', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> RENAME [Production].[Tmp_Product] to [Production].[Product]', 0,0) WITH NOWAIT;
	EXECUTE sp_rename N'Production.Tmp_Product', N'Product', 'OBJECT';
	RAISERROR('	<-- RENAME [Production].[Tmp_Product] to [Production].[Product] DONE', 0,0) WITH NOWAIT;
	------
	RAISERROR('	--> Restore INDICES', 0,0) WITH NOWAIT;
	CREATE UNIQUE NONCLUSTERED INDEX [Production.Product.AK.Name] ON Production.Product ( Name );
	CREATE UNIQUE NONCLUSTERED INDEX [Production.Product.AK.ProductNumber] ON Production.Product ( ProductNumber );
	CREATE UNIQUE NONCLUSTERED INDEX [Production.Product.AK.rowguid] ON Production.Product ( rowguid );
	------
	RAISERROR('	<-- Restore INDICES DONE', 0,0) WITH NOWAIT;
	------
	RAISERROR('	--> Restore CHECK CONSTRAINTS', 0,0) WITH NOWAIT;	
	ALTER TABLE Production.[Product] ADD CONSTRAINT [Production.Product.CK.Class]				CHECK ((upper([Class])='H' OR upper([Class])='M' OR upper([Class])='L' OR [Class] IS NULL));
	ALTER TABLE Production.[Product] ADD CONSTRAINT [Production.Product.CK.DaysToManufacture]	CHECK (([DaysToManufacture]>=(0)));
	ALTER TABLE Production.[Product] ADD CONSTRAINT [Production.Product.CK.ListPrice]			CHECK (([ListPrice]>=(0.00)));
	ALTER TABLE Production.[Product] ADD CONSTRAINT [Production.Product.CK.ProductLine]			CHECK ((upper([ProductLine])='R' OR upper([ProductLine])='M' OR upper([ProductLine])='T' OR upper([ProductLine])='S' OR [ProductLine] IS NULL));
	ALTER TABLE Production.[Product] ADD CONSTRAINT [Production.Product.CK.ReorderPoint]		CHECK (([ReorderPoint]>(0)));
	ALTER TABLE Production.[Product] ADD CONSTRAINT [Production.Product.CK.SafetyStockLevel]	CHECK (([SafetyStockLevel]>(0)));
	ALTER TABLE Production.[Product] ADD CONSTRAINT [Production.Product.CK.SellEndDate]			CHECK (([SellEndDate]>=[SellStartDate] OR [SellEndDate] IS NULL));
	ALTER TABLE Production.[Product] ADD CONSTRAINT [Production.Product.CK.StandardCost]		CHECK (([StandardCost]>=(0.00)));
	ALTER TABLE Production.[Product] ADD CONSTRAINT [Production.Product.CK.Style]				CHECK ((upper([Style])='U' OR upper([Style])='M' OR upper([Style])='W' OR [Style] IS NULL))
	ALTER TABLE Production.[Product] ADD CONSTRAINT [Production.Product.CK.Weight]				CHECK (([Weight]>(0.00)));
	------
	RAISERROR('	<-- Restore CHECK CONSTRAINTS DONE', 0,0) WITH NOWAIT;
	------
	RAISERROR('	--> Restore FOREIGN KEY CONSTRAINTS', 0,0) WITH NOWAIT;
	-- ALTER TABLE Production.Product ADD CONSTRAINT <CONSTRAINT-NAME> FOREIGN KEY ( FK-COLUMN-NAME ) REFERENCES <SCHEMA>.<TABLE> ( PK-COLUMN-NAME )
	-- ON UPDATE NO ACTION ON DELETE NO ACTION; -- DEFAULT: ON UPDATE NO ACTION; ON DELETE NO ACTION; This line is NOT necessary and JUST for explaination purpose.
	-----
	ALTER TABLE Production.[Product] ADD CONSTRAINT [Production.Product.FK.UnitMeasure.SizeUnitMeasureCode] FOREIGN KEY ( SizeUnitMeasureCode ) REFERENCES Production.UnitMeasure ( UnitMeasureCode );
	ALTER TABLE Production.[Product] ADD CONSTRAINT [Production.Product.FK.UnitMeasure.WeightUnitMeasureCode] FOREIGN KEY ( WeightUnitMeasureCode ) REFERENCES Production.UnitMeasure ( UnitMeasureCode );
	ALTER TABLE Production.[Product] ADD CONSTRAINT [Production.Product.FK.ProductModel.ProductModelID] FOREIGN KEY ( ProductModelID ) REFERENCES Production.ProductModel ( ProductModelID );
	ALTER TABLE Production.[Product] ADD CONSTRAINT [Production.Product.FK.ProductSubcategory.ProductSubcategoryID] FOREIGN KEY ( ProductSubcategoryID ) REFERENCES Production.ProductSubcategory ( ProductSubcategoryID );
	-----
	ALTER TABLE Production.BillOfMaterials			ADD CONSTRAINT FK_BillOfMaterials_Product_ComponentID FOREIGN KEY ( ComponentID ) REFERENCES Production.Product ( ProductID );
	ALTER TABLE Production.BillOfMaterials			ADD CONSTRAINT FK_BillOfMaterials_Product_ProductAssemblyID FOREIGN KEY ( ProductAssemblyID ) REFERENCES Production.Product ( ProductID );
	ALTER TABLE Production.ProductCostHistory		ADD CONSTRAINT FK_ProductCostHistory_Product_ProductID FOREIGN KEY ( ProductID ) REFERENCES Production.Product ( ProductID );
	ALTER TABLE Production.ProductDocument			ADD CONSTRAINT FK_ProductDocument_Product_ProductID FOREIGN KEY ( ProductID ) REFERENCES Production.Product ( ProductID );
	ALTER TABLE Production.ProductInventory			ADD CONSTRAINT FK_ProductInventory_Product_ProductID FOREIGN KEY ( ProductID ) REFERENCES Production.Product ( ProductID );
	ALTER TABLE Production.ProductListPriceHistory	ADD CONSTRAINT FK_ProductListPriceHistory_Product_ProductID FOREIGN KEY ( ProductID ) REFERENCES Production.Product ( ProductID );
	ALTER TABLE Production.ProductProductPhoto		ADD CONSTRAINT FK_ProductProductPhoto_Product_ProductID FOREIGN KEY ( ProductID ) REFERENCES Production.Product ( ProductID );
	ALTER TABLE Production.ProductReview			ADD CONSTRAINT FK_ProductReview_Product_ProductID FOREIGN KEY ( ProductID ) REFERENCES Production.Product ( ProductID );
	ALTER TABLE Production.TransactionHistory		ADD CONSTRAINT FK_TransactionHistory_Product_ProductID FOREIGN KEY ( ProductID ) REFERENCES Production.Product ( ProductID );
	ALTER TABLE Production.WorkOrder				ADD CONSTRAINT FK_WorkOrder_Product_ProductID FOREIGN KEY ( ProductID ) REFERENCES Production.Product ( ProductID );
	ALTER TABLE Purchasing.ProductVendor			ADD CONSTRAINT FK_ProductVendor_Product_ProductID FOREIGN KEY ( ProductID ) REFERENCES Production.Product ( ProductID );
	ALTER TABLE Purchasing.PurchaseOrderDetail		ADD CONSTRAINT FK_PurchaseOrderDetail_Product_ProductID FOREIGN KEY ( ProductID ) REFERENCES Production.Product ( ProductID );
	ALTER TABLE Sales.SpecialOfferProduct			ADD CONSTRAINT FK_SpecialOfferProduct_Product_ProductID FOREIGN KEY ( ProductID ) REFERENCES Production.Product ( ProductID );
	ALTER TABLE Sales.ShoppingCartItem				ADD CONSTRAINT FK_ShoppingCartItem_Product_ProductID FOREIGN KEY ( ProductID ) REFERENCES Production.Product ( ProductID ); 
	------
	RAISERROR('	<-- Restore FOREIGN KEY CONSTRAINTS DONE', 0,0) WITH NOWAIT;
	------
	RAISERROR('	<--> Restore extended properties not necessary', 0,0) WITH NOWAIT;
	-----
	RAISERROR('<== ADD COLUMN [Production].[Product].ColorCodeHEX for TABLE [Production].[Product] DONE', 0,0) WITH NOWAIT;
	------
	COMMIT;
	--ROLLBACK;
END;
GO


RAISERROR('
╔═════════════════════════════════════════════════════════════════════════════════════════════════╗
║ STORY - SHORT DESC - WHAT TO CHANGE, e.g. CREATE VIEW                                           ║
╚═════════════════════════════════════════════════════════════════════════════════════════════════╝
', 0,1) WITH NOWAIT;
GO
BEGIN TRANSACTION
	RAISERROR('==> RE-CREATE VIEW [Production].[vProductAndDescription]', 0,0) WITH NOWAIT;
	RAISERROR('	--> RE-CREATE VIEW [Production].[vProductAndDescription]', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> DROP VIEW [vProductAndDescription]', 0,0) WITH NOWAIT;
	-----
	DROP VIEW IF EXISTS [Production].[vProductAndDescription];
	-----
	RAISERROR('	--> DROP VIEW [vProductAndDescription] DONE', 0,0) WITH NOWAIT;
	GO
	CREATE VIEW [Production].[vProductAndDescription] 
	WITH SCHEMABINDING 
	AS 
	-- View (indexed or standard) to display products and product descriptions by language.
	SELECT 
		p.[ProductID] 
		,p.[Name] 
		,pm.[Name] AS [ProductModel] 
		,pmx.[CultureID] 
		,pd.[Description] 
	FROM [Production].[Product] p 
		INNER JOIN [Production].[ProductModel] pm ON p.[ProductModelID] = pm.[ProductModelID] 
		INNER JOIN [Production].[ProductModelProductDescriptionCulture] pmx ON pm.[ProductModelID] = pmx.[ProductModelID] 
		INNER JOIN [Production].[ProductDescription] pd  ON pmx.[ProductDescriptionID] = pd.[ProductDescriptionID];
	GO
	RAISERROR('	<-- RE-CREATE VIEW [Production].[vProductAndDescription]', 0,0) WITH NOWAIT;
	RAISERROR('	--> RE-CREATE INDEX FOR [Production].[vProductAndDescription]', 0,0) WITH NOWAIT;
	CREATE UNIQUE CLUSTERED INDEX [IX_vProductAndDescription] ON [Production].[vProductAndDescription] ( [CultureID] ASC, [ProductID] ASC );
	RAISERROR('	<-- RE-CREATE INDEX FOR [Production].[vProductAndDescription] DONE', 0,0) WITH NOWAIT;
	RAISERROR('	--> RE-CREATE extended properties [Production].[vProductAndDescription]', 0,0) WITH NOWAIT;
	GO
	------
	RAISERROR('	<--> Restore extended properties not necessary', 0,0) WITH NOWAIT;
	-----	
	RAISERROR('<== RE-CREATE VIEW [Production].[vProductAndDescription]', 0,0) WITH NOWAIT;
	------
COMMIT;
--ROLLBACK;
GO
RAISERROR('<== RE-CREATE TABLE [Production].[Product] AND dependent VIEWs DONE', 0,0) WITH NOWAIT;
GO


RAISERROR('
╔═════════════════════════════════════════════════════════════════════════════════════════════════╗
║ STORY - SHORT DESC - WHAT TO CHANGE, e.g. ADD COLUMN TO EXISTING TABLE with DEFAULT VALUES      ║
╚═════════════════════════════════════════════════════════════════════════════════════════════════╝
', 0,1) WITH NOWAIT;
GO
--Check if COLUMN KML_AdminEmail_TotalLossMaintenance exists
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA + '.' + TABLE_NAME + '.' + COLUMN_NAME = N'Production.Config.AdminEmail_ProcessD')
BEGIN
	RAISERROR('<==> COLUMN Production.Config.AdminEmail_ProcessD for TABLE [Production].[Config] already exists.', 0,0) WITH NOWAIT;
END ELSE BEGIN
	BEGIN TRANSACTION
	RAISERROR('==> ADD COLUMN Production.Config.AdminEmail_ProcessD for TABLE [Production].[Config].', 0,0) WITH NOWAIT;
	RAISERROR('	--> DROP DEFAULT CONSTRAINT', 0,0) WITH NOWAIT;
	-----
	ALTER TABLE Production.Config DROP CONSTRAINT IF EXISTS [Production.Config.DF.AdminEmail];
	ALTER TABLE Production.Config DROP CONSTRAINT IF EXISTS [Production.Config.DF.AdminEmail_ProcessA];
	ALTER TABLE Production.Config DROP CONSTRAINT IF EXISTS [Production.Config.DF.AdminEmail_ProcessB];
	ALTER TABLE Production.Config DROP CONSTRAINT IF EXISTS [Production.Config.DF.AdminEmail_ProcessC];
	ALTER TABLE Production.Config DROP CONSTRAINT IF EXISTS [Production.Config.DF.Product_LastAllowedOrderingDayOfCurrentMonth];
	ALTER TABLE Production.Config DROP CONSTRAINT IF EXISTS [Production.Config.DF.Product_Expiration_ReminderIntervalInDays];
	ALTER TABLE Production.Config DROP CONSTRAINT IF EXISTS [Production.Config.DF.Product_Expired_DefermentPeriodInDays];
	ALTER TABLE Production.Config DROP CONSTRAINT IF EXISTS [Production.Config.DF.Product_Expired_Admin_General_DefermentPeriodInDays];
	ALTER TABLE Production.Config DROP CONSTRAINT IF EXISTS [Production.Config.DF.VAT];
	ALTER TABLE Production.Config DROP CONSTRAINT IF EXISTS [Production.Config.DF.VAT_Plus];
	ALTER TABLE Production.Config DROP CONSTRAINT IF EXISTS [Production.Config.DF.VAT_Upcoming];
	ALTER TABLE Production.Config DROP CONSTRAINT IF EXISTS [Production.Config.DF.VAT_Upcoming_ValidFrom];
	-----
	RAISERROR('	<-- DROP DEFAULT CONSTRAINT DONE', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> DROP PK CONSTRAINT', 0,0) WITH NOWAIT;
	-----
	ALTER TABLE Production.Config DROP CONSTRAINT IF EXISTS [Production.Config.PK.ConfigID];
	-----
	RAISERROR('	--> DROP PK CONSTRAINT DONE', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> CREATE temp table', 0,0) WITH NOWAIT;
	-----
	CREATE TABLE Production.Tmp_Config 
	(
		ConfigID bigint NOT NULL IDENTITY (1, 1),
		AdminEmail varchar(64) NOT NULL,
		AdminEmail_ProcessA varchar(64) NOT NULL,
		AdminEmail_ProcessB varchar(64) NOT NULL,
		AdminEmail_ProcessC varchar(64) NOT NULL,
		AdminEmail_ProcessD varchar(64) NOT NULL,
		Product_LastAllowedOrderingDayOfCurrentMonth tinyint NOT NULL,
		Product_Expiration_ReminderIntervalInDays tinyint NOT NULL,
		Product_Expired_DefermentPeriodInDays tinyint NOT NULL,
		Product_Expired_Admin_General_DefermentPeriodInDays tinyint NOT NULL,
		VAT smallmoney NOT NULL,
		VAT_Plus smallmoney NOT NULL,
		VAT_Upcoming smallmoney NULL,
		VAT_Upcoming_ValidFrom date NULL,
		CONSTRAINT [Production.Config.PK.ConfigID] PRIMARY KEY CLUSTERED ([ConfigID] ASC)
	);
	-----
	RAISERROR('	--> CREATE temp table done', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	<-- ADD DEFAULT CONSTRAINTs', 0,0) WITH NOWAIT;
	ALTER TABLE Production.Tmp_Config ADD CONSTRAINT [Production.Config.DF.AdminEmail] DEFAULT ('admin@my-domain.com') FOR AdminEmail;
	ALTER TABLE Production.Tmp_Config ADD CONSTRAINT [Production.Config.DF.AdminEmail_ProcessA] DEFAULT ('admin-process-a@my-domain.com') FOR AdminEmail_ProcessA;
	ALTER TABLE Production.Tmp_Config ADD CONSTRAINT [Production.Config.DF.AdminEmail_ProcessB] DEFAULT ('admin-process-b@my-domain.com') FOR AdminEmail_ProcessB;
	ALTER TABLE Production.Tmp_Config ADD CONSTRAINT [Production.Config.DF.AdminEmail_ProcessC] DEFAULT ('admin-process-c@my-domain.com') FOR AdminEmail_ProcessC;
	ALTER TABLE Production.Tmp_Config ADD CONSTRAINT [Production.Config.DF.AdminEmail_ProcessD] DEFAULT ('admin-process-d@my-domain.com') FOR AdminEmail_ProcessD;
	ALTER TABLE Production.Tmp_Config ADD CONSTRAINT [Production.Config.DF.Product_LastAllowedOrderingDayOfCurrentMonth] DEFAULT ((25)) FOR Product_LastAllowedOrderingDayOfCurrentMonth;
	ALTER TABLE Production.Tmp_Config ADD CONSTRAINT [Production.Config.DF.Product_Expiration_ReminderIntervalInDays] DEFAULT ((7)) FOR Product_Expiration_ReminderIntervalInDays;
	ALTER TABLE Production.Tmp_Config ADD CONSTRAINT [Production.Config.DF.Product_Expired_DefermentPeriodInDays] DEFAULT ((90)) FOR Product_Expired_DefermentPeriodInDays;
	ALTER TABLE Production.Tmp_Config ADD CONSTRAINT [Production.Config.DF.Product_Expired_Admin_General_DefermentPeriodInDays] DEFAULT ((180)) FOR Product_Expired_Admin_General_DefermentPeriodInDays;
	ALTER TABLE Production.Tmp_Config ADD CONSTRAINT [Production.Config.DF.VAT] DEFAULT ((0.19)) FOR VAT;
	ALTER TABLE Production.Tmp_Config ADD CONSTRAINT [Production.Config.DF.VAT_Plus] DEFAULT ((1.19)) FOR VAT_Plus;
	ALTER TABLE Production.Tmp_Config ADD CONSTRAINT [Production.Config.DF.VAT_Upcoming] DEFAULT (NULL) FOR VAT_Upcoming;
	ALTER TABLE Production.Tmp_Config ADD CONSTRAINT [Production.Config.DF.VAT_Upcoming_ValidFrom] DEFAULT (NULL) FOR VAT_Upcoming_ValidFrom;
	-----
	RAISERROR('	<-- ADD DEFAULT CONSTRAINTs DONE', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> INSERT INTO temp table', 0,0) WITH NOWAIT;
	IF EXISTS(SELECT * FROM Production.Config)
		EXEC('INSERT INTO Production.Tmp_Config DEFAULT VALUES');
	-----
	RAISERROR('	<-- INSERT INTO temp table DONE', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> DROP TABLE Production.Config', 0,0) WITH NOWAIT;
	DROP TABLE Production.Config;
	RAISERROR('	<-- DROP TABLE Production.Config DONE', 0,0) WITH NOWAIT;
	-----
	RAISERROR('	--> RENAME [Production].[Tmp_Config] to [Production].[Config]', 0,0) WITH NOWAIT;
	EXECUTE sp_rename N'Production.Tmp_Config', N'Config', 'OBJECT';
	-----
	RAISERROR('	<-- RENAME [Production].[Tmp_Config] to [Production].[Config] DONE', 0,0) WITH NOWAIT;
	COMMIT;
	--ROLLBACK;
	RAISERROR('<== ADD COLUMN Production.Config.AdminEmail_ProcessD for TABLE [Production].[Config].', 0,0) WITH NOWAIT;
END;
GO


RAISERROR('
█▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀█
█ END OF MIGRATION CHANGES                                                                                             █
█▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄█
', 0,0) WITH NOWAIT;
GO

RAISERROR('
╔═════════════════════════════════════════════════════════════════════════════════════════════════╗
║ Common POST-Changes                                                                             ║
╚═════════════════════════════════════════════════════════════════════════════════════════════════╝
', 0,1) WITH NOWAIT;
GO
-- TODO: Move this Block to the ADV-WORK.MIGRATE_000_PreChanges.sql
RAISERROR('==> POST-Changes Script Objects', 0,0) WITH NOWAIT;
:R $(PROJECT_ADVWORK_DATA_ROOT)"\@MigrationScripts\ADV-WORK.MIGRATE_999_END_SCRIPT_OBJECTS.sql"
RAISERROR('<== POST-Changes Script Objects', 0,0) WITH NOWAIT;
GO

GO
IF @@SERVERNAME IN (
	-- PCs
	--'...',	-- ...
	'N-EX4069'	-- Leonhard
	--'...',	-- ...
	--'...',	-- ...
	--'...',	-- ...
) BEGIN
RAISERROR('
╔═════════════════════════════════════════════════════════════════════════════════════════════════╗
║ EXEC DataSync => IMPORT ANY ETL Procedures                                                      ║
╚═════════════════════════════════════════════════════════════════════════════════════════════════╝
', 0,0) WITH NOWAIT;
	-- EXEC your-specific import stored procedure in format:
	-- EXEC DataSync.IMPORT_SCHEMA_TABLE;

	-- EXEC DataSync.IMPORT_SCHEMA_TABLE;
	-- EXEC DataSync.IMPORT_SCHEMA_TABLE;
END;
GO
RAISERROR('
█▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀█
█ --== DONE! ==-- █
█▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄█
', 0,0) WITH NOWAIT;
