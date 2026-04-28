-- NPS plummeted in the first quarter of 2024
CREATE OR REPLACE TABLE contact_center.fct_quarterly_customer_feedback AS
SELECT
  EXTRACT(YEAR FROM CAST(Creation_Date AS DATE)) AS year,
  EXTRACT(QUARTER FROM CAST(Creation_Date AS DATE)) AS Quarter_number,
  COUNT(Likelihood_To_Recommend) AS Likelihood_To_Recommend_Responses,
  SAFE_DIVIDE(COUNTIF(Likelihood_To_Recommend >= 9), COUNT(Likelihood_To_Recommend))*100
    - SAFE_DIVIDE(COUNTIF(Likelihood_To_Recommend <= 6), COUNT(Likelihood_To_Recommend))*100 AS NPS,
  COUNT(Overall_Satisfaction) AS Overall_Satisfaction_Responses,
  ROUND(AVG(Overall_Satisfaction),2) AS CSAT,
  COUNT(OSAT_with_Operator) AS CSAT_with_Operator_Responses,
  ROUND(AVG(OSAT_with_Operator),2) AS CSAT_with_Operator,
  COUNT(Overall_Effort) AS CES_Responses,
  ROUND(AVG(Overall_Effort),2) AS CES,
  COUNT(CC_Problem_Resolved) AS FCR_Responses,
  ROUND(COUNTIF(CC_Problem_Resolved = 'YES')/ COUNT(*) * 100, 2) AS FCR,
  COUNT(Call_Center_wait_time) AS Call_Center_wait_time_Response,
  ROUND(AVG(Call_Center_wait_time),2) AS Call_Center_wait_time,
  COUNT(Call_Center_duration_of_the_call) AS Call_Center_duration_of_the_call_Response,
  ROUND(AVG(Call_Center_duration_of_the_call),2) AS Call_Center_duration_of_the_call,
  COUNT(Call_Center_OSat_with_operator) AS Call_Center_OSat_with_operator_Response,
  ROUND(AVG(Call_Center_OSat_with_operator),2) AS Call_Center_OSat_with_operator,
  COUNT(Call_Center_operator_knowledge) AS Call_Center_operator_knowledge_Response,
  ROUND(AVG(Call_Center_operator_knowledge),2) AS Call_Center_operator_knowledge,
  COUNT(Call_Center_clarity_of_the_information) AS Call_Center_clarity_of_the_information_Response,
  ROUND(AVG(Call_Center_clarity_of_the_information),2) AS Call_Center_clarity_of_the_information,
  COUNT(Call_Center_operator_empathy) AS Call_Center_operator_empathy_Response,
  ROUND(AVG(Call_Center_operator_empathy),2)AS Call_Center_operator_empathy
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Year, Quarter_number;


WITH quarterly_customer_responses AS(
  SELECT
    EXTRACT(YEAR FROM CAST(Creation_Date AS DATE)) AS year,
    EXTRACT(QUARTER FROM CAST(Creation_Date AS DATE)) AS Quarter_number,
    COUNT(Likelihood_To_Recommend) AS NPS,
    COUNT(Overall_Satisfaction) AS CSAT,
    COUNT(OSAT_with_Operator) AS CSAT_with_Operator,
    COUNT(Overall_Effort) AS CES,
    COUNT(CC_Problem_Resolved) AS FCR,
    COUNT(Call_Center_wait_time) AS Call_Center_wait_time,
    COUNT(Call_Center_duration_of_the_call) AS Call_Center_duration_of_the_call,
    COUNT(Call_Center_OSat_with_operator) AS Call_Center_OSat_with_operator,
    COUNT(Call_Center_operator_knowledge) AS Call_Center_operator_knowledge,
    COUNT(Call_Center_clarity_of_the_information) AS Call_Center_clarity_of_the_information,
    COUNT(Call_Center_operator_empathy) AS Call_Center_operator_empathy
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Year, Quarter_number
),
quarterly_customer_feedback AS(
  SELECT
  EXTRACT(YEAR FROM CAST(Creation_Date AS DATE)) AS year,
  EXTRACT(QUARTER FROM CAST(Creation_Date AS DATE)) AS Quarter_number,
  ROUND((
    COUNTIF(Likelihood_To_Recommend >= 9) 
    - COUNTIF(Likelihood_To_Recommend <= 6)
  ) / COUNT(*)*100) AS NPS,
  ROUND(AVG(Overall_Satisfaction),2) AS CSAT,
  ROUND(AVG(OSAT_with_Operator),2) AS CSAT_with_Operator,
  ROUND(AVG(Overall_Effort),2) AS CES,
  ROUND(COUNTIF(CC_Problem_Resolved = 'YES')/ COUNT(*) * 100, 2) AS FCR,
  ROUND(AVG(Call_Center_wait_time),2) AS Call_Center_wait_time,
  ROUND(AVG(Call_Center_duration_of_the_call),2) AS Call_Center_duration_of_the_call,
  ROUND(AVG(Call_Center_OSat_with_operator),2) AS Call_Center_OSat_with_operator,
  ROUND(AVG(Call_Center_operator_knowledge),2) AS Call_Center_operator_knowledge,
  ROUND(AVG(Call_Center_clarity_of_the_information),2) AS Call_Center_clarity_of_the_information,
  ROUND(AVG(Call_Center_operator_empathy),2)AS Call_Center_operator_empathy
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Year, Quarter_number
),
unpivoted_responses AS(
SELECT * 
FROM quarterly_customer_responses
UNPIVOT(count for metric in(NPS, CSAT, CSAT_with_Operator, CES, FCR, Call_Center_wait_time, Call_Center_duration_of_the_call, Call_Center_OSat_with_operator, Call_Center_operator_knowledge, Call_Center_clarity_of_the_information, Call_Center_operator_empathy))
),
unpivoted_feedback AS(
  SELECT * 
FROM quarterly_customer_feedback
UNPIVOT(value for metric in(NPS, CSAT, CSAT_with_Operator, CES, FCR, Call_Center_wait_time, Call_Center_duration_of_the_call, Call_Center_OSat_with_operator, Call_Center_operator_knowledge, Call_Center_clarity_of_the_information, Call_Center_operator_empathy))
)
SELECT 
r.year,
r.Quarter_number,
r.metric,
count,
value 
FROM unpivoted_responses r
JOIN unpivoted_feedback f
ON r.YEAR = f.YEAR AND r.YEAR = f.YEAR AND r.Quarter_number = f.Quarter_number AND r.metric = f.metric;



SELECT
  DATE_TRUNC(EXTRACT(DATE FROM Creation_Date), QUARTER) AS Quarter,
  COUNT(Likelihood_To_Recommend) AS Likelihood_To_Recommend_Responses,
  COUNTIF(Likelihood_To_Recommend >= 9) AS promoters,
  COUNTIF(Likelihood_To_Recommend <= 6) AS detractors,
  CAST(SAFE_DIVIDE(COUNTIF(Likelihood_To_Recommend >= 9), COUNT(Likelihood_To_Recommend))*100
    - SAFE_DIVIDE(COUNTIF(Likelihood_To_Recommend <= 6), COUNT(Likelihood_To_Recommend))*100 AS INT64) AS NPS,
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY quarter;


SELECT
  EXTRACT(YEAR FROM CAST(Creation_Date AS DATE)) AS year,
  EXTRACT(QUARTER FROM CAST(Creation_Date AS DATE)) AS Quarter_number,
  COUNT(Likelihood_To_Recommend) AS Likelihood_To_Recommend_Responses,
  COUNTIF(Likelihood_To_Recommend >= 9) AS promoters,
  COUNTIF(Likelihood_To_Recommend <= 6) AS detractors,
  CAST(SAFE_DIVIDE(COUNTIF(Likelihood_To_Recommend >= 9), COUNT(Likelihood_To_Recommend))*100
    - SAFE_DIVIDE(COUNTIF(Likelihood_To_Recommend <= 6), COUNT(Likelihood_To_Recommend))*100 AS INT64) AS NPS,
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY year, quarter_number;


SELECT
  COUNT(Likelihood_To_Recommend) AS Likelihood_To_Recommend_Responses,
  COUNTIF(Likelihood_To_Recommend >= 9) AS promoters,
  COUNTIF(Likelihood_To_Recommend <= 6) AS detractors,
  SAFE_DIVIDE(COUNTIF(Likelihood_To_Recommend >= 9), COUNT(Likelihood_To_Recommend))*100
    - SAFE_DIVIDE(COUNTIF(Likelihood_To_Recommend <= 6), COUNT(Likelihood_To_Recommend))*100 AS NPS,
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;

--Breaking down by month, it reached its lowest level in 02/2024
CREATE OR REPLACE TABLE contact_center.fct_monthly_customer_feedback AS
SELECT
  DATE_TRUNC(CAST(Creation_Date AS DATE), MONTH) AS Month,
  COUNT(*) AS total_tickets,
  CAST((
    COUNTIF(Likelihood_To_Recommend >= 9) 
    - COUNTIF(Likelihood_To_Recommend <= 6)
  ) / COUNT(*)*100 AS INT) AS NPS,
  ROUND(AVG(Overall_Satisfaction),2) AS CSAT,
  ROUND(AVG(OSAT_with_Operator),2) AS CSAT_with_Operator,
  ROUND(AVG(Overall_Effort),2) AS CES,
  ROUND(COUNTIF(CC_Problem_Resolved = "YES")/ COUNT(*) * 100, 2) AS FCR,
  ROUND(AVG(Call_Center_wait_time),2) AS avg_Call_Center_wait_time,
  ROUND(AVG(Call_Center_duration_of_the_call),2) AS avg_Call_Center_duration_of_the_call,
  ROUND(AVG(Call_Center_OSat_with_operator),2) AS avg_Call_Center_OSat_with_operator,
  ROUND(AVG(Call_Center_operator_knowledge),2) AS avg_Call_Center_operator_knowledge,
  ROUND(AVG(Call_Center_clarity_of_the_information),2) AS avg_Call_Center_clarity_of_the_information,
  ROUND(AVG(Call_Center_operator_empathy),2)AS avg_Call_Center_operator_empathy
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Month
ORDER BY Month;

WITH detractor_promoter AS (
  SELECT 
    EXTRACT(YEAR FROM CAST(Creation_Date AS DATE)) AS year,
    EXTRACT(QUARTER FROM CAST(Creation_Date AS DATE)) AS Quarter_number,
    CASE 
      WHEN likelihood_to_recommend <= 6 THEN 'DETRACTORS'
      ELSE 'PROMOTERS' END AS detractor_promoter,
    ROUND(AVG(Overall_Satisfaction),2) AS CSAT,
    ROUND(AVG(OSAT_with_Operator),2) AS CSAT_with_Operator,
    ROUND(AVG(Overall_Effort),2) AS CES,
    ROUND(COUNTIF(CC_Problem_Resolved = 'YES')/ COUNT(*) * 100, 2) AS FCR,
    ROUND(AVG(Call_Center_wait_time),2) AS Call_Center_wait_time,
    ROUND(AVG(Call_Center_duration_of_the_call),2) AS Call_Center_duration_of_the_call,
    ROUND(AVG(Call_Center_OSat_with_operator),2) AS Call_Center_OSat_with_operator,
    ROUND(AVG(Call_Center_operator_knowledge),2) AS Call_Center_operator_knowledge,
    ROUND(AVG(Call_Center_clarity_of_the_information),2) AS Call_Center_clarity_of_the_information,
    ROUND(AVG(Call_Center_operator_empathy),2)AS Call_Center_operator_empathy
  FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
  GROUP BY year, quarter_number, detractor_promoter
) SELECT * FROM detractor_promoter
ORDER BY Quarter_number;

--Almost 70% of requests are from non costumers
SELECT 
  Is_client,
  COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`) AS n
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Is_client;

-- averages are similar
SELECT 
  EXTRACT(YEAR FROM Creation_Date) as year,
  EXTRACT(MONTH FROM Creation_Date) as month,
  Is_client,
  AVG(Likelihood_To_Recommend) AS avg_Likelihood_To_Recommend
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY EXTRACT(MONTH FROM Creation_Date), EXTRACT(YEAR FROM Creation_Date),Is_client
ORDER BY AVG(Likelihood_To_Recommend);

WITH client_no_client AS(
SELECT 
  Is_Client,
  Likelihood_To_Recommend,
  COUNT(*) AS n
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Is_Client, Likelihood_To_Recommend
)
SELECT *
FROM client_no_client
PIVOT(SUM(n) FOR Is_Client IN ('UNKNOWN', 'CLIENT', 'NO CLIENT'))
ORDER BY Likelihood_To_Recommend;


-- Complaint has the worst average in all groups, but it also has the lowest volume. There were just 3 complaints in the last quarter of 2023 and the volume of complaints increased in 2024.
WITH base AS (
  SELECT 
    EXTRACT(QUARTER FROM creation_date) AS quarter,
    EXTRACT(YEAR FROM creation_date) AS year,
    Operation_Level_1,
    Is_Client,
    Likelihood_To_Recommend
  FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
),
pivoted_table AS(
SELECT *
FROM base
PIVOT (
  COUNT(Likelihood_To_Recommend) AS volume,
  AVG(Likelihood_To_Recommend) AS avg_score
  FOR Is_Client IN ('UNKNOWN', 'CLIENT', 'NO CLIENT')
  )
)
SELECT * 
FROM pivoted_table
ORDER BY year, quarter;


-- Filtering level2 for complaints - the highest volumes are for FATURAS E CONSUMOS and GESTAO DO(S) CONTRATO(S) EDP C
WITH base AS(
  SELECT 
    EXTRACT(QUARTER FROM creation_date) AS quarter,
    EXTRACT(YEAR FROM creation_date) AS year,
    Operation_Level_2,
    Is_Client,
    Likelihood_To_Recommend
  FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
  WHERE Operation_Level_1 = 'RECLAMACAO'
),
pivoted_table AS(
SELECT * 
FROM base
PIVOT(
  COUNT(Likelihood_To_Recommend) AS volume,
  AVG(Likelihood_To_Recommend) AS avg_score
  FOR Is_Client IN ('UNKNOWN', 'CLIENT', 'NO CLIENT'))
)
SELECT *
FROM pivoted_table
ORDER BY year, quarter;

WITH base AS(
  SELECT
    EXTRACT(QUARTER FROM creation_date) AS quarter,
    EXTRACT(YEAR FROM creation_date) AS year, 
    Operation_Level_3,
    Is_Client,
    Likelihood_To_Recommend
  FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
  WHERE Operation_Level_1 = 'RECLAMACAO'
),
pivoted_table AS(
SELECT * 
FROM base
PIVOT(
  COUNT(Likelihood_To_Recommend) AS VOLUME,
  AVG(Likelihood_To_Recommend) AS avg_Likelihood_To_Recommend
  FOR Is_Client IN ('UNKNOWN', 'CLIENT', 'NO CLIENT'))
)
SELECT *
FROM pivoted_table
ORDER BY year, quarter;


WITH AHT_calc AS(
    SELECT 
      CONCAT('Q',EXTRACT(QUARTER FROM CAST(Creation_Date AS DATE)),'-', EXTRACT(YEAR FROM CAST(Creation_Date AS DATE))) AS Quarter,
      Likelihood_To_Recommend,
      HT
    FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
  ) SELECT * FROM AHT_calc
 PIVOT (AVG(HT) FOR Quarter in ("Q4-2023","Q1-2024"));


 WITH AHT_response_calc AS(
    SELECT 
      CONCAT('Q',EXTRACT(QUARTER FROM CAST(Creation_Date AS DATE)),'-', EXTRACT(YEAR FROM CAST(Creation_Date AS DATE))) AS Quarter,
      Likelihood_To_Recommend,
      HT_response
    FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
  ) SELECT * FROM AHT_response_calc
 PIVOT (AVG(HT_response) FOR Quarter in ("Q4-2023","Q1-2024"));



-- There are 657 entries evaluated with 0 in Likelihood to recommend. Even though the scale for NPS is from 0 - 10, the survey description mentions it is from 1-10
SELECT 
Likelihood_To_Recommend,
COUNT(*) AS n
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Likelihood_To_Recommend;

-- check if problem resolved gives a clue whether or not the 0 values are valid responses
SELECT CC_Problem_Resolved, COUNT(*)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
WHERE Likelihood_To_Recommend = 0
GROUP BY CC_Problem_Resolved;

-- There are 27 entries cosidering likelihood to recommend = 0 and CC_Problem_Resolved is null. They all come from IVR. The avg and NPS are higher for IVR
SELECT 
  Contact_Method,
  COUNT(*) AS n,
  AVG(Likelihood_To_Recommend) AS avg_Likelihood_To_Recommend,
  CAST((
    COUNTIF(Likelihood_To_Recommend >= 9) 
    - COUNTIF(Likelihood_To_Recommend > 0 AND Likelihood_To_Recommend <= 6)
  ) / COUNT(*)*100 AS INT) AS NPS
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Contact_Method;


-- in total there are 294 entries for CC_Problem_Resolved as null. They all come from IVR
SELECT 
  CC_Problem_Resolved,
  COUNT(*) AS n
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY CC_Problem_Resolved;

-- all CC_Problem_Resolved is null are from IVR
SELECT 
  Contact_Method,
  COUNT(*) AS n
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
WHERE CC_Problem_Resolved IS NULL
GROUP BY Contact_Method;

SELECT *
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
WHERE Contact_Method = 'IVR' AND Likelihood_To_Recommend = 0;

-- all of the contacts made by email were considered either true or false when it came to evaluating if the problem was resolved
SELECT 
  CC_Problem_Resolved,
  COUNT(*) AS n
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
WHERE Contact_Method = 'EMAIL' AND Likelihood_To_Recommend = 0
GROUP BY CC_Problem_Resolved;


-- checking median and average
SELECT 
  DISTINCT Likelihood_To_Recommend,
  PERCENTILE_CONT(HT, 0.5) OVER(PARTITION BY Likelihood_To_Recommend) AS median_HT,
  CAST(AVG(HT) OVER(PARTITION BY Likelihood_To_Recommend)AS INT) AS avg_HT
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;

--- Type_of_Contract___Cat
SELECT 
  Type_of_Contract___Cat,
  COUNT(*)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
WHERE Likelihood_To_Recommend = 0
GROUP BY Type_of_Contract___Cat;

SELECT 
  Type_of_Contract___Cat,
  COUNT(*)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
WHERE Likelihood_To_Recommend <> 0
GROUP BY Type_of_Contract___Cat;

SELECT *
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
WHERE PRODUCT IS NULL;

SELECT 
Type_of_service,
COUNT(*)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
WHERE product IS NULL
GROUP BY Type_of_service;


SELECT
Product_Category,
COUNT(*)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
WHERE product IS NULL AND Product_Category = 'OTHER'
GROUP BY Product_Category;

SELECT 
  Product,
  COUNT(*)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
WHERE Likelihood_To_Recommend = 0
GROUP BY Product;

SELECT 
  Product,
  COUNT(*)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
WHERE Likelihood_To_Recommend <> 0
GROUP BY Product;

SELECT 
HT_response,
COUNT(*) AS n
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
WHERE contact_method = 'IVR'
GROUP BY HT_response
ORDER BY HT_response;
