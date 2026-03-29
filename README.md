# Scorebada Media Marketing- End-to-End Data Analytics Project

## Project Overview

Scorebada Media Marketing is a Delhi-based digital marketing agency founded in 2020 offering six services- Influencer Marketing, Meme Marketing, Social Media Marketing, Content Production, Corporate Branding and VFX & Post Production.

This project is a complete end-to-end data analytics engagement covering 366,611 records across 4 tables spanning January 2020 to February 2026. The goal was to identify the root causes of Scorebada's 83% revenue decline between 2023 and 2025 and deliver 6 data-backed recommendations to reverse the trend.

## Problem Statement

Scorebada grew rapidly between 2020 and 2023, successfully onboarding 15 Enterprise clients including ZEE5, Hotstar, Amazon India, Nykaa and Swiggy. Total campaign budget under management peaked at Rs. 14.52 Cr in 2023.

From 2024 onwards the agency experienced a sharp decline:
- Enterprise revenue collapsed **83%** from Rs. 14.52 Cr (2023) to Rs. 2.53 Cr (2025)
- **80% of Enterprise clients churned**- 12 out of 15 clients left
- **67% of churned Enterprise clients left within just 1 year** of onboarding
- Average Enterprise ROI declined **40.9%** from 31.74% (2022) to 18.77% (2025)

The data pointed to 6 specific root causes all of which were visible in the data but not being monitored.

## Tools and Technologies

| Tool | Purpose |
|---|---|
| Python (Pandas, Matplotlib, NumPy) | Data generation, EDA, cleaning and benchmarking |
| MySQL | SQL analysis — 25 queries from Basic to Advanced |
| Microsoft Excel (Power Pivot) | Data modeling, pivot analysis |
| Power BI | Interactive 4-page dashboard with DAX measures |
| Jupyter Notebook | Python notebooks for all analysis |
| GitHub | Version control and project documentation |

**Libraries Used:** Pandas, NumPy, Matplotlib, Seaborn, OpenPyXL, Warnings

## Project Structure
```
ScoreBada/
│
├── raw_data/                          # Raw generated CSV files
│   ├── raw_clients.csv
│   ├── raw_campaigns.csv
│   ├── raw_influencers.csv
│   └── raw_fact_campaign_performance.csv
│
├── cleaned/                           # Cleaned CSV files
│   ├── cleaned_clients.csv
│   ├── cleaned_campaigns.csv
│   ├── cleaned_influencers.csv
│   └── cleaned_fact_campaign_performance.csv
│
├── sql_charts/                        # Excel charts exported from SQL analysis
│
├── notebooks/                         # Jupyter notebooks
│   ├── 01_data_generation.ipynb
│   ├── 02_eda_and_cleaning.ipynb
│   └── 03_benchmarking_analysis.ipynb
│
├── scorebada_sql_analysis.sql         # 25 SQL queries with observations
├── data_modeling_and_pivot_analysis.xlsx  # Excel data modeling and pivot charts
├── scorebada_powerbi_dashboard.pbix   # Power BI dashboard
├── python_benchmarking_analysis.png   # Benchmarking visualization
├── scorebada_presentation.pptx        # 13-slide PowerPoint deck
└── README.md                          # Project documentation
```

## Data Schema- Star Schema

The project uses a star schema with 3 dimension tables and 1 central fact table.

| Table | Rows | Description |
|---|---|---|
| dim_clients | 50 | Client details: segment, industry, contract value, status |
| dim_campaigns | 387 | Campaign details: platform, budget, season, type |
| dim_influencers | 100 | Influencer details: tier, followers, engagement rate, costs |
| fact_campaign_performance | 366,611 | Post-level daily performance: reach, engagement, spend, ROI |

**Relationships:**
- `dim_clients.client_id` → `fact_campaign_performance.client_id`
- `dim_campaigns.campaign_id` → `fact_campaign_performance.campaign_id`
- `dim_influencers.influencer_id` → `fact_campaign_performance.influencer_id`

## 6 Key Findings

### Finding 1: Enterprise Client Churn Tragedy
- 80% of Enterprise clients churned , 12 out of 15 clients left
- 67% of churned Enterprise clients left within just 1 year of onboarding
- Enterprise ROI declined 40.9% from 31.74% (2022) to 18.77% (2025)
- Churn risk model correctly predicted 5 out of 5 Enterprise churns with 100% accuracy
- ZEE5, Scorebada's oldest active Enterprise client is showing High Risk for 3 consecutive years

### Finding 2: Influencer Budget is Heavily Misallocated
- 65% of Enterprise influencer spend goes to Macro and Mega tiers, the 2 least efficient tiers
- Nano influencers deliver 199.4 engagement per Rs. 1L vs Mega's 0.21, a 950x difference
- Shifting to Micro tier from Macro delivers 30x more engagement per rupee

### Finding 3: Wrong Platform Strategy
- Facebook and Twitter-X deliver only 15% avg ROI vs Instagram's 33.24% a 2x gap
- Facebook and Twitter-X received Rs. 17 Cr combined budget despite consistently underperforming
- YouTube delivers 26.83% ROI but remains significantly underfunded

### Finding 4: Content Format Mismatch
- Static Post is over-indexed at 22.12% of content mix vs industry standard of 8% which is 2.75x more
- YouTube Video delivers 220,691 avg reach and Reel delivers 158,758, both 2x more than Static Post
- The shift to video content happened 3-4 years too late, Reels only became dominant format in 2025

### Finding 5: Seasonal Budget Misallocation
- Off-Peak season receives Rs. 12.81 Cr, nearly as much as Festive (Rs. 14.67 Cr)
- Off-Peak delivers only 21.31% avg ROI vs Festive's 37.08%, a 74% performance gap
- IPL and Independence Day are significantly underfunded relative to their ROI potential

### Finding 6: SMB Client Overload
- SMB managers handle 38.76% of all campaigns but generate only 0.07% of total revenue
- Each Enterprise campaign generates Rs. 123L vs Rs. 0.07L per SMB campaign, a 1,763x difference
- 100% SMB retention but negligible revenue contribution is stretching team capacity

## 6 Data-Backed Recommendations

| # | Recommendation | Projected Impact |
|---|---|---|
| 1 | Implement monthly client health monitoring using campaign frequency and ROI trend signals | Prevent next Enterprise churn- ZEE5 needs immediate intervention |
| 2 | Shift 60-70% of influencer budget to Micro and Mid-Tier tiers | 30x more engagement per rupee vs current Macro/Mega allocation |
| 3 | Reduce Facebook by 40% and Twitter-X by 60%, redirect to Instagram and YouTube | 2x ROI improvement on redirected budget |
| 4 | Set content mix targets- Reel 35%, YouTube Video 20%, Carousel 15%, Static Post 8% | 2x reach per post vs current Static Post dominated mix |
| 5 | Concentrate 70% of annual budget in Festive, IPL and Independence Day seasons | 74% higher ROI vs Off-Peak campaigns |
| 6 | Set minimum budget threshold for new SMB client onboarding | Free up 40% of team capacity for Enterprise retention and acquisition |

## Industry Benchmarking (2025)

Scorebada's 2025 performance was benchmarked against the most recent published industry reports covering 2025 data.

| Metric | Scorebada 2025 | Industry Benchmark | Status | Source |
|---|---|---|---|---|
| Nano influencer engagement rate | 6.13% | 4.00% | Above | Qoruz India 2025 |
| Micro influencer engagement rate | 5.08% | 2.50% | Above | Qoruz India 2025 |
| Reel content format engagement rate | 4.42% | 4.50% | Below | SocialInsider 2026 |
| Static Post content mix share | 22.12% | 8.00% | Over-indexed | IMF Creator Report 2026 |
| Reel content mix share | 29.19% | 35.00% | Under-indexed | IMF Creator Report 2026 |
| Enterprise client retention rate | 20.0% | 80.0% | Critical | AgencyAnalytics 2024 |
| SMB client retention rate | 100.0% | 80.0% | Excellent | AgencyAnalytics 2024 |

**Benchmark Sources:**
- Influencer Marketing Hub Benchmark Report 2026
- Qoruz India Engagement Rate Benchmarks 2025
- AgencyAnalytics Marketing Agency Benchmarks 2024
- SocialInsider Instagram Organic Benchmarks 2026
- Influencer Marketing Factory Creator Economy Report 2026

## Project Workflow

The project was executed in the following sequence:

1. **Data Generation** — Synthetic but realistic dataset generated using Python covering Jan 2020 to Feb 2026
2. **EDA and Data Cleaning** — Exploratory analysis followed by cleaning of 6 data quality issues across 4 tables
3. **SQL Analysis** — 25 queries from Basic to Advanced uncovering all 6 business problems
4. **Industry Benchmarking** — Python analysis comparing Scorebada's 2025 metrics against 5 industry reports
5. **Power BI Dashboard** — 4-page interactive dashboard with DAX measures and Date Table
6. **Presentation** — 13-slide PowerPoint deck with findings and recommendations

> This is a portfolio project. Code and data files are shared for reference only and are not intended for reproduction or commercial use.

## About the Analyst

**Connect:**
- GitHub: github.com/Rads1508
- Email: [radhika.agnihotri1508@gmail.com]

---
*This project was completed as a freelance engagement for Scorebada Media Marketing, Delhi. January 2026 — March 2026.*