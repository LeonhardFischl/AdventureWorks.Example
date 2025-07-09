# AdventureWorks.Example
AdventureWorks.Example is a sample application that demonstrates how to use the AdventureWorks database with a sql project in Visual Studio 2022.

## AdventureWorks.Example.Database
AdventureWorks.Example.Database is a library that provides access to the AdventureWorks database using a sqlproj project. It includes the necessary migrations and database context to interact with the AdventureWorks database. Furthermore nearly all script objects have been imported from the database. 

### Additional script objects
There are only a few additional script objects that have been added to the project. These scripts are used to "rebuild script objects" or to "delete duplicate lines" within sql files after each build and to "correct default constraints" via script.

### Migrations
We have a convention which uses an "@" prefix for folders that contains custom sql files like migrations, initial scripts, etc.
In the folder "@Migrations" you will find the migration template and the current one. Normally you can separate each migration file by date within a years folder. The migration files are named like "YYYY-MM-DD_Migration.sql" and contain the migration script which has been applied on the production environment of your project.

### Migrations template
You will find the migration template in the folder "@MigrationScripts". This template is used as base line to create new migrations. You can copy this template and rename it to the current Migration.sql. Then you can add your migration script to this file between "Start migration changes" and "End of migration changes". There are some additional file for changing pre and post migration scripts as well as files per schema lik "Purchasing".

### Schema Compare
You can use the schema compare feature of Visual Studio to compare the AdventureWorks.Example.Database project with the AdventureWorks database. This allows you to see the differences between the two and apply any necessary changes. There are some settings you should consider when using schema compare.
For more information about the schema compare feature, see the [Visual Studio documentation](https://learn.microsoft.com/en-us/sql/tools/sql-database-projects/concepts/schema-comparison?view=sql-server-ver17&pivots=sq1-visual-studio).