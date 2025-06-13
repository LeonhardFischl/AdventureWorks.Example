CREATE TABLE [Production].[Config] (
    [ConfigID]                                            BIGINT       IDENTITY (1, 1) NOT NULL,
    [AdminEmail]                                          VARCHAR (64) CONSTRAINT [Production.Config.DF.AdminEmail] DEFAULT ('admin@my-domain.com') NOT NULL,
    [AdminEmail_ProcessA]                                 VARCHAR (64) CONSTRAINT [Production.Config.DF.AdminEmail_ProcessA] DEFAULT ('admin-process-a@my-domain.com') NOT NULL,
    [AdminEmail_ProcessB]                                 VARCHAR (64) CONSTRAINT [Production.Config.DF.AdminEmail_ProcessB] DEFAULT ('admin-process-b@my-domain.com') NOT NULL,
    [AdminEmail_ProcessC]                                 VARCHAR (64) CONSTRAINT [Production.Config.DF.AdminEmail_ProcessC] DEFAULT ('admin-process-c@my-domain.com') NOT NULL,
    [AdminEmail_ProcessD]                                 VARCHAR (64) CONSTRAINT [Production.Config.DF.AdminEmail_ProcessD] DEFAULT ('admin-process-d@my-domain.com') NOT NULL,
    [Product_LastAllowedOrderingDayOfCurrentMonth]        TINYINT      CONSTRAINT [Production.Config.DF.Product_LastAllowedOrderingDayOfCurrentMonth] DEFAULT ((25)) NOT NULL,
    [Product_Expiration_ReminderIntervalInDays]           TINYINT      CONSTRAINT [Production.Config.DF.Product_Expiration_ReminderIntervalInDays] DEFAULT ((7)) NOT NULL,
    [Product_Expired_DefermentPeriodInDays]               TINYINT      CONSTRAINT [Production.Config.DF.Product_Expired_DefermentPeriodInDays] DEFAULT ((90)) NOT NULL,
    [Product_Expired_Admin_General_DefermentPeriodInDays] TINYINT      CONSTRAINT [Production.Config.DF.Product_Expired_Admin_General_DefermentPeriodInDays] DEFAULT ((180)) NOT NULL,
    [VAT]                                                 SMALLMONEY   CONSTRAINT [Production.Config.DF.VAT] DEFAULT ((0.19)) NOT NULL,
    [VAT_Plus]                                            SMALLMONEY   CONSTRAINT [Production.Config.DF.VAT_Plus] DEFAULT ((1.19)) NOT NULL,
    [VAT_Upcoming]                                        SMALLMONEY   CONSTRAINT [Production.Config.DF.VAT_Upcoming] DEFAULT (NULL) NULL,
    [VAT_Upcoming_ValidFrom]                              DATE         CONSTRAINT [Production.Config.DF.VAT_Upcoming_ValidFrom] DEFAULT (NULL) NULL,
    CONSTRAINT [Production.Config.PK.ConfigID] PRIMARY KEY CLUSTERED ([ConfigID] ASC)
);
