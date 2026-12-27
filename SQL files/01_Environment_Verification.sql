/*==========================================================
 PROJECT     : Zippto Night Owl
 MODULE      : Environment Verification
 AUTHOR      : Nirmal Kaneriya
 PURPOSE     : Verify SQL Server environment and capabilities
==========================================================*/

USE master;
GO

--SELECT
--    @@SERVERNAME AS Server_Name,
--    SERVERPROPERTY('ProductVersion') AS Product_Version,
--    SERVERPROPERTY('ProductLevel') AS Product_Level,
--    SERVERPROPERTY('Edition') AS Edition,
--    SERVERPROPERTY('EngineEdition') AS Engine_Edition,
--    SERVERPROPERTY('ProductMajorVersion') AS Major_Version;
--GO

--SELECT
--    DB_NAME() AS Current_Database,
--    @@SERVERNAME AS Server_Name,
--    SUSER_SNAME() AS Login_Name,
--    USER_NAME() AS Database_User,
--    HOST_NAME() AS Machine_Name;
--GO

SELECT
    IS_SRVROLEMEMBER('sysadmin')
        AS Is_Sysadmin,

    IS_SRVROLEMEMBER('dbcreator')
        AS Is_Database_Creator,

    IS_SRVROLEMEMBER('bulkadmin')
        AS Is_Bulk_Admin,

    HAS_PERMS_BY_NAME(
        NULL,
        NULL,
        'CREATE ANY DATABASE'
    ) AS Can_Create_Database,

    HAS_PERMS_BY_NAME(
        NULL,
        NULL,
        'ADMINISTER BULK OPERATIONS'
    ) AS Can_Bulk_Import;
GO