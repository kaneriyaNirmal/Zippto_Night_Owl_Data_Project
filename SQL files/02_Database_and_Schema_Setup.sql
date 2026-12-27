/*==========================================================
 PROJECT     : Zippto Night Owl
 MODULE      : Database and Schema Setup
 AUTHOR      : Nirmal Kaneriya
 PURPOSE     : Create the analytical database
==========================================================*/

USE master;
GO

IF DB_ID(N'Zippto_Night_Owl') IS NULL
BEGIN
    CREATE DATABASE Zippto_Night_Owl;
    PRINT 'Zippto_Night_Owl database created successfully.';
END
ELSE
BEGIN
    PRINT 'Zippto_Night_Owl database already exists.';
END;
GO

USE Zippto_Night_Owl;
GO

SELECT
    DB_NAME() AS Active_Database;
GO

SELECT
    name AS Database_Name,
    database_id AS Database_ID,
    create_date AS Creation_Date,
    compatibility_level AS Compatibility_Level,
    collation_name AS Collation,
    recovery_model_desc AS Recovery_Model,
    state_desc AS Database_Status,
    is_read_only AS Is_Read_Only
FROM sys.databases
WHERE name = N'Zippto_Night_Owl';
GO


IF SCHEMA_ID(N'staging') IS NULL
BEGIN
    EXEC(
        N'CREATE SCHEMA staging AUTHORIZATION dbo;'
    );
    PRINT 'Staging schema created successfully.';
END;
GO

IF SCHEMA_ID(N'core') IS NULL
BEGIN
    EXEC(
        N'CREATE SCHEMA core AUTHORIZATION dbo;'
    );
    PRINT 'Core schema created successfully.';
END;
GO

IF SCHEMA_ID(N'analytics') IS NULL
BEGIN
    EXEC(
        N'CREATE SCHEMA analytics AUTHORIZATION dbo;'
    );
    PRINT 'Analytics schema created successfully.';
END;
GO

IF SCHEMA_ID(N'audit') IS NULL
BEGIN
    EXEC(
        N'CREATE SCHEMA audit AUTHORIZATION dbo;'
    );
    PRINT 'Audit schema created successfully.';
END;
GO

IF SCHEMA_ID(N'reporting') IS NULL
BEGIN
    EXEC(
        N'CREATE SCHEMA reporting AUTHORIZATION dbo;'
    );
    PRINT 'Reporting schema created successfully.';
END;
GO

SELECT
    s.name AS Schema_Name,
    USER_NAME(s.principal_id) AS Schema_Owner
FROM sys.schemas AS s
WHERE s.name IN
(
    'staging',
    'core',
    'analytics',
    'audit',
    'reporting'
)
ORDER BY s.name;
GO

IF OBJECT_ID(
    N'core.cost_parameters',
    N'U'
) IS NULL
BEGIN
    CREATE TABLE core.cost_parameters
    (
        parameter_name VARCHAR(100) NOT NULL,
        parameter_value DECIMAL(18,6) NOT NULL,
        parameter_unit VARCHAR(50) NOT NULL,
        source_file VARCHAR(100) NOT NULL,
        description VARCHAR(500) NOT NULL,

        CONSTRAINT PK_cost_parameters
            PRIMARY KEY (parameter_name),
        CONSTRAINT CK_cost_parameters_nonnegative
            CHECK (parameter_value >= 0)
    );
    PRINT 'Cost parameter table created successfully.';
END;
GO


INSERT INTO core.cost_parameters
(
    parameter_name,
    parameter_value,
    parameter_unit,
    source_file,
    description
)

SELECT
    v.parameter_name,
    v.parameter_value,
    v.parameter_unit,
    v.source_file,
    v.description
FROM
(
    VALUES
    (
        'gross_margin_on_goods',
        0.22,
        'Ratio',
        'cost_sheet.json',
        'Gross merchandise margin applied to discounted goods value'
    ),
    (
        'packaging_cost_per_order',
        7.00,
        'INR per order',
        'cost_sheet.json',
        'Packaging expense per eligible delivered order'
    ),
    (
        'night_store_cost_per_store_per_night_inr',
        2300.00,
        'INR per store-night',
        'cost_sheet.json',
        'Fixed operating cost for each night-enabled store per night'
    )
) AS v
(
    parameter_name,
    parameter_value,
    parameter_unit,
    source_file,
    description
)
WHERE NOT EXISTS
(
    SELECT 1
    FROM core.cost_parameters AS cp
    WHERE cp.parameter_name = v.parameter_name
);
GO

SELECT
    parameter_name,
    parameter_value,
    parameter_unit,
    source_file,
    description
FROM core.cost_parameters
ORDER BY parameter_name;
GO

IF
(
    SELECT COUNT(*)
    FROM core.cost_parameters
    WHERE
        (
            parameter_name = 'gross_margin_on_goods'
            AND parameter_value = 0.22
        )
        OR
        (
            parameter_name = 'packaging_cost_per_order'
            AND parameter_value = 7.00
        )
        OR
        (
            parameter_name =
                'night_store_cost_per_store_per_night_inr'
            AND parameter_value = 2300.00
        )
) <> 3
BEGIN
    THROW 50002,
    'Cost parameters do not match the supplied cost sheet.',
    1;
END;
PRINT 'PASS: All official cost parameters verified.';
GO

USE Zippto_Night_Owl;
GO

SELECT

    DB_NAME() AS Database_Name,

    CAST(
        SERVERPROPERTY('ProductVersion')
        AS VARCHAR(50)
    ) AS SQL_Server_Version,

    (
        SELECT COUNT(*)
        FROM sys.schemas
        WHERE name IN
        (
            'staging',
            'core',
            'analytics',
            'audit',
            'reporting'
        )
    ) AS Project_Schemas,

    (
        SELECT COUNT(*)
        FROM core.cost_parameters
    ) AS Cost_Parameters,

    (
        SELECT COUNT(*)
        FROM sys.tables
        WHERE is_ms_shipped = 0
    ) AS User_Tables;
GO
