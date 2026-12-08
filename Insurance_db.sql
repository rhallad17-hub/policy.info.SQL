select * from customer_information;
select * from policy_details;
select * from claims;
select * from payment_history;
select * from additional_details;

Alter table claims
rename column `ï»¿Claim ID` to `Claim ID`;

Alter table payment_history
rename column `ï»¿Payment ID` to `Payment ID`;

Alter table additional_details
rename column `ï»¿Agent ID` to `Aget ID`;

-- What is the total number of customers available in the policy database?

select count(*) As total_customers From customer_information;

-- What is the total number of policies issued?

Select count(*) As total_Policies From policy_details;

-- What is the total claim amount generated from all policies?

Select concat(round(sum(`Claim Amount`) / 1000000, 2), " M")  as total_claim_amount From claims;

-- What is the average coverage amount per policy?

Select concat(round(avg(`Coverage Amount`)/ 1000000, 2), " M") as avg_cov_amt from policy_details;

-- What is the average premium amount collected per policy?

select round(avg(`Premium Amount`), 2) as avg_premium_per_policy from policy_details;

-- What percentage of policies are currently active?
Select round(
(sum(case when `Status` = "Active" then 1 else 0 end) * 100.0 ) / count(*),2)
as active_policy_percentage from policy_details;

-- How many policies are in active, lapsed, and terminated status?
select `Status`, count(*) as total_policies
from policy_details
where `Status` in ("Active", "Lapsed", "Terminated")
group by `Status`
order by total_policies desc;

-- Which policy status has the highest number of policies?
Select `policy Type` , count(*) as total_policis
from policy_details
group by 1
order by 2 desc
limit 1;

-- What is the ratio between active policies and inactive policies?

select 
sum(case when `Status` = "Active" then 1 else 0 end) as active_policies,
sum(case when `Status` <> "Active" then 1 else 0 end ) as inactive_policies,
concat(round(
sum(case when `Status` = "Active" then 1 else 0 end) /
sum(case when `Status` <> "Active" then 1 else 0 end ) , 2), " : 1") As active_inactive_ratio
from policy_details;

-- Which age group has the highest number of policies?

SELECT
    CASE
        WHEN c.Age BETWEEN 18 AND 30 THEN '18-30'
        WHEN c.Age BETWEEN 31 AND 45 THEN '31-45'
        WHEN c.Age BETWEEN 46 AND 60 THEN '46-60'
        WHEN c.Age > 60 THEN '60+'
    END AS Age_Group,
    COUNT(p.`Policy ID`) AS Policy_Count
FROM policy_details p
JOIN customer_information c
ON p.`Customer ID` = c.`Customer ID`
WHERE c.Age >= 18
GROUP BY Age_Group
ORDER BY Policy_Count DESC
LIMIT 1;

-- Identify the top three age groups by policy count.

SELECT
    CASE
        WHEN c.Age BETWEEN 18 AND 30 THEN '18-30'
        WHEN c.Age BETWEEN 31 AND 45 THEN '31-45'
        WHEN c.Age BETWEEN 46 AND 60 THEN '46-60'
        WHEN c.Age > 60 THEN '60+'
    END AS Age_Group,
    COUNT(p.`Policy ID`) AS Policy_Count
FROM policy_details p
JOIN customer_information c
ON p.`Customer ID` = c.`Customer ID`
WHERE c.Age >= 18
GROUP BY Age_Group
ORDER BY Policy_Count DESC
LIMIT 3;

-- Which gender has the highest policy participation?

SELECT
    c.Gender,
    COUNT(*) AS Total_Policies
FROM policy_details p
JOIN customer_information c
ON p.`Customer ID` = c.`Customer ID`
GROUP BY c.Gender
ORDER BY Total_Policies DESC
LIMIT 1;

-- What is the difference between male and female policy counts?
DESCRIBE customer_information;
SELECT
    ABS(
        SUM(CASE WHEN c.Gender = 'Male' THEN 1 ELSE 0 END)
        -
        SUM(CASE WHEN c.Gender = 'Female' THEN 1 ELSE 0 END)
    ) AS Difference_In_Policy_Counts
FROM policy_details p
JOIN customer_information c
ON p.`Customer ID` = c.`Customer ID`;

-- Which policy type has the maximum number of policies?

SELECT
    `Policy Type`,
    COUNT(*) AS Total_Policies
FROM policy_details
GROUP BY `Policy Type`
ORDER BY Total_Policies DESC
LIMIT 1;

-- Which policy type has the minimum number of policies?

SELECT
    `Policy Type`,
    COUNT(*) AS Total_Policies
FROM policy_details
GROUP BY `Policy Type`
ORDER BY Total_Policies ASC
LIMIT 1;

-- Compare Auto and Health policy counts?

DESCRIBE policy_details;
SELECT
    `Policy Type`,
    COUNT(*) AS Policy_Count
FROM policy_details
WHERE `Policy Type` IN ('Auto', 'Health')
GROUP BY `Policy Type`;

-- What is the total number of policies across all policy types?

select
count(*) AS Total_Policies
from Policy_details;

-- What is the average premium growth rate over all years?

WITH yearly_premium AS (
    SELECT
        YEAR(STR_TO_DATE(`Policy Start Date`, '%Y-%m-%d')) AS Year,
        SUM(`Premium Amount`) AS Total_Premium
    FROM policy_details
    GROUP BY YEAR(STR_TO_DATE(`Policy Start Date`, '%Y-%m-%d'))
),
growth AS (
    SELECT
        Year,
        Total_Premium,
        LAG(Total_Premium) OVER (ORDER BY Year) AS Previous_Premium
    FROM yearly_premium
)
SELECT
    ROUND(AVG(
        ((Total_Premium - Previous_Premium) / Previous_Premium) * 100
    ), 2) AS Average_Premium_Growth_Rate
FROM growth
WHERE Previous_Premium IS NOT NULL
AND Previous_Premium <> 0;	

-- Is the premium growth trend increasing or decreasing over time?


WITH yearly_premium AS (
    SELECT
        YEAR(STR_TO_DATE(`Policy Start Date`, '%Y-%m-%d')) AS Year,
        SUM(`Premium Amount`) AS Total_Premium
    FROM policy_details
    GROUP BY Year
),
growth AS (
    SELECT
        Year,
        Total_Premium,
        LAG(Total_Premium) OVER (ORDER BY Year) AS Previous_Premium
    FROM yearly_premium
),
growth_rate AS (
    SELECT
        Year,
        ROUND(
            ((Total_Premium - Previous_Premium)
            / Previous_Premium) * 100, 2
        ) AS Growth_Rate
    FROM growth
    WHERE Previous_Premium > 0
)
SELECT
    CASE
        WHEN MAX(Growth_Rate) = MIN(Growth_Rate)
            THEN 'Stable'
        WHEN SUBSTRING_INDEX(
            GROUP_CONCAT(Growth_Rate ORDER BY Year DESC), ',', 1
        ) > SUBSTRING_INDEX(
            GROUP_CONCAT(Growth_Rate ORDER BY Year ASC), ',', 1
        )
            THEN 'Increasing'
        ELSE 'Decreasing'
    END AS Premium_Growth_Trend
FROM growth_rate;

-- Calculate the difference between the highest and lowest premium growth rates.

WITH yearly_premium AS (
    SELECT
        YEAR(STR_TO_DATE(`Policy Start Date`, '%Y-%m-%d')) AS Year,
        SUM(`Premium Amount`) AS Total_Premium
    FROM policy_details
    GROUP BY Year
),
growth AS (
    SELECT
        Year,
        Total_Premium,
        LAG(Total_Premium) OVER (ORDER BY Year) AS Previous_Premium
    FROM yearly_premium
),
growth_rate AS (
    SELECT
        Year,
        ((Total_Premium - Previous_Premium)
        / Previous_Premium) * 100 AS Growth_Rate
    FROM growth
    WHERE Previous_Premium > 0
)
SELECT
    ROUND(MAX(Growth_Rate) - MIN(Growth_Rate), 2)
    AS Difference_In_Premium_Growth_Rate
FROM growth_rate;


-- What is the yearly trend of policies ending from 2016 to 2034?

SELECT
    YEAR(STR_TO_DATE(`Policy End Date`, '%Y-%m-%d')) AS Year,
    COUNT(*) AS Total_Policies_Ended
FROM policy_details
WHERE YEAR(STR_TO_DATE(`Policy End Date`, '%Y-%m-%d'))
BETWEEN 2016 AND 2034
GROUP BY Year
ORDER BY Year desc;
