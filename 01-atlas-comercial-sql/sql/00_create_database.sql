IF DB_ID(N'AtlasComercialDW') IS NULL
BEGIN
    CREATE DATABASE AtlasComercialDW;
END;
GO

USE AtlasComercialDW;
GO

SELECT
    DB_NAME() AS database_name,
    SYSDATETIME() AS created_or_checked_at;
GO

