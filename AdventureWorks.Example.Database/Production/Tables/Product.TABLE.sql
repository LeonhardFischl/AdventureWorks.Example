CREATE TABLE [Production].[Product] (
    [ProductID]             INT              IDENTITY (1, 1) NOT NULL,
    [ProductModelID]        INT              NULL,
    [ProductSubcategoryID]  INT              NULL,
    [SizeUnitMeasureCode]   NCHAR (3)        NULL,
    [WeightUnitMeasureCode] NCHAR (3)        NULL,
    [Name]                  [dbo].[Name]     NOT NULL,
    [ProductNumber]         NVARCHAR (25)    NOT NULL,
    [MakeFlag]              [dbo].[Flag]     CONSTRAINT [Production.Product.DF.MakeFlag] DEFAULT ((1)) NOT NULL,
    [FinishedGoodsFlag]     [dbo].[Flag]     CONSTRAINT [Production.Product.DF.FinishedGoodsFlag] DEFAULT ((1)) NOT NULL,
    [Color]                 NVARCHAR (15)    NULL,
    [ColorCodeHEX]          NVARCHAR (6)     NULL,
    [SafetyStockLevel]      SMALLINT         NOT NULL,
    [ReorderPoint]          SMALLINT         NOT NULL,
    [StandardCost]          MONEY            NOT NULL,
    [ListPrice]             MONEY            NOT NULL,
    [Size]                  NVARCHAR (5)     NULL,
    [Weight]                DECIMAL (8, 2)   NULL,
    [DaysToManufacture]     INT              NOT NULL,
    [ProductLine]           NCHAR (2)        NULL,
    [Class]                 NCHAR (2)        NULL,
    [Style]                 NCHAR (2)        NULL,
    [SellStartDate]         DATETIME         NOT NULL,
    [SellEndDate]           DATETIME         NULL,
    [DiscontinuedDate]      DATETIME         NULL,
    [rowguid]               UNIQUEIDENTIFIER CONSTRAINT [Production.Product.DF.rowguid] DEFAULT (newid()) ROWGUIDCOL NOT NULL,
    [ModifiedDate]          DATETIME         CONSTRAINT [Production.Product.DF.ModifiedDate] DEFAULT (getdate()) NOT NULL,
    CONSTRAINT [Production.Product.PK.ProductID] PRIMARY KEY CLUSTERED ([ProductID] ASC),
    CONSTRAINT [Production.Product.CK.Class] CHECK (upper([Class])='H' OR upper([Class])='M' OR upper([Class])='L' OR [Class] IS NULL),
    CONSTRAINT [Production.Product.CK.DaysToManufacture] CHECK ([DaysToManufacture]>=(0)),
    CONSTRAINT [Production.Product.CK.ListPrice] CHECK ([ListPrice]>=(0.00)),
    CONSTRAINT [Production.Product.CK.ProductLine] CHECK (upper([ProductLine])='R' OR upper([ProductLine])='M' OR upper([ProductLine])='T' OR upper([ProductLine])='S' OR [ProductLine] IS NULL),
    CONSTRAINT [Production.Product.CK.ReorderPoint] CHECK ([ReorderPoint]>(0)),
    CONSTRAINT [Production.Product.CK.SafetyStockLevel] CHECK ([SafetyStockLevel]>(0)),
    CONSTRAINT [Production.Product.CK.SellEndDate] CHECK ([SellEndDate]>=[SellStartDate] OR [SellEndDate] IS NULL),
    CONSTRAINT [Production.Product.CK.StandardCost] CHECK ([StandardCost]>=(0.00)),
    CONSTRAINT [Production.Product.CK.Style] CHECK (upper([Style])='U' OR upper([Style])='M' OR upper([Style])='W' OR [Style] IS NULL),
    CONSTRAINT [Production.Product.CK.Weight] CHECK ([Weight]>(0.00)),
    CONSTRAINT [Production.Product.FK.ProductModel.ProductModelID] FOREIGN KEY ([ProductModelID]) REFERENCES [Production].[ProductModel] ([ProductModelID]),
    CONSTRAINT [Production.Product.FK.ProductSubcategory.ProductSubcategoryID] FOREIGN KEY ([ProductSubcategoryID]) REFERENCES [Production].[ProductSubcategory] ([ProductSubcategoryID]),
    CONSTRAINT [Production.Product.FK.UnitMeasure.SizeUnitMeasureCode] FOREIGN KEY ([SizeUnitMeasureCode]) REFERENCES [Production].[UnitMeasure] ([UnitMeasureCode]),
    CONSTRAINT [Production.Product.FK.UnitMeasure.WeightUnitMeasureCode] FOREIGN KEY ([WeightUnitMeasureCode]) REFERENCES [Production].[UnitMeasure] ([UnitMeasureCode])
);

GO

GO

GO
CREATE UNIQUE NONCLUSTERED INDEX [Production.Product.AK.rowguid]
    ON [Production].[Product]([rowguid] ASC);

GO
CREATE UNIQUE NONCLUSTERED INDEX [Production.Product.AK.ProductNumber]
    ON [Production].[Product]([ProductNumber] ASC);

GO
CREATE UNIQUE NONCLUSTERED INDEX [Production.Product.AK.Name]
    ON [Production].[Product]([Name] ASC);
