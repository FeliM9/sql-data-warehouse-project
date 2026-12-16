/*
=============================================================
Create Bronze Tables
=============================================================
Script Purpose:
    This script creates six tables in the 'bronze' schema of the
    'DataWarehouse' database. Three tables store CRM data and three
    store ERP data. The column order matches the expected CSV layout.

    Run this script after creating the database and the 'bronze'
    schema, then run load_bronze.sql to populate the tables.

WARNING:
    This script drops and recreates all six tables. It removes their
    data, indexes and table-level permissions. Back up anything you
    need to keep. For a routine refresh, run only the load script.
*/

USE [DataWarehouse];

-- Drop the existing tables in a separate batch from CREATE TABLE.
IF OBJECT_ID(N'bronze.crm_cust_info', N'U') IS NOT NULL
    DROP TABLE bronze.crm_cust_info;

IF OBJECT_ID(N'bronze.crm_prd_info', N'U') IS NOT NULL
    DROP TABLE bronze.crm_prd_info;

IF OBJECT_ID(N'bronze.crm_sales_details', N'U') IS NOT NULL
    DROP TABLE bronze.crm_sales_details;

IF OBJECT_ID(N'bronze.erp_loc_a101', N'U') IS NOT NULL
    DROP TABLE bronze.erp_loc_a101;

IF OBJECT_ID(N'bronze.erp_cust_az12', N'U') IS NOT NULL
    DROP TABLE bronze.erp_cust_az12;

IF OBJECT_ID(N'bronze.erp_px_cat_g1v2', N'U') IS NOT NULL
    DROP TABLE bronze.erp_px_cat_g1v2;
GO

USE [DataWarehouse];

-- CRM source tables
CREATE TABLE bronze.crm_cust_info (
    cst_id              INT,
    cst_key             NVARCHAR(50),
    cst_firstname       NVARCHAR(50),
    cst_lastname        NVARCHAR(50),
    cst_material_status NVARCHAR(50),
    cst_gndr            NVARCHAR(50),
    cst_create_date     DATE
);

CREATE TABLE bronze.crm_prd_info (
    prd_id       INT,
    prd_key      NVARCHAR(50),
    prd_nm       NVARCHAR(50),
    prd_cost     INT,
    prd_line     NVARCHAR(50),
    prd_start_dt DATETIME,
    prd_end_dt   DATETIME
);

CREATE TABLE bronze.crm_sales_details (
    sls_ord_num  NVARCHAR(50),
    sls_prd_key  NVARCHAR(50),
    sls_cust_id  INT,
    sls_order_dt INT,
    sls_ship_dt  INT,
    sls_due_dt   INT,
    sls_sales    INT,
    sls_quantity INT,
    sls_price    INT
);

-- ERP source tables
CREATE TABLE bronze.erp_loc_a101 (
    cid   NVARCHAR(50),
    cntry NVARCHAR(50)
);

CREATE TABLE bronze.erp_cust_az12 (
    cid   NVARCHAR(50),
    bdate DATE,
    gen   NVARCHAR(50)
);

CREATE TABLE bronze.erp_px_cat_g1v2 (
    id          NVARCHAR(50),
    cat         NVARCHAR(50),
    subcat      NVARCHAR(50),
    maintenance NVARCHAR(50)
);
GO
