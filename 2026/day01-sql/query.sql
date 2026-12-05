CREATE OR REPLACE AGGREGATE product(bigint) (
    STYPE = bigint,  -- type of the running total
    SFUNC = int8mul  -- multiply the running total by each row's value
);

WITH id_counts AS (
    SELECT
        id,
        count(*) AS count
    FROM input
    GROUP BY id
),

top_counts AS (
    SELECT * FROM id_counts
    ORDER BY count DESC
    LIMIT 3
),

bottom_counts AS (
    SELECT * FROM id_counts
    ORDER BY count ASC
    LIMIT 3
)

SELECT
    '1' AS part,
    product(id) AS solution
FROM top_counts

UNION ALL

SELECT
    '2' AS part,
    product(id) AS solution
FROM bottom_counts;
