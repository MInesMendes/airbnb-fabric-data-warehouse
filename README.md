# Airbnb Market — Microsoft Fabric Data Warehouse & ELT Pipeline

End-to-end Business Intelligence and Data Warehousing solution built in **Microsoft Fabric** to support **Airbnb price optimization**. The project implements a 3-layer architecture (Lakehouse → Staging Warehouse → Star Schema Data Warehouse) with automated data quality logging and daily incremental loading.

## Business Problem & Objectives
Airbnb hosts face a constant trade-off between maximizing nightly rates and maintaining high occupancy. Using the [Airbnb Market Analysis and Real Estate Sales Data](https://www.kaggle.com/datasets/computingvictor/zillow-market-analysis-and-real-estate-sales-data) dataset (spanning California markets including Yucca Valley, Joshua Tree, Big Bear City, and Big Bear Lake), this Data Warehouse was designed to answer five core business questions:

1. **Seasonality:** Which months and seasons generate the highest occupancy and revenue?
2. **Property & Amenity Demand:** Which property types and features (e.g., pools, hot tubs) perform best by season?
3. **Capacity & Stay Duration:** How should nightly rates be adjusted based on guest capacity and length of stay?
4. **Booking Lead Time:** What is the typical lead time, and how can pricing incentivize early bookings?
5. **Cross-Factor Pricing:** How do lead time and length of stay jointly impact nightly rates across property types?

---

## Architecture Overview

![Microsoft Fabric Architecture](assets/architecture_diagram.png)

1. **Source Layer (`LH_SOURCES_AIRBNB_MARKET`):** Raw CSV files (monthly market analysis, amenities, geolocation, and real estate sales) ingested into a Fabric Lakehouse.
2. **Staging & Data Quality (`STG_AIRBNB_MARKET`):** Dataflows Gen2 handle data cleaning, outlier trimming, median imputation for missing values, and synthetic enrichment for missing host/guest/payment attributes. A dedicated validation pipeline executes SQL quality checks and logs results to `log_quality_checks`.
3. **Data Warehouse (`DW_AIRBNB_MARKET`):** Kimball Star Schema populated via Dataflows and an automated daily **Incremental Load** pipeline using a `last_modified_date` watermark and SQL `MERGE` upsert.
4. **Analytics Layer (`SM Rentals`):** Fabric Semantic Model exposing the Star Schema and analytical hierarchies (*Time*, *Location*, and *Property*) for Power BI reporting.

---

## Dimensional Model (Star Schema)

![Star Schema](assets/star_schema.png)

* **Fact Table (`fact_rentals`):** Stores quantitative metrics (`occupancy_rate`, `nightly_rate`, `total_revenue`, `length_of_stay`, `lead_time`) alongside 5 foreign keys and `last_modified_date` for incremental auditing.
* **Dimensions:** `dim_date`, `dim_property`, `dim_host`, `dim_guest`, and `dim_payment` — modeled with integer Surrogate Keys (`sk_*`).
* **Hierarchies:**
  * **Time:** `Year` → `Season` → `Month`
  * **Location:** `City` → `Zip Code` → `Street`
  * **Property:** `Property Type` → `Bedrooms` → `Bathrooms` → `Living Area`

---

## Pipelines & Data Engineering

### 1. Staging Load (`PL_LOAD_STG_AIRBNB_MARKET`)
Truncates/clears staging tables, loads all 5 staging dimensions in parallel via Dataflows Gen2, and then loads `stg_fact_rentals`.

![Staging Load Pipeline](assets/pipeline_load_staging.png)

### 2. Automated Data Quality Validation (`PL_VALIDATE_AIRBNB_MARKET`)
Runs 4 formal SQL validation rules in parallel against the Staging Warehouse and writes `PASS`/`FAIL` audit records into `dbo.log_quality_checks`:
* **Rule 1:** Business Key uniqueness across dimensions (`host_ID`, `payment_id`, `property_ID`, `guest_id`).
* **Rule 2:** Non-key attribute combination uniqueness to prevent duplicate dimension records.
* **Rule 3:** Composite Primary Key integrity on `stg_fact_rentals`.
* **Rule 4:** Referential integrity checks confirming every Foreign Key in `stg_fact_rentals` matches a valid parent key.

<details>
<summary>View Data Quality Validation Pipeline</summary>

![Data Quality Validation Pipeline](assets/pipeline_validate_dq.png)

</details>

### 3. Incremental Load & Upsert (`PL_INCREMENTAL_LOAD_AIRBNB_MARKET`)
Filters only new or updated staging records using `WHERE last_modified_date > ISNULL(MAX(last_modified_date), ...)` and performs a T-SQL `MERGE` into `dw_fact_rentals`, scheduled to run daily.

![Incremental Load Pipeline](assets/pipeline_incremental_load.png)

---

## Team & Contribution
Academic group project developed for Business Intelligence I (NOVA IMS) with Diogo Barbosa, Maria Inês Mendes, Narin Zekovski, and Vera Thømming.

## Repository Structure

```text
airbnb-fabric-data-warehouse/
├── assets/
│   ├── architecture_diagram.png
│   ├── star_schema.png
│   ├── pipeline_load_staging.png
│   ├── pipeline_validate_dq.png
│   └── pipeline_incremental_load.png
├── pipelines/
│   ├── PL_LOAD_STG_AIRBNB_MARKET.json
│   ├── PL_VALIDATE_AIRBNB_MARKET.json
│   └── PL_INCREMENTAL_LOAD_AIRBNB_MARKET.json
├── sql/
│   ├── 01_create_stg_tables.sql
│   ├── 02_create_log_table.sql
│   ├── 03_create_dw_tables.sql
│   ├── 04_data_quality_validation.sql
│   └── 05_incremental_load_merge.sql
└── README.md
