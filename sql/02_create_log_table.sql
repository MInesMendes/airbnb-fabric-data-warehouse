/* ============================================================================
 * Script file for BI I 2024-2025
 * ============================================================================
 * Creation of Airbnb Marekt LOG table for storing results of Data Quality Checks 
 * ----------------------------------------------------------------------------
*/
-- the Staging Area LOG table to store different types of Quality Checks
CREATE TABLE log_quality_checks (
    id_check            INT             NOT NULL,
    etl_phase           VARCHAR(20)     NOT NULL,
    etl_table           VARCHAR(100)    NOT NULL,
    etl_checktype       VARCHAR(150)    NOT NULL,
    description_result  VARCHAR(150)    NOT NULL,
    etl_result          VARCHAR(10)     NOT NULL
    );
