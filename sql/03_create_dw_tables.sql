/* ==========================================================================
 * Script file for BI I 2024-2025
 * ==========================================================================
 * Creation of the AIRBNB Market Tables 
 * ---------------------------------------------------------------------------

 * ----------------------------------------------------------------------------
 * Clearing the DATA WAREHOUSE of existing tables, so we can run the CREATE script
 * ----------------------------------------------------------------------------
 *
 * We highlight these statements and RUN them:
 *
 */
  
        DROP TABLE fact_rentals;
        DROP TABLE dim_property;
        DROP TABLE dim_date;
        DROP TABLE dim_host;
        DROP TABLE dim_guest;
        DROP TABLE dim_payment;



-- the dimension table for properties, with various descriptive attributes
CREATE TABLE dim_property (
    sk_property          INT          NOT NULL,
    property_ID          INT          NOT NULL,   -- Unique identifier for properties
    host_type        VARCHAR(100) NOT NULL,   -- Type of the property (professional, single owner etc.,)
    street_name          VARCHAR(100) NOT NULL,   -- Street name
    city_name            VARCHAR(100) NOT NULL,   -- City name
    zip_code             INT          NOT NULL,   -- Postal code
    longitude_number     VARCHAR(50)  NOT NULL,   -- Longitude
    latitude_number      VARCHAR(50)  NOT NULL,   -- Latitude
    number_of_bedrooms   INT          NOT NULL,   -- Number of bedrooms
    number_of_bathrooms  DECIMAL(18, 2) NOT NULL,   -- Number of bathrooms
    guest_capacity       INT          NOT NULL,   -- Maximum numbr of guests it can fit
    pool                 INT NOT NULL,                            -- 1 = TRUE, 0 = FALSE
    hot_tub              INT NOT NULL                           -- 1 = TRUE, 0 = FALSE
);

-- the dimension table for dates, covering common time-related attributes
CREATE TABLE dim_date (
    sk_date              INT          NOT NULL,   -- Surrogate key
    year                 INT          NOT NULL,   -- Year
    quarter              INT          NOT NULL,   -- Quarter
    season_name          VARCHAR(50)  NOT NULL,   -- Season (e.g., Winter, Spring)
    month                INT          NOT NULL,   -- Month (1-12)
    month_name           VARCHAR(50)  NOT NULL    -- Full name of the month
);

-- the dimension table for hosts, including detailed information
CREATE TABLE dim_host (
    sk_host             INT            NOT NULL,
    host_ID              INT          NOT NULL,   -- Unique identifier for hosts
    host_name            VARCHAR(50)  NOT NULL,   -- Host name (e.g., First, Last)
    host_rating          DECIMAL(4, 2) NULL,      -- Rating of the host
    superhost            INT      NOT NULL        -- Indicates if the host is a Superhost 1 = TRUE, 0 = FALSE

);

-- the dimension table for guests, capturing guest details
CREATE TABLE dim_guest (
    sk_guest            INT            NOT NULL,
    guest_id             INT  NOT NULL,   -- Unique identifier for guests
    guest_full_name      VARCHAR(100) NOT NULL,   -- Full name of the guest
    guest_country        VARCHAR(50)  NOT NULL,   -- Guest's country of origin
    guest_phone_number   VARCHAR(20)  NOT NULL    -- Guest's phone number
);

-- the dimension table for payments, detailing payment methods and types
CREATE TABLE dim_payment (
    sk_payment           INT             NOT NULL,
    payment_id           VARCHAR(50)  NOT NULL,   -- Unique identifier for payment transactions
    payment_category     VARCHAR(50)  NOT NULL,   -- Category of the payment 
    payment_type         VARCHAR(50)  NOT NULL,   -- Type of payment 
    payment_method       VARCHAR(50)  NOT NULL    -- Method of payment 
);

-- the Fact table for rentals, with metrics and foreign key relationships
CREATE TABLE fact_rentals (
    fk_property_ID       INT          NOT NULL,   -- FK referencing dim_property(property_ID)
    fk_date_ID           INT          NOT NULL,   -- FK referencing dim_date(sk_date)
    fk_host_ID           INT          NOT NULL,   -- FK referencing dim_host(host_ID)
    fk_guest_id          INT          NOT NULL,   -- FK referencing dim_guest(guest_id)
    fk_payment_id        INT  NOT NULL,   -- FK referencing dim_payment(payment_id)
    occupancy_rate       INT          NOT NULL,   -- Occupancy Rate
    nightly_rate         DECIMAL(18, 2) NOT NULL, -- Nightly rate
    total_revenue        DECIMAL(18, 2) NOT NULL, -- Revenue generated
    length_of_stay       INT          NOT NULL,   -- Length of stay in days
    lead_time            INT          NOT NULL,    -- Time in days between booking and stay
    last_modified_date   DATETIME2(0)   NOT NULL      -- Adding for incremental load

);