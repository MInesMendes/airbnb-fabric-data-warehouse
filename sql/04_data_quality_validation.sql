-- =============================================================================
-- Airbnb Market Data Warehouse — Data Quality Validation Rules (Staging Layer)
-- Source Pipeline: PL_VALIDATE_AIRBNB_MARKET
-- Description: Validates Business Key uniqueness (Rule 1), non-key attribute
--              uniqueness (Rule 2), Fact composite PK integrity (Rule 3), and
--              Referential Integrity between Fact and Dimensions (Rule 4).
--              Results are logged into STG_AIRBNB_MARKET.dbo.log_quality_checks.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Activity: SQL Clear LOG Quality Checks
-- -----------------------------------------------------------------------------
DELETE FROM log_quality_checks;

-- -----------------------------------------------------------------------------
-- Activity: SQL Rule 1 on stg_dim_host
-- -----------------------------------------------------------------------------
INSERT INTO STG_AIRBNB_MARKET.dbo.log_quality_checks
SELECT 
    1 AS id_check,  -- Unique ID for this check
    'Staging Area' AS etl_phase,
    'stg_dim_host' AS etl_table,
    'Check integrity of BK (host_ID)' AS etl_checktype,
    'Number of rows with repeated BK: ' + CAST(COUNT(*) AS VARCHAR) AS description_result,
    CASE 
        WHEN COUNT(*) > 0 THEN 'FAIL' 
        ELSE 'PASS' 
    END AS etl_result
FROM (
    SELECT COUNT(*) AS row_count
    FROM STG_AIRBNB_MARKET.dbo.stg_dim_host
    GROUP BY host_ID
    HAVING COUNT(*) > 1  -- Identify duplicates in host_ID
) AS duplicates;

-- -----------------------------------------------------------------------------
-- Activity: SQL Rule 2 on stg_dim_host
-- -----------------------------------------------------------------------------
INSERT INTO STG_AIRBNB_MARKET.dbo.log_quality_checks
SELECT 
    2 AS id_check,  -- Unique ID for this check
    'Staging Area' AS etl_phase,
    'stg_dim_host' AS etl_table,
    'Check uniqueness of all dimension attributes' AS etl_checktype,
    'Number of rows NOT unique: ' + CAST(COUNT(*) AS VARCHAR) AS description_result,
    CASE 
        WHEN COUNT(*) > 0 THEN 'FAIL' 
        ELSE 'PASS' 
    END AS etl_result
FROM (
    SELECT COUNT(*) AS row_count
    FROM STG_AIRBNB_MARKET.dbo.stg_dim_host
    GROUP BY 
        host_name,
        host_rating,
        superhost
    HAVING COUNT(*) > 1  -- Identify duplicates based on non-BK columns
) AS duplicates;

-- -----------------------------------------------------------------------------
-- Activity: SQL Rule 1 on stg_dim_payment
-- -----------------------------------------------------------------------------
INSERT INTO STG_AIRBNB_MARKET.dbo.log_quality_checks
SELECT 
    1 AS id_check,  -- Unique ID for this check
    'Staging Area' AS etl_phase,
    'stg_dim_payment' AS etl_table,
    'Check integrity of BK (payment_id)' AS etl_checktype,
    'Number of rows with repeated BK: ' + CAST(COUNT(*) AS VARCHAR) AS description_result,
    CASE 
        WHEN COUNT(*) > 0 THEN 'FAIL' 
        ELSE 'PASS' 
    END AS etl_result
FROM (
    SELECT COUNT(*) AS row_count
    FROM STG_AIRBNB_MARKET.dbo.stg_dim_payment
    GROUP BY payment_id
    HAVING COUNT(*) > 1  -- Identify duplicates in payment_id
) AS duplicates;

-- -----------------------------------------------------------------------------
-- Activity: SQL Rule 2 on stg_dim_payment
-- -----------------------------------------------------------------------------
INSERT INTO STG_AIRBNB_MARKET.dbo.log_quality_checks
SELECT 
    2 AS id_check,  -- Unique ID for this check
    'Staging Area' AS etl_phase,
    'stg_dim_payment' AS etl_table,
    'Check uniqueness of all dimension attributes' AS etl_checktype,
    'Number of rows NOT unique: ' + CAST(COUNT(*) AS VARCHAR) AS description_result,
    CASE 
        WHEN COUNT(*) > 0 THEN 'FAIL' 
        ELSE 'PASS' 
    END AS etl_result
FROM (
    SELECT COUNT(*) AS row_count
    FROM STG_AIRBNB_MARKET.dbo.stg_dim_payment
    GROUP BY 
        payment_category,  -- Add all non-key columns
        payment_type,
        payment_method
    HAVING COUNT(*) > 1  -- Identify duplicates based on non-BK columns
) AS duplicates;

-- -----------------------------------------------------------------------------
-- Activity: SQL Rule 1 on stg_dim_property
-- -----------------------------------------------------------------------------
INSERT INTO STG_AIRBNB_MARKET.dbo.log_quality_checks 
SELECT 
    1 AS id_check,  -- Unique ID for this check
    'Staging Area' AS etl_phase,
    'stg_dim_property' AS etl_table,
    'Check integrity of BK (property_ID)' AS etl_checktype,
    'Number of rows with repeated BK: ' + CAST(COUNT(*) AS VARCHAR) AS description_result,
    CASE 
        WHEN COUNT(*) > 0 THEN 'FAIL' 
        ELSE 'PASS' 
    END AS etl_result
FROM (
    SELECT COUNT(*) AS row_count
    FROM STG_AIRBNB_MARKET.dbo.stg_dim_property
    GROUP BY property_ID
    HAVING COUNT(*) > 1  -- Identify duplicates in property_ID
) AS duplicates;

-- -----------------------------------------------------------------------------
-- Activity: SQL Rule 2 on stg_dim_property
-- -----------------------------------------------------------------------------
INSERT INTO STG_AIRBNB_MARKET.dbo.log_quality_checks
SELECT 
    2 AS id_check,  -- Unique ID for this check
    'Staging Area' AS etl_phase,
    'stg_dim_property' AS etl_table,
    'Check uniqueness of all dimension attributes' AS etl_checktype,
    'Number of rows NOT unique: ' + CAST(COUNT(*) AS VARCHAR) AS description_result,
    CASE 
        WHEN COUNT(*) > 0 THEN 'FAIL' 
        ELSE 'PASS' 
    END AS etl_result
FROM (
    SELECT COUNT(*) AS row_count
    FROM STG_AIRBNB_MARKET.dbo.stg_dim_property
    GROUP BY 
        street_name,          -- Street name
        city_name,            -- City name
        zip_code,             -- Postal code
        longitude_number,     -- Longitude
        latitude_number,      -- Latitude
        host_type,            -- Type of the property
        number_of_bedrooms,   -- Number of bedrooms
        number_of_bathrooms,  -- Number of bathrooms
        guest_capacity,       -- Maximum number of guests
        pool,                 -- Pool indicator
        hot_tub               -- Hot tub indicator
    HAVING COUNT(*) > 1  -- Identify duplicate rows based on non-BK columns
) AS duplicates;

-- -----------------------------------------------------------------------------
-- Activity: SQL Rule 3 FK Combinations on stg_fact_rentals
-- -----------------------------------------------------------------------------
INSERT INTO STG_AIRBNB_MARKET.dbo.log_quality_checks
SELECT 
    3 AS ID_CHECK, 
    'Staging Area' AS ETL_PHASE, 
    'stg_fact_rentals' AS ETL_TABLE, 
    'Check integrity of fact PK (combo all FKs)' AS ETL_CHECKTYPE, 
    'Number of rows with repeated PK: ' + CAST(COUNT(row_count) AS VARCHAR) AS DESCRIPTION_RESULT, 
    CASE 
        WHEN COUNT(row_count) > 0 THEN 'FAIL' 
        ELSE 'PASS' 
    END AS ETL_RESULT
FROM (
    SELECT COUNT(*) AS row_count
    FROM STG_AIRBNB_MARKET.dbo.stg_fact_rentals
    GROUP BY fk_guest_id, fk_date_ID, fk_property_ID, fk_payment_id, fk_host_ID
    HAVING COUNT(*) > 1
) AS duplicates;

-- -----------------------------------------------------------------------------
-- Activity: SQL Rule 4 FK Date on stg_fact_rentals
-- -----------------------------------------------------------------------------
INSERT INTO STG_AIRBNB_MARKET.dbo.log_quality_checks
SELECT 
    4 AS ID_CHECK, 
    'Staging Area' AS ETL_PHASE, 
    'stg_fact_rentals' AS ETL_TABLE, 
    'Check parent of FK for Date dimension' AS ETL_CHECKTYPE, 
    'Number of rows without parent key: ' + CAST(COUNT(*) AS VARCHAR) AS DESCRIPTION_RESULT, 
    CASE 
        WHEN COUNT(*) > 0 THEN 'FAIL' 
        ELSE 'PASS' 
    END AS ETL_RESULT
FROM (
    SELECT COUNT(*) AS row_count
    FROM STG_AIRBNB_MARKET.dbo.stg_fact_rentals AS fr
    LEFT JOIN STG_AIRBNB_MARKET.dbo.stg_dim_date AS dd
        ON fr.fk_date_ID = dd.sk_date
    WHERE dd.sk_date IS NULL
) AS missing_fk;

-- -----------------------------------------------------------------------------
-- Activity: SQL Rule 4 FK Guest on stg_fact_rentals
-- -----------------------------------------------------------------------------
INSERT INTO STG_AIRBNB_MARKET.dbo.log_quality_checks
SELECT 
    4 AS ID_CHECK, 
    'Staging Area' AS ETL_PHASE, 
    'stg_fact_rentals' AS ETL_TABLE, 
    'Check parent of FK for Guest dimension' AS ETL_CHECKTYPE, 
    'Number of rows without parent key: ' + CAST(COUNT(*) AS VARCHAR) AS DESCRIPTION_RESULT, 
    CASE 
        WHEN COUNT(*) > 0 THEN 'FAIL' 
        ELSE 'PASS' 
    END AS ETL_RESULT
FROM (
    SELECT COUNT(*) AS row_count
    FROM STG_AIRBNB_MARKET.dbo.stg_fact_rentals AS fr
    LEFT JOIN STG_AIRBNB_MARKET.dbo.stg_dim_guest AS dg
        ON fr.fk_guest_id = dg.guest_id
    WHERE dg.guest_id IS NULL
) AS missing_fk;

-- -----------------------------------------------------------------------------
-- Activity: SQL Rule 4 FK Property on stg_fact_rentals
-- -----------------------------------------------------------------------------
INSERT INTO STG_AIRBNB_MARKET.dbo.log_quality_checks
SELECT 
    4 AS ID_CHECK, 
    'Staging Area' AS ETL_PHASE, 
    'stg_fact_rentals' AS ETL_TABLE, 
    'Check parent of FK for Property dimension' AS ETL_CHECKTYPE, 
    'Number of rows without parent key: ' + CAST(COUNT(*) AS VARCHAR) AS DESCRIPTION_RESULT, 
    CASE 
        WHEN COUNT(*) > 0 THEN 'FAIL' 
        ELSE 'PASS' 
    END AS ETL_RESULT
FROM (
    SELECT COUNT(*) AS row_count
    FROM STG_AIRBNB_MARKET.dbo.stg_fact_rentals AS fr
    LEFT JOIN STG_AIRBNB_MARKET.dbo.stg_dim_property AS dp
        ON fr.fk_property_ID = dp.property_ID
    WHERE dp.property_ID IS NULL
) AS missing_fk;

-- -----------------------------------------------------------------------------
-- Activity: SQL Rule 4 FK Payment on stg_fact_rentals
-- -----------------------------------------------------------------------------
INSERT INTO STG_AIRBNB_MARKET.dbo.log_quality_checks
SELECT 
    4 AS ID_CHECK, 
    'Staging Area' AS ETL_PHASE, 
    'stg_fact_rentals' AS ETL_TABLE, 
    'Check parent of FK for Payment dimension' AS ETL_CHECKTYPE, 
    'Number of rows without parent key: ' + CAST(COUNT(*) AS VARCHAR) AS DESCRIPTION_RESULT, 
    CASE 
        WHEN COUNT(*) > 0 THEN 'FAIL' 
        ELSE 'PASS' 
    END AS ETL_RESULT
FROM (
    SELECT COUNT(*) AS row_count
    FROM STG_AIRBNB_MARKET.dbo.stg_fact_rentals AS fr
    LEFT JOIN STG_AIRBNB_MARKET.dbo.stg_dim_payment AS dp
        ON fr.fk_payment_id = dp.payment_id
    WHERE dp.payment_id IS NULL
) AS missing_fk;

-- -----------------------------------------------------------------------------
-- Activity: SQL Rule 4 FK Host on stg_fact_rentals
-- -----------------------------------------------------------------------------
INSERT INTO STG_AIRBNB_MARKET.dbo.log_quality_checks
SELECT 
    4 AS ID_CHECK, 
    'Staging Area' AS ETL_PHASE, 
    'stg_fact_rentals' AS ETL_TABLE, 
    'Check parent of FK for Host dimension' AS ETL_CHECKTYPE, 
    'Number of rows without parent key: ' + CAST(COUNT(*) AS VARCHAR) AS DESCRIPTION_RESULT, 
    CASE 
        WHEN COUNT(*) > 0 THEN 'FAIL' 
        ELSE 'PASS' 
    END AS ETL_RESULT
FROM (
    SELECT COUNT(*) AS row_count
    FROM STG_AIRBNB_MARKET.dbo.stg_fact_rentals AS fr
    LEFT JOIN STG_AIRBNB_MARKET.dbo.stg_dim_host AS dh
        ON fr.fk_host_ID = dh.host_ID
    WHERE dh.host_ID IS NULL
) AS missing_fk;

-- -----------------------------------------------------------------------------
-- Activity: SQL Rule 1 on stg_dim_guest
-- -----------------------------------------------------------------------------
INSERT INTO STG_AIRBNB_MARKET.dbo.log_quality_checks
SELECT 
    1 AS ID_CHECK, 
    'Staging Area' AS ETL_PHASE, 
    'stg_dim_guest' AS ETL_TABLE, 
    'Check integrity of BK (guest_id)' AS ETL_CHECKTYPE, 
    'Number of rows with repeated BK: ' + CAST(COUNT(row_count) AS VARCHAR) AS DESCRIPTION_RESULT, 
    CASE 
        WHEN COUNT(row_count) > 0 THEN 'FAIL' 
        ELSE 'PASS' 
    END AS ETL_RESULT
FROM (
    SELECT COUNT(*) AS row_count
    FROM STG_AIRBNB_MARKET.dbo.stg_dim_guest
    GROUP BY guest_id
    HAVING COUNT(*) > 1  -- Identify duplicates in guest_id
) AS duplicates;

-- -----------------------------------------------------------------------------
-- Activity: SQL Rule 2 on stg_dim_guest
-- -----------------------------------------------------------------------------
INSERT INTO STG_AIRBNB_MARKET.dbo.log_quality_checks
SELECT 
    2 AS ID_CHECK, 
    'Staging Area' AS ETL_PHASE, 
    'stg_dim_guest' AS ETL_TABLE, 
    'Check uniqueness of all dimension attributes' AS ETL_CHECKTYPE, 
    'Number of rows NOT unique: ' + CAST(COUNT(row_count) AS VARCHAR) AS DESCRIPTION_RESULT, 
    CASE 
        WHEN COUNT(row_count) > 0 THEN 'FAIL' 
        ELSE 'PASS' 
    END AS ETL_RESULT
FROM (
    SELECT COUNT(*) AS row_count
    FROM STG_AIRBNB_MARKET.dbo.stg_dim_guest
    GROUP BY 
        guest_full_name, 
        guest_country, 
        guest_phone_number
    HAVING COUNT(*) > 1  -- Identify duplicates based on non-BK columns
) AS duplicates;
