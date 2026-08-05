-- DMR Vehicle Seed Data
-- Inserts sample vehicles into the DMR database so the field mapping UI has data to work with.
-- Idempotent: checks for existing RegistrationNumber before inserting.
--
-- Usage: sqlcmd -S . -d "<YourDmrDatabaseName>" -i seed-dmr-vehicles.sql
-- The database name follows the pattern Crs#<branch>#Dmr.
-- The full_build_and_run.ps1 script resolves the -d flag automatically.

IF NOT EXISTS (SELECT 1 FROM dbo.DmrVehicles WHERE RegistrationNumber = 'AB12345')
BEGIN
	PRINT 'Seeding DMR vehicle AB12345 (Volkswagen Golf)...'

	INSERT INTO dbo.DmrVehicles (
		DmrIdent, RegistrationNumber, Vin,
		VehicleKindNumber, VehicleKindName, UsageNumber, UsageName,
		MakeNumber, MakeName, ModelNumber, ModelName,
		VariantNumber, VariantName, TypeNumber, TypeName,
		Status, StatusDate, RegistrationStatus, RegistrationStatusDate,
		FirstRegistrationDate, ModelYear,
		TotalWeight, ReadyWeightMin, TechnicalTotalWeight, TrainWeight,
		AxleCount, AxleDistance, DrivingAxles, LargestAxlePressure,
		TrackWidthFront, TrackWidthRear,
		MaxSpeed, DoorCount, SeatsMin, SeatsMax,
		TowingCapable, TowingWeightWithoutBrakes, TowingWeightWithBrakes,
		NCAPTest, SuitableForTaxi, Is30PctVan, TrafficDamage,
		WheelTireInfo, OtherEquipmentNote, VehicleCondition,
		TypeApprovalNumber, TypeApprovalCategory,
		NormNumber, NormName, CreatedFrom, VinPlacement
	) VALUES (
		'DMR-SEED-001', 'AB12345', 'WVWZZZ3CZWE123456',
		1, 'Personbil', 1, 'Privat personkørsel',
		'169', 'VOLKSWAGEN', '060', 'GOLF',
		'083', '1.6 TDI Comfortline BMT', '002', 'AU',
		'Registreret', '2022-03-15', 'Registreret', '2022-03-15',
		'2022-01-20', 2022,
		1905, 1385, 1905, 3180,
		2, 2631, 1, 980,
		1535, 1520,
		200, 4, 5, 5,
		1, 750, 1500,
		1, 0, 0, 0,
		'205/55R16 91V', 'Klimaanlæg, fartpilot, parkeringssensor bag', 'Normal',
		'e1*2007/46*0527*17', 'M1',
		6, 'Euro 6', 'Statistik', 'Dørplade venstre side'
	);

	DECLARE @VehicleId1 INT = SCOPE_IDENTITY();

	INSERT INTO dbo.DmrVehicleMotors (Id, CylinderCount, Displacement, MaxPower, Mileage, MileageDocumented, EngineCode, StationaryNoise, DrivingNoise, StationaryNoiseRpm, InnovativeTech)
	VALUES (@VehicleId1, 4, 1598.0, 85.0, 45200, 1, 'DGTE', 72.0, 69.5, 3000, 0);

	INSERT INTO dbo.DmrVehicleEmissionsProfiles (Id, EmissionCO, EmissionHCPlusNOX, EmissionNOX, Particles, SmokeDensity, SmokeDensityRpm, ParticleFilter)
	VALUES (@VehicleId1, 0.28, 0.14, 0.06, 0.001, 0.15, 3000, 1);

	INSERT INTO dbo.DmrVehicleInspections (Id, InspectionType, InspectionDate, Result, Status, StatusDate, Mileage)
	VALUES (@VehicleId1, 'Periodisk syn', '2025-11-08', 'Godkendt', 'Godkendt', '2025-11-08', 42100);

	INSERT INTO dbo.DmrVehicleFuels (VehicleId, FuelTypeNumber, FuelTypeName, KmPerLiter, CO2Emission, IsPrimary)
	VALUES (@VehicleId1, 1, 'Diesel', 22.7, 104.0, 1);

	INSERT INTO dbo.DmrVehicleEquipment (VehicleId, Count, TypeNumber, TypeName, VisibleAtInspection, VisibleAtQuery, VisibleAtStandardCreation)
	VALUES
		(@VehicleId1, 1, 10, 'Airbag, fører', 1, 1, 1),
		(@VehicleId1, 1, 11, 'Airbag, passager', 1, 1, 1),
		(@VehicleId1, 2, 12, 'Sideairbag', 1, 1, 1),
		(@VehicleId1, 1, 40, 'Katalysator', 1, 1, 1),
		(@VehicleId1, 1, 50, 'Blokeringsfri bremser (ABS)', 1, 0, 1);

	INSERT INTO dbo.DmrVehiclePermits (VehicleId, TypeNumber, TypeName, ValidFrom, Comment)
	VALUES (@VehicleId1, 1, 'Kørselstilladelse', '2022-01-20', NULL);

	PRINT '  -> Vehicle AB12345 seeded with motor, environment, inspection, fuel, equipment, permit.'
END
ELSE
	PRINT 'Vehicle AB12345 already exists, skipping.'

IF NOT EXISTS (SELECT 1 FROM dbo.DmrVehicles WHERE RegistrationNumber = 'CD67890')
BEGIN
	PRINT 'Seeding DMR vehicle CD67890 (Tesla Model 3)...'

	INSERT INTO dbo.DmrVehicles (
		DmrIdent, RegistrationNumber, Vin,
		VehicleKindNumber, VehicleKindName, UsageNumber, UsageName,
		MakeNumber, MakeName, ModelNumber, ModelName,
		VariantNumber, VariantName, TypeNumber, TypeName,
		Status, StatusDate, RegistrationStatus, RegistrationStatusDate,
		FirstRegistrationDate, ModelYear,
		TotalWeight, ReadyWeightMin, TechnicalTotalWeight, TrainWeight,
		AxleCount, AxleDistance, DrivingAxles, LargestAxlePressure,
		TrackWidthFront, TrackWidthRear,
		MaxSpeed, DoorCount, SeatsMin, SeatsMax,
		TowingCapable, TowingWeightWithoutBrakes, TowingWeightWithBrakes,
		NCAPTest, SuitableForTaxi, Is30PctVan, TrafficDamage,
		WheelTireInfo, VehicleCondition,
		TypeApprovalNumber, TypeApprovalCategory,
		NormNumber, NormName, CreatedFrom, VinPlacement
	) VALUES (
		'DMR-SEED-002', 'CD67890', '5YJ3E7EA1NF123456',
		1, 'Personbil', 1, 'Privat personkørsel',
		'521', 'TESLA', '001', 'MODEL 3',
		'014', 'Long Range AWD', '001', 'Model 3',
		'Registreret', '2023-06-10', 'Registreret', '2023-06-10',
		'2023-05-22', 2023,
		2232, 1830, 2232, 3232,
		2, 2875, 2, 1050,
		1580, 1580,
		233, 4, 5, 5,
		1, 750, 1000,
		1, 0, 0, 0,
		'235/45R18', 'Normal',
		'e13*2018/858*00166*03', 'M1',
		0, 'Elbil', 'Statistik', 'Instrumentpanel'
	);

	DECLARE @VehicleId2 INT = SCOPE_IDENTITY();

	INSERT INTO dbo.DmrVehicleMotors (Id, CylinderCount, Displacement, MaxPower, Mileage, MileageDocumented, EngineCode, StationaryNoise, DrivingNoise, StationaryNoiseRpm, InnovativeTech)
	VALUES (@VehicleId2, 0, 0.0, 366.0, 18500, 1, NULL, 0.0, 68.0, NULL, 1);

	INSERT INTO dbo.DmrVehicleEmissionsProfiles (Id, EmissionCO, EmissionHCPlusNOX, EmissionNOX, Particles, SmokeDensity, SmokeDensityRpm, ParticleFilter)
	VALUES (@VehicleId2, 0.0, 0.0, 0.0, 0.0, 0.0, NULL, 0);

	INSERT INTO dbo.DmrVehicleInspections (Id, InspectionType, InspectionDate, Result, Status, StatusDate, Mileage)
	VALUES (@VehicleId2, 'Registreringssyn', '2023-05-20', 'Godkendt', 'Godkendt', '2023-05-20', 15);

	INSERT INTO dbo.DmrVehicleFuels (VehicleId, FuelTypeNumber, FuelTypeName, KmPerLiter, CO2Emission, IsPrimary)
	VALUES (@VehicleId2, 4, 'Elektricitet', NULL, 0.0, 1);

	INSERT INTO dbo.DmrVehicleEquipment (VehicleId, Count, TypeNumber, TypeName, VisibleAtInspection, VisibleAtQuery, VisibleAtStandardCreation)
	VALUES
		(@VehicleId2, 1, 10, 'Airbag, fører', 1, 1, 1),
		(@VehicleId2, 1, 11, 'Airbag, passager', 1, 1, 1),
		(@VehicleId2, 2, 12, 'Sideairbag', 1, 1, 1),
		(@VehicleId2, 1, 50, 'Blokeringsfri bremser (ABS)', 1, 0, 1);

	INSERT INTO dbo.DmrVehiclePermits (VehicleId, TypeNumber, TypeName, ValidFrom, Comment)
	VALUES (@VehicleId2, 1, 'Kørselstilladelse', '2023-05-22', NULL);

	PRINT '  -> Vehicle CD67890 seeded with motor, environment, inspection, fuel, equipment, permit.'
END
ELSE
	PRINT 'Vehicle CD67890 already exists, skipping.'

-- Seed a completed import log so the UI shows a successful import
IF NOT EXISTS (SELECT 1 FROM dbo.DmrImportOperations WHERE FileName = 'seed-data-import')
BEGIN
	INSERT INTO dbo.DmrImportOperations (FileName, StartedAt, CompletedAt, Status, TotalRecords, ErrorCount, ErrorDetails, CreatedAt, UpdatedAt)
	VALUES ('seed-data-import', SYSDATETIMEOFFSET(), SYSDATETIMEOFFSET(), 1, 2, 0, NULL, SYSDATETIMEOFFSET(), SYSDATETIMEOFFSET());

	PRINT 'Import log entry created.'
END

PRINT 'DMR seed data complete.'
