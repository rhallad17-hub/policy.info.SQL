# policy.info.SQL
### Business Problem
An insurance company needs to understand more than how many policies it has issued. It also needs to know which policies remain active, which customer groups participate most, how premiums change over time, and how claims and policy endings affect the overall portfolio. I wanted to use the data to answer these questions and uncover patterns that could be easy to miss when looking at individual records.

### Project Goal
I used SQL to explore the insurance database and turn policy, customer, claims, and payment information into meaningful business insights. My focus was on understanding the policy portfolio, identifying customer and policy-type patterns, and examining premium growth and policy status.

### How I Used SQL
I worked with the customer, policy, claims, payment history, and additional details tables. I used aggregate functions such as `COUNT()`, `SUM()`, and `AVG()` to calculate key measures, and `CASE` statements to classify policies and customers. I joined policy and customer data to analyze policies by age group and gender. For premium trends, I used CTEs, `LAG()`, and year-over-year calculations to compare yearly premiums and examine growth over time.

### Key Analysis
- **Portfolio overview:** Counted customers and policies, and calculated total claim amount, average coverage, and average premium.
- **Policy status:** Measured the active-policy percentage, compared active and inactive policies, and reviewed active, lapsed, and terminated policies.
- **Customer insights:** Compared policy participation by age group and gender, including the leading age groups and the difference between male and female policy counts.
- **Policy-type comparison:** Identified policy types with the highest and lowest policy counts and compared Auto and Health policies.
- **Premium growth:** Calculated average premium growth, examined whether the trend was increasing or decreasing, and measured the difference between the highest and lowest growth rates.
- **Policy end-date trend:** Counted policies ending by year from 2016 to 2034.

### Business Impact
This analysis helps turn the insurance database into a clearer picture of the policy portfolio. It makes it easier to see where policy participation is concentrated, how active and inactive policies compare, and how premium totals are changing over time. These findings can support discussions about customer segments, policy retention, premium performance, and future planning—while giving decision-makers a stronger starting point for investigating the reasons behind the patterns.
