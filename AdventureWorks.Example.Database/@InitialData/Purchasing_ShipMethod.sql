-- PK can not be updated until SET IDENTITY_INSERT <SCHEMA>.<TABLE> ON;
SET IDENTITY_INSERT Purchasing.ShipMethod ON;
--TRUNCATE TABLE Purchasing.ShipMethod;
MERGE
	Purchasing.ShipMethod AS TARGET
	USING (VALUES
		--	([ShipMethodID],		[Name],					[ShipBase],	[ShipRate], [rowguid],								[ModifiedDate])
			(0,						'Unknown',				0.01,		0.01,		'00000000-0000-0000-0000-000000000000', '2008-04-30 00:00:00.000'),
			(1,						'XRQ - TRUCK GROUND',	3.95,		0.99,		'6BE756D9-D7BE-4463-8F2C-AE60C710D606', '2008-04-30 00:00:00.000'),
			(2,						'ZY - EXPRESS',			9.95,		1.99,		'3455079B-F773-4DC6-8F1E-2A58649C4AB8', '2008-04-30 00:00:00.000'),
			(3,						'OVERSEAS - DELUXE',	29.95,		2.99,		'22F4E461-28CF-4ACE-A980-F686CF112EC8', '2008-04-30 00:00:00.000'),
			(4,						'OVERNIGHT J-FAST',		21.95,		1.29,		'107E8356-E7A8-463D-B60C-079FFF467F3F', '2008-04-30 00:00:00.000'),
			(5,						'CARGO TRANSPORT 5',	8.99,		1.49,		'B166019A-B134-4E76-B957-2B0490C610ED', '2008-04-30 00:00:00.000')
	) AS SOURCE (ShipMethodID, [Name], ShipBase, ShipRate, rowguid, ModifiedDate) ON 1=1
		AND TARGET.rowguid = SOURCE.rowguid
WHEN MATCHED THEN
	UPDATE SET
		-- All other columns have default values, so we don't update them here
		--TARGET.ShipMethodID			= SOURCE.ShipMethodID,
		TARGET.Name					= SOURCE.Name,
		TARGET.ShipBase				= SOURCE.ShipBase,
		TARGET.ShipRate				= SOURCE.ShipRate,
		TARGET.rowguid				= SOURCE.rowguid,
		TARGET.ModifiedDate			= SOURCE.ModifiedDate
WHEN NOT MATCHED BY TARGET THEN
	INSERT (ShipMethodID, Name, ShipBase, ShipRate, rowguid, ModifiedDate)
	VALUES (SOURCE.ShipMethodID, SOURCE.Name, SOURCE.ShipBase, SOURCE.ShipRate, SOURCE.rowguid, SOURCE.ModifiedDate)
;

SET IDENTITY_INSERT Purchasing.ShipMethod OFF;