CREATE PROCEDURE [dbo].[Correct_Default_Constraint_Names]
	@top INT = NULL,
	@Prefix	NVARCHAR(10) = ''
AS BEGIN
	SET NOCOUNT ON;

	DECLARE @NAME_PATTERN SYSNAME = N'{schema}.{table}.DF.{column}';

	DECLARE @default_constraints_to_rename TABLE
	(
		table_name				NVARCHAR(300),
		column_name				NVARCHAR(150),
		actual_constraint_name	SYSNAME,
		new_constraint_name		SYSNAME,
		default_value			NVARCHAR(MAX)
	);
	INSERT INTO @default_constraints_to_rename
	SELECT TOP(ISNULL(@top, POWER(2.0, 31)-1))
		table_name				= '[' + S.name + '].[' + O.name + ']',
		column_name				= '[' + C.name + ']',
		actual_constraint_name	= DC.name,
		new_constraint_name		= REPLACE(REPLACE(REPLACE(
									@NAME_PATTERN,
									N'{schema}', S.name),
									N'{table}',  O.name),
									N'{column}', C.name),
		default_value			= DC.definition
	FROM sys.default_constraints DC
		INNER JOIN sys.all_columns C ON DC.object_id = C.default_object_id
		INNER JOIN sys.objects O ON DC.parent_object_id = O.object_id
		INNER JOIN sys.schemas S ON O.schema_id = S.schema_id
	WHERE 1=1
		AND S.name NOT IN ('sys', 'cdc')
		AND DC.name != S.name + '.' + O.name + '.DF.' + C.name;

	DECLARE
		@SQL					NVARCHAR(MAX),
		@table_name				NVARCHAR(300),
		@column_name			NVARCHAR(150),
		@actual_constraint_name	SYSNAME,
		@new_constraint_name	SYSNAME,
		@default_value			NVARCHAR(MAX);

	-- Declare Cursor
	DECLARE default_constraints_to_rename CURSOR FOR
	SELECT *
	FROM @default_constraints_to_rename
	WHERE table_name NOT IN ('[dbo].[sysdiagrams]', '[dbo].[systranschemas]');
	-- Open Cursor
	OPEN default_constraints_to_rename;
	-- Try to read first row
	FETCH NEXT FROM default_constraints_to_rename
	INTO @table_name, @column_name, @actual_constraint_name, @new_constraint_name, @default_value;

	IF @@FETCH_STATUS != 0 BEGIN
		RAISERROR('%sAll DEFAULT constraint names are correct', 0,1, @Prefix) WITH NOWAIT;
		RETURN;
	END;

	RAISERROR('##### Correct Default Constraint Names:START #####', 0,1) WITH NOWAIT;

	WHILE @@FETCH_STATUS = 0 BEGIN
		BEGIN TRANSACTION;
			SET @SQL = REPLACE(REPLACE(
				'
ALTER TABLE {table_name} DROP CONSTRAINT [{actual_constraint_name}];',
				'{table_name}', @table_name),
				'{actual_constraint_name}', @actual_constraint_name);
			SET @SQL = @SQL + REPLACE(REPLACE(REPLACE(REPLACE(
				'
ALTER TABLE {table_name} ADD CONSTRAINT [{new_constraint_name}] DEFAULT {default_value} FOR {column_name};',
				'{table_name}',			@table_name),
				'{new_constraint_name}',@new_constraint_name),
				'{default_value}',		@default_value),
				'{column_name}',		@column_name);
			RAISERROR('%s%s', 0,1, @Prefix, @SQL) WITH NOWAIT;
			EXEC(@SQL);
		COMMIT;

		FETCH NEXT FROM default_constraints_to_rename
		INTO @table_name, @column_name, @actual_constraint_name, @new_constraint_name, @default_value;
	END;

	CLOSE default_constraints_to_rename;
	DEALLOCATE default_constraints_to_rename;

	RAISERROR('##### Correct Default Constraint Names:END #####', 0,1) WITH NOWAIT;
END
/*
EXEC dbo.Correct_Default_Constraint_Names @top=1;
*/
;