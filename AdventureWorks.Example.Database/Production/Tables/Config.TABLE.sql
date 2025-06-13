CREATE TABLE [Production].[Config] (
    [ConfigID]   BIGINT       IDENTITY (1, 1) NOT NULL,
    [AdminEmail] VARCHAR (64) CONSTRAINT [Production.Config.DF.AdminEmail] DEFAULT ('admin@example.com') NOT NULL,
    CONSTRAINT [Production.Config.PK.ConfigID] PRIMARY KEY CLUSTERED ([ConfigID] ASC)
);
