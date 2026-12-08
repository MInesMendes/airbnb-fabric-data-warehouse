-- =============================================================================
-- Airbnb Market Data Warehouse — Incremental Load & MERGE Upsert
-- Source Pipeline: PL_INCREMENTAL_LOAD_AIRBNB_MARKET
-- Description: Extracts only new or modified rows from Staging using
--              last_modified_date watermark, then upserts into dw_fact_rentals.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Step 1: Incremental Extraction Query (Copy Data Activity)
-- -----------------------------------------------------------------------------
SELECT *
FROM stg_fact_rentals
WHERE last_modified_date > (
    SELECT ISNULL(MAX(last_modified_date), '1/4/2025') 
    FROM dw_fact_rentals
);

-- -----------------------------------------------------------------------------
-- Step 2: Upsert into Data Warehouse Fact Table (Script Activity)
-- -----------------------------------------------------------------------------
MERGE INTO dw_fact_rentals AS target
USING stg_fact_rentals AS source
ON target.fk_property_ID = source.fk_property_ID
   AND target.fk_date_ID = source.fk_date_ID
   AND target.fk_guest_id = source.fk_guest_id
   AND target.fk_host_ID = source.fk_host_ID
   AND target.fk_payment_id = source.fk_payment_id
WHEN MATCHED THEN
    UPDATE SET
        target.occupancy_rate = source.occupancy_rate,
        target.nightly_rate = source.nightly_rate,
        target.total_revenue = source.total_revenue,
        target.length_of_stay = source.length_of_stay,
        target.lead_time = source.lead_time,
        target.last_modified_date = source.last_modified_date
WHEN NOT MATCHED BY TARGET THEN
    INSERT (fk_property_ID, fk_date_ID, fk_guest_id, fk_host_ID, fk_payment_id,
            occupancy_rate, nightly_rate, total_revenue, length_of_stay, lead_time, last_modified_date)
    VALUES (source.fk_property_ID, source.fk_date_ID, source.fk_guest_id, source.fk_host_ID, source.fk_payment_id,
            source.occupancy_rate, source.nightly_rate, source.total_revenue, source.length_of_stay, source.lead_time, source.last_modified_date);
