use  pharma_pricing_strategy_project;
show tables;
select * from pricing_strategy;
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT id) AS unique_ids
FROM pricing_strategy;
SELECT
    therapeutic_class,
    COUNT(*) AS total_products,
    ROUND(AVG(price_per_unit_inr), 2) AS avg_price_per_unit,
    ROUND(AVG(price_inr), 2) AS avg_sticker_price
FROM pricing_strategy
GROUP BY therapeutic_class
ORDER BY avg_price_per_unit DESC;
SELECT
    brand_name,
    therapeutic_class,
    pack_size,
    price_inr,
    price_per_unit_inr
FROM pricing_strategy p1
WHERE price_per_unit_inr > (
    SELECT AVG(price_per_unit_inr)
    FROM pricing_strategy p2
    WHERE p2.therapeutic_class = p1.therapeutic_class
)
ORDER BY price_per_unit_inr DESC
LIMIT 20;
SELECT
    manufacturer,
    COUNT(*) AS total_products,
    ROUND(AVG(price_per_unit_inr), 2) AS avg_price_per_unit,
    pricing_position
FROM pricing_strategy
GROUP BY manufacturer, pricing_position
ORDER BY total_products DESC
LIMIT 15;
SELECT
    brand_name,
    therapeutic_class,
    price_per_unit_inr,
    CASE
        WHEN pricing_position = 'Premium Priced' THEN 'Review for price justification'
        WHEN pricing_position = 'Value Priced' THEN 'Good value, promote to price-sensitive customers'
        ELSE 'Standard - no action needed'
    END AS recommended_action
FROM pricing_strategy;
CREATE TABLE dosage_form_category (
    dosage_form VARCHAR(30),
    form_category VARCHAR(20)
);

INSERT INTO dosage_form_category (dosage_form, form_category) VALUES
('TABLET', 'Oral Solid'),
('CAPSULE', 'Oral Solid'),
('SYRUP', 'Liquid'),
('SUSPENSION', 'Liquid'),
('INJECTION', 'Injectable'),
('CREAM', 'Topical'),
('OINTMENT', 'Topical');
SELECT
    p.brand_name,
    p.dosage_form,
    d.form_category,
    p.price_per_unit_inr
FROM pricing_strategy p
JOIN dosage_form_category d
    ON p.dosage_form = d.dosage_form;
    WITH pack_size_summary AS (
    SELECT
        CASE
            WHEN pack_size <= 10 THEN '1. Small pack (up to 10)'
            WHEN pack_size <= 30 THEN '2. Medium pack (11-30)'
            WHEN pack_size <= 60 THEN '3. Large pack (31-60)'
            ELSE '4. Extra large pack (60+)'
        END AS pack_size_group,
        ROUND(AVG(price_per_unit_inr), 2) AS avg_price_per_unit
    FROM pricing_strategy
    GROUP BY pack_size_group
)
SELECT pack_size_group, avg_price_per_unit,
       LAG(avg_price_per_unit) OVER (ORDER BY pack_size_group) AS previous_group_price
FROM pack_size_summary
ORDER BY pack_size_group;
CREATE VIEW price_per_unit_by_category AS
SELECT therapeutic_class, COUNT(*) AS total_products,
       ROUND(AVG(price_per_unit_inr), 2) AS avg_price_per_unit,
       ROUND(AVG(price_inr), 2) AS avg_sticker_price
FROM pricing_strategy GROUP BY therapeutic_class;

CREATE VIEW pricing_position_summary AS
SELECT pricing_position, COUNT(*) AS total_products,
       ROUND(AVG(price_per_unit_inr), 2) AS avg_price_per_unit
FROM pricing_strategy GROUP BY pricing_position;

CREATE VIEW price_by_pack_size AS
SELECT
    CASE
        WHEN pack_size <= 10 THEN '1. Small pack (up to 10)'
        WHEN pack_size <= 30 THEN '2. Medium pack (11-30)'
        WHEN pack_size <= 60 THEN '3. Large pack (31-60)'
        ELSE '4. Extra large pack (60+)'
    END AS pack_size_group,
    ROUND(AVG(price_per_unit_inr), 2) AS avg_price_per_unit
FROM pricing_strategy GROUP BY pack_size_group;
WITH pack_size_summary AS (
    SELECT
        CASE
            WHEN pack_size <= 10 THEN '1. Small pack (up to 10)'
            WHEN pack_size <= 30 THEN '2. Medium pack (11-30)'
            WHEN pack_size <= 60 THEN '3. Large pack (31-60)'
            ELSE '4. Extra large pack (60+)'
        END AS pack_size_group,
        ROUND(AVG(price_per_unit_inr), 2) AS avg_price_per_unit
    FROM pricing_strategy
    GROUP BY pack_size_group
)
SELECT pack_size_group, avg_price_per_unit,
       LAG(avg_price_per_unit) OVER (ORDER BY pack_size_group) AS previous_group_price
FROM pack_size_summary
ORDER BY pack_size_group;
SELECT * FROM pricing_strategy;
SELECT * FROM price_per_unit_by_category;
SELECT * FROM pricing_position_summary;
SELECT * FROM price_by_pack_size;