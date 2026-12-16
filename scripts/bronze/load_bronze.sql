/*
=============================================================
Load CSV Files into the Bronze Layer
=============================================================
Script Purpose:
    This script refreshes six Bronze tables from the CRM and ERP
    source files. Each BULK INSERT starts at the second row to skip
    the header. All six tables are refreshed in one transaction.

Before Running:
    Create the tables with ddl_bronze.sql on first setup. In a local
    copy of this script, replace the dataset folder in all six FROM
    clauses with the absolute path that SQL Server can read.

WARNING:
    TRUNCATE TABLE removes all existing rows from each target table.
    Use complete source files for this refresh. If a load fails or
    a table receives no rows, the script rolls back the refresh.
    A previous run of ddl_bronze.sql is outside this transaction.
*/

USE [DataWarehouse];

-- Run the refresh independently of any other transaction.
IF @@TRANCOUNT <> 0
BEGIN
    RAISERROR('Run the Bronze load in a session with no open transaction.', 16, 1);
    RETURN;
END;

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    -- CRM customers
    TRUNCATE TABLE bronze.crm_cust_info;

    BULK INSERT bronze.crm_cust_info
    FROM 'C:\sql-data-warehouse-project\01_datasets\source_crm\cust_info.csv'
    WITH (
        FIRSTROW = 2,
        FIELDTERMINATOR = ',',
        MAXERRORS = 0,
        TABLOCK
    );

    IF NOT EXISTS (SELECT 1 FROM bronze.crm_cust_info)
        THROW 51001, 'No customer rows were loaded from cust_info.csv.', 1;

    -- CRM products
    TRUNCATE TABLE bronze.crm_prd_info;

    BULK INSERT bronze.crm_prd_info
    FROM 'C:\sql-data-warehouse-project\01_datasets\source_crm\prd_info.csv'
    WITH (
        FIRSTROW = 2,
        FIELDTERMINATOR = ',',
        MAXERRORS = 0,
        TABLOCK
    );

    IF NOT EXISTS (SELECT 1 FROM bronze.crm_prd_info)
        THROW 51002, 'No product rows were loaded from prd_info.csv.', 1;

    -- CRM sales
    TRUNCATE TABLE bronze.crm_sales_details;

    BULK INSERT bronze.crm_sales_details
    FROM 'C:\sql-data-warehouse-project\01_datasets\source_crm\sales_details.csv'
    WITH (
        FIRSTROW = 2,
        FIELDTERMINATOR = ',',
        MAXERRORS = 0,
        TABLOCK
    );

    IF NOT EXISTS (SELECT 1 FROM bronze.crm_sales_details)
        THROW 51003, 'No sales rows were loaded from sales_details.csv.', 1;

    -- ERP customer locations
    TRUNCATE TABLE bronze.erp_loc_a101;

    BULK INSERT bronze.erp_loc_a101
    FROM 'C:\sql-data-warehouse-project\01_datasets\source_erp\LOC_A101.csv'
    WITH (
        FIRSTROW = 2,
        FIELDTERMINATOR = ',',
        MAXERRORS = 0,
        TABLOCK
    );

    IF NOT EXISTS (SELECT 1 FROM bronze.erp_loc_a101)
        THROW 51004, 'No location rows were loaded from LOC_A101.csv.', 1;

    -- ERP customer details
    TRUNCATE TABLE bronze.erp_cust_az12;

    BULK INSERT bronze.erp_cust_az12
    FROM 'C:\sql-data-warehouse-project\01_datasets\source_erp\CUST_AZ12.csv'
    WITH (
        FIRSTROW = 2,
        FIELDTERMINATOR = ',',
        MAXERRORS = 0,
        TABLOCK
    );

    IF NOT EXISTS (SELECT 1 FROM bronze.erp_cust_az12)
        THROW 51005, 'No customer rows were loaded from CUST_AZ12.csv.', 1;

    -- ERP product categories
    TRUNCATE TABLE bronze.erp_px_cat_g1v2;

    BULK INSERT bronze.erp_px_cat_g1v2
    FROM 'C:\sql-data-warehouse-project\01_datasets\source_erp\PX_CAT_G1V2.csv'
    WITH (
        FIRSTROW = 2,
        FIELDTERMINATOR = ',',
        MAXERRORS = 0,
        TABLOCK
    );

    IF NOT EXISTS (SELECT 1 FROM bronze.erp_px_cat_g1v2)
        THROW 51006, 'No category rows were loaded from PX_CAT_G1V2.csv.', 1;

    COMMIT TRANSACTION;
    PRINT 'Bronze refresh complete. Run tests/bronze_checks.sql to review the row counts.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO
