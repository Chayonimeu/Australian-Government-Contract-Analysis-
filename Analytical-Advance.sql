CREATE DATABASE austender_2025;

USE austender_2025;



CREATE TABLE agency_dim (
    agency_id INT AUTO_INCREMENT PRIMARY KEY,
    agency_name VARCHAR(255) NOT NULL
);


CREATE TABLE supplier_dim (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(255) NOT NULL
);


CREATE TABLE category_dim (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(255) NOT NULL
);


CREATE TABLE contracts (
    cn_id VARCHAR(50) PRIMARY KEY,
    agency_id INT,
    supplier_id INT,
    category_id INT,
    publish_date DATETIME,
    contract_start_date DATE,
    execution_date DATE,
    contract_end_date DATE,
    value_aud DECIMAL(18,2),
    contract_duration_days INT,
    value_band VARCHAR(50),
    supplier_frequency INT,
    log_value DECIMAL(12,5),

    FOREIGN KEY (agency_id) REFERENCES agency_dim(agency_id),
    FOREIGN KEY (supplier_id) REFERENCES supplier_dim(supplier_id),
    FOREIGN KEY (category_id) REFERENCES category_dim(category_id)
);


CREATE TABLE contracts_staging (
    cn_id TEXT,
    title TEXT,
    agency TEXT,
    publish_date TEXT,
    category TEXT,
    contract_start_date TEXT,
    execution_date TEXT,
    contract_end_date TEXT,
    value_aud TEXT,
    atm_id TEXT,
    supplier_name TEXT,
    last_updated TEXT,
    year TEXT,
    month TEXT,
    month_name TEXT,
    quarter TEXT,
    contract_duration_days TEXT,
    value_band TEXT,
    supplier_frequency TEXT,
    log_value TEXT
);



SET GLOBAL local_infile = 'ON';

USE austender_2025;
LOAD DATA LOCAL INFILE '/Users/chayonimeu/Documents/GitHub/Australian-Government-Contract-Analysis-/austender_cleaned_2025.csv'
INTO TABLE contracts_staging
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM contracts_staging;


INSERT INTO agency_dim (agency_name)
SELECT DISTINCT agency
FROM contracts_staging;

INSERT INTO supplier_dim (supplier_name)
SELECT DISTINCT supplier_name
FROM contracts_staging;

INSERT INTO category_dim (category_name)
SELECT DISTINCT category
FROM contracts_staging;

INSERT INTO contracts (
    cn_id,
    agency_id,
    supplier_id,
    category_id,
    publish_date,
    contract_start_date,
    execution_date,
    contract_end_date,
    value_aud,
    contract_duration_days,
    value_band,
    supplier_frequency,
    log_value
)
SELECT
    s.cn_id,
    a.agency_id,
    sp.supplier_id,
    c.category_id,

    STR_TO_DATE(s.publish_date, '%Y-%m-%d %H:%i:%s'),
    STR_TO_DATE(s.contract_start_date, '%Y-%m-%d'),
    STR_TO_DATE(NULLIF(s.execution_date, ''), '%Y-%m-%d'),
    STR_TO_DATE(s.contract_end_date, '%Y-%m-%d'),

    CAST(s.value_aud AS DECIMAL(18,2)),
    CAST(s.contract_duration_days AS SIGNED),
    s.value_band,
    CAST(s.supplier_frequency AS SIGNED),
    CAST(s.log_value AS DECIMAL(12,5))

FROM contracts_staging s
JOIN agency_dim a ON s.agency = a.agency_name
JOIN supplier_dim sp ON s.supplier_name = sp.supplier_name
JOIN category_dim c ON s.category = c.category_name;

SELECT COUNT(*) FROM contracts;




-- Total Spending by Agency
# Which agencies account for the largest share of procurement spend?

SELECT 
    a.agency_name,
    COUNT(c.cn_id) AS total_contracts,
    SUM(c.value_aud) AS total_spend,
    ROUND(AVG(c.value_aud), 2) AS avg_contract_value
FROM contracts c
JOIN agency_dim a ON c.agency_id = a.agency_id
GROUP BY a.agency_name
ORDER BY total_spend DESC;


-- Top 10 Suppliers by Total Spend

SELECT 
    s.supplier_name,
    COUNT(c.cn_id) AS contract_count,
    SUM(c.value_aud) AS total_spend
FROM contracts c
JOIN supplier_dim s ON c.supplier_id = s.supplier_id
GROUP BY s.supplier_name
ORDER BY total_spend DESC
LIMIT 10;


-- Monthly Spending Trend

SELECT 
    DATE_FORMAT(publish_date, '%Y-%m') AS ym,
    COUNT(*) AS contracts_awarded,
    SUM(value_aud) AS total_spend
FROM contracts
GROUP BY ym
ORDER BY ym;





-- Spending by Category

SELECT 
    cat.category_name,
    SUM(c.value_aud) AS total_spend,
    COUNT(*) AS contract_count
FROM contracts c
JOIN category_dim cat ON c.category_id = cat.category_id
GROUP BY cat.category_name
ORDER BY total_spend DESC;


-- Supplier Concentration (Top 5 Share)

WITH supplier_spend AS (
    SELECT 
        s.supplier_name,
        SUM(c.value_aud) AS total_spend
    FROM contracts c
    JOIN supplier_dim s ON c.supplier_id = s.supplier_id
    GROUP BY s.supplier_name
),
ranked AS (
    SELECT 
        supplier_name,
        total_spend,
        RANK() OVER (ORDER BY total_spend DESC) AS rnk
    FROM supplier_spend
)
SELECT 
    SUM(total_spend) AS top5_spend
FROM ranked
WHERE rnk <= 5;

SELECT SUM(value_aud) FROM contracts;


-- High-Value Contract Share

SELECT 
    value_band,
    COUNT(*) AS contract_count,
    SUM(value_aud) AS total_spend
FROM contracts
GROUP BY value_band
ORDER BY total_spend DESC;



-- Which agency drove the July and September spikes?

SELECT 
    DATE_FORMAT(publish_date, '%Y-%m') AS ym,
    a.agency_name,
    SUM(c.value_aud) AS total_spend
FROM contracts c
JOIN agency_dim a ON c.agency_id = a.agency_id
WHERE DATE_FORMAT(publish_date, '%Y-%m') IN ('2025-07','2025-09')
GROUP BY ym, a.agency_name
ORDER BY ym, total_spend DESC;


-- identify the actual mega contracts behind September.

SELECT 
    c.cn_id,
    a.agency_name,
    s.supplier_name,
    c.value_aud,
    c.contract_start_date,
    c.contract_end_date
FROM contracts c
JOIN agency_dim a ON c.agency_id = a.agency_id
JOIN supplier_dim s ON c.supplier_id = s.supplier_id
WHERE DATE_FORMAT(c.publish_date, '%Y-%m') = '2025-09'
ORDER BY c.value_aud DESC
LIMIT 10;


-- Are these mega contracts inflating average contract duration?

SELECT 
    value_band,
    ROUND(AVG(contract_duration_days),0) AS avg_duration_days
FROM contracts
GROUP BY value_band
ORDER BY avg_duration_days DESC;


-- We test concentration formally using cumulative distribution.

SELECT 
    supplier_name,
    SUM(value_aud) AS total_spend,
    SUM(SUM(value_aud)) OVER (ORDER BY SUM(value_aud) DESC) 
        / SUM(SUM(value_aud)) OVER () AS cumulative_share
FROM contracts c
JOIN supplier_dim s ON c.supplier_id = s.supplier_id
GROUP BY supplier_name
ORDER BY total_spend DESC
LIMIT 20;

