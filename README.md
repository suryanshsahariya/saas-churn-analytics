# RavenStack SaaS Churn & Retention Analytics

I built this project to understand how customer churn, subscription revenue, product usage, and support experience relate to each other in a B2B SaaS business.

The project starts with raw multi-table data and goes through Python cleaning and analysis, SQL business analysis, Excel reporting, and a three-page Power BI dashboard.

> **Note:** RavenStack is a synthetic SaaS dataset, so the findings below describe patterns in generated data rather than real customer behavior.

---

## What I wanted to find out

The main questions I explored were:

- How large is the current customer base and what is the current churn rate?
- Which industries, plan tiers, countries, and referral sources have higher churn?
- How much recurring revenue is currently associated with active subscriptions?
- How does revenue differ between retained and churned accounts?
- What are the most common recorded reasons for churn?
- How does churn activity change over time?
- Are there differences in subscription behavior, product usage, and support experience between churned and retained customers?

---

## Dataset

The project uses the [RavenStack SaaS Subscription and Churn Analytics Dataset](https://www.kaggle.com/datasets/rivalytics/saas-subscription-and-churn-analytics-dataset), a synthetic B2B SaaS dataset.

It contains five tables:

| Table | Records | Description |
|---|---:|---|
| `accounts` | 500 | Customer account information and current churn status |
| `subscriptions` | 5,000 | Subscription, plan, billing, and revenue data |
| `feature_usage` | 25,000 | Product usage activity |
| `support_tickets` | 2,000 | Customer support interactions |
| `churn_events` | 600 | Historical churn events and recorded reasons |

The main customer-level analysis is performed at the `account_id` level.

---

## Tools

- **Python** — pandas, NumPy, Jupyter
- **SQL** — SQLite
- **Excel** — analysis and reporting
- **Power BI** — interactive dashboard
- **Git/GitHub** — project organization and version control

---

## What I did

### 1. Python

I first explored and cleaned the five source tables.

The notebooks cover:

- Data understanding
- Data cleaning
- SQLite database setup
- Exploratory data analysis

The cleaned datasets are stored separately in `data/processed/` so the original raw files remain untouched.

### 2. SQL

I created a SQLite database containing the five source tables and wrote a separate business-analysis SQL script.

The SQL analysis covers:

- Overall churn KPIs
- Churn by plan tier
- Churn by industry
- Churn by referral source
- Active MRR and ARR
- Revenue by churn status
- Upgrade and downgrade behavior
- Auto-renew behavior
- Product engagement
- Support experience
- Churn reasons

The database and SQL script are available in the `sql/` folder.

### 3. Excel

I also created an Excel analysis workbook containing the supporting analysis and reporting.

### 4. Power BI

The final Power BI report has three pages.

**Page 1 — Executive Overview**

- Total Accounts
- Churned Accounts
- Churn Rate
- Active MRR
- Churn by Industry
- Churn by Referral Source
- Retained vs. Churned MRR
- Interactive filters
- Reset Filters control

**Page 2 — Customer & Churn Analysis**

- Churn by Plan Tier
- Customer Count by Plan Tier
- Churn by Country
- Churn Events by Reason
- Churn Events Over Time
- Plan Tier and Country filters

**Page 3 — Revenue & Subscription Analysis**

- Active MRR
- Active ARR
- Active Subscriptions
- MRR by Plan Tier
- ARR by Plan Tier
- Subscriptions by Plan Tier
- Billing Frequency breakdown
- Plan Tier and Billing Frequency filters

---

## A few numbers from the analysis

The current account-level picture is:

- **500** total accounts
- **110** churned accounts
- **390** retained accounts
- **22.0%** current churn rate
- **4,514** active subscriptions
- **$10.16M** active MRR
- **$121.92M** active ARR

The Power BI dashboard rounds some values for readability, so the active subscription count appears as approximately **5K**.

---

## What stood out

### Churn differs quite a bit by industry

DevTools had the highest observed churn rate at **31.0%**, while Cybersecurity was at **16.0%**.

That makes industry a useful dimension to investigate when looking for retention patterns.

### Referral source also shows a noticeable gap

Accounts acquired through events had the highest observed churn at **30.2%**, while partner referrals had the lowest at **14.6%**.

This doesn't prove that acquisition source causes churn, but it is a useful signal for further investigation.

### Churn isn't represented by a single metric

The project combines account status, subscription revenue, product usage, support interactions, and historical churn events.

One important distinction was keeping **current churn status** separate from the historical `churn_events` table. An account can appear in the churn-event history and later reactivate, so simply counting churn-event records would overstate current churn.

---

## Project structure

```text
saas-churn-analytics/
│
├── dashboard/
│   ├── saas_churn_analysis.xlsx
│   └── SaaS_Churn_Retention_Analytics.pbix
│
├── data/
│   ├── raw/
│   └── processed/
│
├── images/
│
├── notebooks/
│   ├── 01_data_understanding.ipynb
│   ├── 02_data_cleaning.ipynb
│   ├── 03_sql_database_setup.ipynb
│   └── 04_exploratory_data_analysis.ipynb
│
├── sql/
│   ├── business_analysis.sql
│   └── saas_churn.db
│
├── README.md
├── requirements.txt
└── .gitignore
```

## Running the project

Create a Python environment (Windows):

```bash
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
```

Open the notebooks in Jupyter Notebook or VS Code and run them in order:

1. [Data understanding](notebooks/01_data_understanding.ipynb)
2. [Data cleaning](notebooks/02_data_cleaning.ipynb)
3. [SQLite database setup](notebooks/03_sql_database_setup.ipynb)
4. [Exploratory data analysis](notebooks/04_exploratory_data_analysis.ipynb)

For the SQL analysis, open [`sql/saas_churn.db`](sql/saas_churn.db) in a SQLite-compatible tool, such as DB Browser for SQLite, and run [`sql/business_analysis.sql`](sql/business_analysis.sql).

- [Power BI report](dashboard/SaaS_Churn_Retention_Analytics.pbix)
- [Excel workbook](dashboard/saas_churn_analysis.xlsx)

## Workflow

Raw Data → Python → SQL → Excel → Power BI → Business Insights

## Dashboard Preview

![Executive Overview](images/SaaS%20Customer%20Churn%20%26%20Retention%20Analytics.png)

![Customer & Churn Analysis](images/Customer%20%26%20Churn%20Analysis.png)

![Revenue & Subscription Analysis](images/Revenue%20%26%20Subscription%20Analysis.png)
