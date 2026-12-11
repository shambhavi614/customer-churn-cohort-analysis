
# Subscription Intelligence

### Customer Churn, Cohort Retention & Revenue Leakage Analytics

An end-to-end SaaS data analytics project using SQL, SQLite, Power BI, Power Query, and DAX to analyze customer churn, subscription retention, recurring revenue exposure, and payment performance.

## Project Overview

Customer retention is a critical factor in the success of subscription-based businesses. This project investigates customer cancellation patterns, long-term retention, revenue exposure, and payment failures to generate actionable business insights.

## Business Objectives

- Identify customer cancellation patterns.
- Analyze subscription performance across plans.
- Evaluate customer retention using cohort analysis.
- Quantify recurring revenue associated with cancellations.
- Identify high-risk customer segments and acquisition channels.
- Analyze payment failures and invoice recovery.
- Provide data-driven business recommendations.

## Tech Stack

| Technology | Purpose |
|---|---|
| SQLite | Relational database |
| SQL | Data extraction and analytical queries |
| DB Browser for SQLite | Database exploration |
| Power BI | Interactive dashboard |
| Power Query | Data transformation |
| DAX | KPI calculations |
| VS Code | Project development |
| Git & GitHub | Version control and portfolio hosting |

## Dataset Overview

The project uses a synthetic SaaS subscription dataset.

Analysis period: January 2023 - December 2025.

| Table | Records |
|---|---:|
| Accounts | 5,000 |
| Subscriptions | 5,000 |
| Plans | 4 |
| Invoices | 85,448 |
| Payments | 87,287 |
| Total | 182,739 |

## Data Model

The relational data model connects five tables:

- Accounts to Subscriptions: One-to-One
- Plans to Subscriptions: One-to-Many
- Subscriptions to Invoices: One-to-Many
- Invoices to Payments: One-to-Many

## Project Workflow

1. Business problem definition
2. Database exploration
3. Data quality validation
4. SQL-based exploratory analysis
5. Customer segmentation
6. Churn and revenue analysis
7. Cohort retention analysis
8. Power BI data modelling
9. DAX measure development
10. Interactive dashboard development
11. Business recommendations

## Key Performance Indicators

| KPI | Result |
|---|---:|
| Total Customers | 5,000 |
| Active Subscriptions | 4,035 |
| Cancelled Subscriptions | 965 |
| Overall Cancellation Rate | 19.30% |
| Active MRR | 1,387,441 |
| Average Active MRR | 343.85 |
| Cancelled MRR | 342,673 |
| Failed Payment Rate | 8.23% |

The overall cancellation rate represents the observed cancellation proportion, not a monthly or annual churn rate.

Revenue figures are expressed in dataset monetary units.

## Power BI Dashboard

### 1. Executive Overview

Provides a consolidated view of business performance, customer acquisition, cancellations, recurring revenue, and payment failures.

Features:

- Interactive KPI cards
- Monthly acquisition trends
- Monthly cancellation trends
- Customer segment analysis
- Dynamic filters

![Executive Overview](screenshots/01_executive_overview.png)

### 2. Churn & Revenue Analysis

Identifies customer cancellation patterns and financially significant subscription losses.

Features:

- Cancelled MRR by subscription plan
- Cancellation rate by plan
- Acquisition channel analysis
- Customer segment analysis
- Strategic business recommendations

![Churn and Revenue Analysis](screenshots/02_churn_revenue_analysis.png)

### 3. Cohort Retention Analysis

Analyzes customer retention based on subscription start month and subsequent lifecycle periods.

Features:

- Monthly customer cohorts
- Retention heatmap
- Long-term retention analysis
- Identification of underperforming cohorts

![Cohort Retention Analysis](screenshots/03_cohort_retention_analysis.png)

## Key Business Insights

### Customer Churn

- 19.30% of recorded subscriptions were cancelled.
- Enterprise recorded the highest cancellation proportion at 21.20%.
- Starter recorded the highest cancellation volume with 482 cancellations.
- SMB customers recorded a cancellation proportion of 19.85%.

### Revenue Exposure

- Cancelled subscriptions were associated with 342,673 in MRR.
- Enterprise and Scale account for 75.01% of cancelled MRR.
- Starter contributes only 7.10% of cancelled MRR despite having the largest cancellation volume.

### Acquisition Channel Performance

- Outbound recorded the highest cancellation proportion at 21.53%.
- Partner recorded the lowest cancellation proportion at 16.80%.
- The difference between these channels is 4.73 percentage points.

### Cohort Retention

- January 2023 cohort retention declined to 69.51% at Month 24.
- August 2023 recorded Month 24 retention of 59.86%.
- July 2023 maintained Month 24 retention of 77.48%.
- Newer cohorts require longer observation periods.

### Payment Performance

- 7,186 payment attempts failed.
- The overall payment failure rate was 8.23%.
- 93.54% of invoices with failed attempts also recorded a successful attempt.
- 464 invoices recorded only failed attempts.

## Business Recommendations

| Priority | Recommendation |
|---|---|
| High | Prioritize Enterprise and Scale retention |
| High | Improve Starter customer onboarding |
| High | Introduce lifecycle-based retention campaigns |
| Medium | Investigate Outbound acquisition quality |
| Medium | Strengthen payment recovery processes |

## SQL Techniques

- INNER JOIN and LEFT JOIN
- Common Table Expressions (CTEs)
- Recursive CTEs
- CASE expressions
- Aggregate functions
- Date-based calculations
- Conditional aggregation
- Cohort retention calculations

## Project Structure

```text
customer-churn-cohort-analysis/
|
|-- data/
|   |-- raw/
|   |-- processed/
|
|-- sql/
|-- notebooks/
|
|-- dashboard/
|   |-- churn_retention_dashboard.pbix
|
|-- reports/
|   |-- business_recommendations.pdf
|
|-- screenshots/
|   |-- 01_executive_overview.png
|   |-- 02_churn_revenue_analysis.png
|   |-- 03_cohort_retention_analysis.png
|
|-- README.md
```

## Business Report

The detailed business analysis, methodology, findings, limitations, and strategic recommendations are available here:

[Business Recommendation Report](reports/business_recommendations.pdf)

## How to Explore the Project

1. Clone or download this repository.
2. Explore the SQLite dataset using DB Browser for SQLite.
3. Execute the SQL analysis queries.
4. Open the PBIX file using Power BI Desktop.
5. Explore the dashboard using interactive filters.

Refreshing the dashboard may require a SQLite ODBC driver and local data source configuration.

## Limitations

- The dataset is synthetic.
- Cancellation reasons are unavailable.
- Customer product usage data is unavailable.
- Newer cohorts have shorter observation periods.
- Cancellation proportions are not adjusted for customer tenure.
- Cancelled MRR does not represent cumulative historical revenue loss.
- Payment failures do not establish causation with churn.
- Dataset currency has not been independently verified.

## Future Enhancements

- Predictive churn modelling
- Customer lifetime value estimation
- Customer health scoring
- Survival analysis
- Revenue forecasting
- Automated analytics pipelines

## Author

**Shambhavi Jha**

B.Tech - Computer Science and Engineering (Artificial Intelligence)

GitHub: [shambhavi614](https://github.com/shambhavi614)

---

This project demonstrates practical skills in SQL, business intelligence, data modelling, customer analytics, revenue analysis, and data-driven decision-making.
