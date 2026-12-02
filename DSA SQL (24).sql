WITH tax_year_record AS (SELECT 
user_id,
EXTRACT( YEAR FROM filing_date) as files_year
FROM filed_taxes WHERE product LIKE '%TurboTax%'
ORDER BY EXTRACT( YEAR FROM filing_date) ASC
 ),

rnk_diff_record AS (SELECT
*,
row_number() OVER(PARTITION BY user_id ORDER BY files_year) as year_rank,
files_year - row_number() OVER(PARTITION BY user_id ORDER BY files_year) as diff_year
FROM tax_year_record)

SELECT user_id
FROM rnk_diff_record
GROUP BY user_id HAVING count(diff_year)>=3;

#OR

WITH turbotax_filings_cte AS (
  SELECT
    user_id,
      DATE_TRUNC('year', filing_date) AS filing_year,
      LAG(DATE_TRUNC('year', filing_date)) OVER (
        PARTITION BY user_id 
        ORDER BY filing_date) AS previous_year,
      LEAD(DATE_TRUNC('year', filing_date)) OVER (
        PARTITION BY user_id 
        ORDER BY filing_date) AS following_year
  FROM filed_taxes
  WHERE LOWER(product) LIKE 'turbotax%'
)

SELECT user_id
FROM turbotax_filings_cte
WHERE previous_year = filing_year - interval '1 year'
  OR following_year = filing_year + interval '1 year'
GROUP BY user_id
HAVING COUNT(filing_year) >= 3;