-- Checking dataset

-- number of rows raw: 5420
SELECT COUNT(*) 
FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`;

-- number of rows stg: 5420
SELECT COUNT(*) 
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;


-- unique values: 5420
SELECT DISTINCT COUNT(*)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;

-- checking first rows
SELECT *
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
LIMIT 5;

-- columns City and Postal_Code were switched. This has been corrected

-- Unique ID
SELECT DISTINCT Touchpoint_ID
FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`;

--Check min and max : 2023-10-02, 2024-03-29
SELECT MIN(creation_date) as min_Date, MAX(creation_date) as max_Date
FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`;

--Cheking missing values for the whole dataset
SELECT col_name, ROUND(COUNT(1)/(SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`), 4) as missing
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data` t,
UNNEST(REGEXP_EXTRACT_ALL(TO_JSON_STRING(t), r'"(\w+)":null')) col_name
GROUP BY col_name
ORDER BY 2 DESC;

-- Even though there are only six rows missing for Zone and City, there are several NA. 1.69% of the dataset. Try to infer from postal_code
SELECT count(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`)
FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`
WHERE ZONE IS NULL OR postal_code = "NA";

SELECT count(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
WHERE ZONE IS NULL OR ZONE = "NA";

-- checking percentage of each postal_code
SELECT postal_code, count(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`) AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY postal_code
ORDER BY pct DESC;

-- checking percentage of each zone 
-- Almost 26% of the customers are in Lisbon and 17% in Porto
SELECT zone, (count(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY zone
ORDER BY pct DESC;

-- postal code/city count

SELECT Postal_Code, Zone, COUNT(*) AS occurrences
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
WHERE Zone IS NOT NULL
GROUP BY Postal_Code, Zone
ORDER BY 3 DESC;

SELECT zone, COUNT(DISTINCT postal_code) AS qty
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
WHERE zone IS NOT NULL AND zone <> "NA"
GROUP BY zone
HAVING COUNT(postal_code) > 1
ORDER BY qty DESC;

-- 84 different postal codes with null zones or NA - raw dataset
SELECT DISTINCT zone, COUNT(DISTINCT city)
    FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`
    WHERE city IS NOT NULL
    GROUP BY zone
    HAVING COUNT(city) > 1;

-- 30 different postal codes with null zones
SELECT DISTINCT zone, COUNT(DISTINCT postal_code)
    FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
    WHERE postal_code IS NOT NULL
    GROUP BY zone
    HAVING COUNT(postal_code) > 1;

-- Tenure of clients: 6% is null and 77% is either null or 0. Don't change anything for now.
SELECT DISTINCT Tenure_of_client
FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`
ORDER BY Tenure_of_client;

-- ~6% is null
SELECT count(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`)
FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`
WHERE Tenure_of_client IS NULL;

--77% is null or 0
SELECT count(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`)
FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`
WHERE Tenure_of_client IS NULL OR Tenure_of_client = 0;

-- checking percentage of each Tenure_of_client 
-- Almost 26% of the customers are in Lisbon and 17% in Porto
SELECT Tenure_of_client, (count(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Tenure_of_client
ORDER BY pct DESC;

--Type_of_Contract___Cat - 71% are ELEC
SELECT DISTINCT Type_of_Contract___Cat
FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`
ORDER BY Type_of_Contract___Cat;

SELECT DISTINCT Type_of_Contract___Cat
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
ORDER BY Type_of_Contract___Cat;

SELECT Type_of_Contract___Cat, (count(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Type_of_Contract___Cat
ORDER BY pct DESC;

--Type_of_Service --116 unique values due to diacritics and categories that were no longer used/final 70
SELECT DISTINCT Type_of_Service
FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`
ORDER BY Type_of_Service;

--71% are Energia BZ
SELECT Type_of_Service, (count(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Type_of_Service
ORDER BY pct DESC;

--Type_of_Service___Cat --6 unique values
SELECT DISTINCT Type_of_Service___Cat
FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`
ORDER BY Type_of_Service___Cat;


--71% are Energia BZ
SELECT Type_of_Service___Cat, (count(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Type_of_Service___Cat
ORDER BY pct DESC;

SELECT DISTINCT Type_of_Service 
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
WHERE Type_of_Service___Cat IS NULL;

--Product --6 unique values
SELECT DISTINCT Product
FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`
ORDER BY Product;

-- 71% BZ energia
SELECT Product, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`
GROUP BY Product
ORDER BY pct DESC;

-- Type_of_Tariff
--54% simple type of tariff
SELECT Type_of_Tariff, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`
GROUP BY Type_of_Tariff
ORDER BY pct DESC;


--32% are null
SELECT Electric_power, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Electric_power
ORDER BY pct DESC;

--61% are pedido de operacao and 36% pedido de informacao. Only 1.51% are reclamação
SELECT Operation_Level_1, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Operation_Level_1
ORDER BY pct DESC;

--28% are GESTAO DO(S) CONTRATO(S) EDP C, 24% are FATURAS E CONSUMOS, 14% ADESAO A EDP C, 13% PAGAMENTOS
SELECT Operation_Level_2, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Operation_Level_2
ORDER BY pct DESC;

--Top 5: FATURACAO - GERAL, CONTRATO - ADESAO - NOVO, RESCISAO, FATURACAO - 2ª VIA - FATURA, CONTRATO - ALTERACAO
SELECT Operation_Level_3, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Operation_Level_3
ORDER BY pct DESC;

-- 23% are related to billing and 16% to contract
SELECT SPLIT(Operation_Level_3, "-")[0] AS Operation_Level_3, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Operation_Level_3
ORDER BY pct DESC;

-- Contact_Method: 94% email
SELECT Contact_Method, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Contact_Method
ORDER BY pct DESC;

--81% inmediate
SELECT Contact_escalated, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Contact_escalated
ORDER BY pct DESC;

-- alert type generated
SELECT DISTINCT alert_type_generated
FROM `cursoanalytics-479714.contact_center.raw_contact_center_data`
ORDER BY alert_type_generated;


-- 1	Problem Not Solved EDPC - Bronze
-- 2	null
-- 3	Detractors with Problem Not Resolved EDPC - Bronze
-- 4	Hard Detractors with Problem Not Solved EDPC - Bronze
--	All Detractors EDPC - Bronze

--63% are null
SELECT Alert_Type_Generated, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Alert_Type_Generated
ORDER BY pct DESC;

--Likelihood_To_Recommend - 12% are 0
SELECT Likelihood_To_Recommend, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Likelihood_To_Recommend
ORDER BY pct DESC;

SELECT *
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
WHERE Likelihood_To_Recommend = 0 AND contact_method = 'IVR';

-- AVG is 6.87%
SELECT AVG(Likelihood_To_Recommend)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;


--NPS 63%
SELECT (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data` WHERE Likelihood_To_Recommend >= 8) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)*100 - (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data` WHERE Likelihood_To_Recommend <= 6) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`);

--Overall_Satisfaction
SELECT Overall_Satisfaction, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Overall_Satisfaction
ORDER BY pct DESC;

-- AVG is 7.19% -- a little higher than NPS average
SELECT AVG(Overall_Satisfaction)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;

--OSAT_with_Operator
SELECT OSAT_with_Operator, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY OSAT_with_Operator
ORDER BY pct DESC;

-- AVG is 7.66% -- a little higher than NPS average
SELECT AVG(OSAT_with_Operator)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;

--OSAT_with_Operator
SELECT OSAT_with_Operator, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY OSAT_with_Operator
ORDER BY pct DESC;

-- AVG is 7.66% -- a little higher than NPS average
SELECT AVG(OSAT_with_Operator)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;

--OSAT_with_Operator
SELECT Overall_Effort, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Overall_Effort
ORDER BY pct DESC;

-- AVG is 6.97% 
SELECT AVG(Overall_Effort)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;

--CC_Problem_Resolved - 65% considered as resolved
SELECT CC_Problem_Resolved, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY CC_Problem_Resolved
ORDER BY pct DESC;

--Call_Center_wait_time - 
-- AVG is 6.66
SELECT AVG(Call_Center_wait_time)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;


SELECT Call_Center_wait_time, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Call_Center_wait_time
ORDER BY pct DESC;

--Call_Center_duration_of_the_call 
-- AVG is 7.16 
SELECT AVG(Call_Center_duration_of_the_call)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;

SELECT Call_Center_duration_of_the_call, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Call_Center_duration_of_the_call
ORDER BY pct DESC;

--Call_Center_OSat_with_operator - 7.66
SELECT AVG(Call_Center_OSat_with_operator)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;


SELECT Call_Center_OSat_with_operator, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Call_Center_OSat_with_operator
ORDER BY pct DESC;

--Call_Center_operator_knowledge - 7.56
SELECT AVG(Call_Center_operator_knowledge)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;



SELECT Call_Center_operator_knowledge, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Call_Center_operator_knowledge
ORDER BY pct DESC;

--Call_Center_clarity_of_the_information - 7.64
SELECT AVG(Call_Center_clarity_of_the_information)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;


SELECT Call_Center_clarity_of_the_information, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Call_Center_clarity_of_the_information
ORDER BY pct DESC;

--Call_Center_operator_empathy - 7.99
SELECT AVG(Call_Center_operator_empathy)
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;


SELECT Call_Center_operator_empathy, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Call_Center_operator_empathy
ORDER BY pct DESC;

--Call_Center_not_resolved_reason__required_information -- 70% null
SELECT Call_Center_not_resolved_reason__required_information, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Call_Center_not_resolved_reason__required_information
ORDER BY pct DESC;

--Call_Center_not_resolved_reason__security_protocol -- 70% null
SELECT Call_Center_not_resolved_reason__security_protocol, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Call_Center_not_resolved_reason__security_protocol
ORDER BY pct DESC;

--Call_Center_not_resolved_reason__security_protocol -- 70% null
SELECT Call_Center_not_resolved_reason__security_protocol, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Call_Center_not_resolved_reason__security_protocol
ORDER BY pct DESC;

--Call_Center_not_resolved_reason__line_cut -- 70% null
SELECT Call_Center_not_resolved_reason__line_cut, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Call_Center_not_resolved_reason__line_cut
ORDER BY pct DESC;

--Call_Center_not_resolved_reason__other -- 70% null
SELECT Call_Center_not_resolved_reason__other, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Call_Center_not_resolved_reason__other
ORDER BY pct DESC;

-- Customer_Next_Steps - 79% null and 18.67% CLOSE ALERT WITH RESOLUTION
SELECT DISTINCT Customer_Next_Steps
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;

-- 2	Close alert with resolution
-- 3	Contact the client with updated information
-- 4	Close alert without resolution

SELECT Customer_Next_Steps, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Customer_Next_Steps
ORDER BY pct DESC;

-- Support_Required_From 99% null 
SELECT DISTINCT Support_Required_From
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;

SELECT Support_Required_From, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Support_Required_From
ORDER BY pct DESC;

-- Contact_Resolution 
SELECT DISTINCT Contact_Resolution
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;

SELECT Contact_Resolution, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Contact_Resolution
ORDER BY pct DESC;

-- Closing_The_Loop_Procedure 79% null
SELECT DISTINCT Closing_The_Loop_Procedure
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;

SELECT Closing_The_Loop_Procedure, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Closing_The_Loop_Procedure
ORDER BY pct DESC;

-- Current_status_of_alert 63% null
SELECT DISTINCT Current_status_of_alert
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;

SELECT Current_status_of_alert, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Current_status_of_alert
ORDER BY pct DESC;

-- Contact_Closing_Area 63% null
SELECT DISTINCT Contact_Closing_Area
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;

SELECT Contact_Closing_Area, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Contact_Closing_Area
ORDER BY pct DESC;

-- Client_No_Client___Cat 69% no client
SELECT DISTINCT Client_No_Client___Cat
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;

SELECT Client_No_Client___Cat, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Client_No_Client___Cat
ORDER BY pct DESC;

-- Client_No_Client___Cat 69% no client
SELECT DISTINCT Client_No_Client___Cat
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;

SELECT Client_No_Client___Cat, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Client_No_Client___Cat
ORDER BY pct DESC;

-- Mean_of_answer 18% telephone
SELECT DISTINCT Mean_of_answer
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`;

SELECT Mean_of_answer, (COUNT(*) / (SELECT COUNT(*) FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`)) * 100 AS pct
FROM `cursoanalytics-479714.contact_center.stg_contact_center_data`
GROUP BY Mean_of_answer
ORDER BY pct DESC;
