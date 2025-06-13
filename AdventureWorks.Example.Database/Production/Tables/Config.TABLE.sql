CREATE TABLE [Production].[Config] (
    [ConfigID]                                            BIGINT       IDENTITY (1, 1) NOT NULL,
    [AdminEmail]                                          VARCHAR (64) CONSTRAINT [DF_Config_AdminEmail] DEFAULT ('admin@example.com') NOT NULL,
    [AdminEmail_ProcessA]                                 VARCHAR (64) CONSTRAINT [DF_Config_AdminEmail_ProcessA] DEFAULT ('admin-process-a@my-domain.com') NOT NULL,
    [AdminEmail_ProcessB]                                 VARCHAR (64) CONSTRAINT [DF_Config_AdminEmail_ProcessB] DEFAULT ('admin-process-b@my-domain.com') NOT NULL,
    [AdminEmail_ProcessC]                                 VARCHAR (64) CONSTRAINT [DF_Config_AdminEmail_ProcessC] DEFAULT ('admin-process-c@my-domain.com') NOT NULL,
    [Product_LastAllowedOrderingDayOfCurrentMonth]        TINYINT      CONSTRAINT [DF_Config_Product_LastAllowedOrderingDayOfCurrentMonth] DEFAULT ((25)) NOT NULL,
    [Product_Expiration_ReminderIntervalInDays]           TINYINT      CONSTRAINT [DF_Config_Product_Expiration_ReminderIntervalInDays] DEFAULT ((7)) NOT NULL,
    [Product_Expired_DefermentPeriodInDays]               TINYINT      CONSTRAINT [DF_Config_Product_Expired_DefermentPeriodInDays] DEFAULT ((90)) NOT NULL,
    [Product_Expired_Admin_General_DefermentPeriodInDays] TINYINT      CONSTRAINT [DF_Config_Product_Expired_Admin_General_DefermentPeriodInDays] DEFAULT ((180)) NOT NULL,
    [VAT]                                                 SMALLMONEY   CONSTRAINT [DF_Config_VAT] DEFAULT ((0.19)) NOT NULL,
    [VAT_Plus]                                            SMALLMONEY   CONSTRAINT [DF_Config_VAT_Plus] DEFAULT ((1.19)) NOT NULL,
    [VAT_Upcoming]                                        SMALLMONEY   NULL,
    [VAT_Upcoming_ValidFrom]                              DATE         NULL,
    CONSTRAINT [Production.Config.PK.ConfigID] PRIMARY KEY CLUSTERED ([ConfigID] ASC)
);
