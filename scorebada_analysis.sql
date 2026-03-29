-- Creating Schema
CREATE DATABASE scorebada;

-- Creating All Tables
CREATE TABLE dim_clients (
    client_id VARCHAR(10) PRIMARY KEY,
    client_name VARCHAR(100),
    industry VARCHAR(50),
    segment VARCHAR(20),
    hq_city VARCHAR(50),
    onboarding_date DATE,
    retainer_type VARCHAR(30),
    contract_value_inr BIGINT,
    client_status VARCHAR(20),
    account_manager VARCHAR(50)
);

CREATE TABLE dim_campaigns (
    campaign_id VARCHAR(10) PRIMARY KEY,
    client_id VARCHAR(10),
    campaign_name VARCHAR(200),
    campaign_type VARCHAR(50),
    platform VARCHAR(20),
    objective VARCHAR(30),
    start_date DATE,
    end_date DATE,
    season_tag VARCHAR(30),
    total_budget_inr BIGINT,
    campaign_status VARCHAR(20),
    campaign_manager VARCHAR(50),
    FOREIGN KEY (client_id) REFERENCES dim_clients(client_id)
);

CREATE TABLE dim_influencers (
    influencer_id VARCHAR(10) PRIMARY KEY,
    influencer_name VARCHAR(100),
    handle VARCHAR(50),
    primary_platform VARCHAR(20),
    category VARCHAR(30),
    tier VARCHAR(20),
    followers BIGINT,
    avg_engagement_rate FLOAT,
    cost_video_inr FLOAT,
    cost_image_inr FLOAT,
    cost_story_inr FLOAT,
    city VARCHAR(50)
);

CREATE TABLE fact_campaign_performance (
    performance_id VARCHAR(15) PRIMARY KEY,
    post_id VARCHAR(15),
    campaign_id VARCHAR(10),
    client_id VARCHAR(10),
    influencer_id VARCHAR(10),
    post_date DATE,
    content_format VARCHAR(20),
    platform VARCHAR(20),
    season_tag VARCHAR(30),
    day_number INT,
    impressions BIGINT,
    reach BIGINT,
    likes BIGINT,
    comments BIGINT,
    shares BIGINT,
    engagement_rate FLOAT,
    spend_inr FLOAT,
    conversions BIGINT,
    influencer_fee_inr FLOAT,
    platform_ads_inr FLOAT,
    content_production_inr FLOAT,
    agency_fee_inr FLOAT,
    roi_percent DOUBLE,
    roi_notes VARCHAR(50),
    FOREIGN KEY (campaign_id) REFERENCES dim_campaigns(campaign_id),
    FOREIGN KEY (client_id) REFERENCES dim_clients(client_id),
    FOREIGN KEY (influencer_id) REFERENCES dim_influencers(influencer_id)
);

-- Analysis --
select * from dim_clients;
select * from dim_campaigns;
select * from dim_influencers;
select * from fact_campaign_performance;

-- All clients with their segment and status
select client_name, segment, retainer_type, client_status
from dim_clients
order by segment, client_status;
-- most enterprise clients have churned and some mid-market clients too

-- Campaigns with their budget
select campaign_name, campaign_type, platform, season_tag, total_budget_inr, campaign_status
from dim_campaigns
order by total_budget_inr desc;
-- campaigns belong to enterprise clients, platform is a mix

-- campaigns count by status
select campaign_status, count(1) as campaign_count
from dim_campaigns
group by campaign_status
order by campaign_count desc;
-- most campaigns are completed as the data is from 2020

-- Total budget by platform
select platform, count(1) as campaign_count, sum(total_budget_inr) as total_budget,
round(avg(total_budget_inr),2) as avg_budget  
from dim_campaigns
where campaign_status!= 'cancelled'
group by platform
order by total_budget desc;
-- Instagram has the highest budget and highest campaign count

-- Influencer count by tier
select tier, count(1) as influencer_count, round(avg(cost_video_inr), 0) as avg_video_cost,
	round(avg(cost_image_inr), 0) as avg_image_cost, round(avg(cost_story_inr), 0) as avg_story_cost
from dim_influencers
group by tier
order by avg_video_cost desc;

select tier, min(avg_engagement_rate) as min_er, max(avg_engagement_rate) as max_er
from dim_influencers
group by tier
order by max_er desc;
-- we have highest number of micro influencers, mega influencers charge significantly higher,
-- but nano influencer's engagement rate is significantly higher than mega or macro influencers
-- and nano influencers charge way lesser than the other tiers

-- Campaigns by season with budget
select season_tag, count(1) as campaign_count, sum(total_budget_inr) as total_budget,
	round(avg(total_budget_inr),2) as avg_budget_per_campaign
from dim_campaigns
where campaign_status!= 'cancelled'
group by season_tag
order by total_budget desc;
-- Festive season has more budget but off peak season has slightly more campaigns

-- Client count by segment
select segment, count(1) as client_count, sum(contract_value_inr) as total_contract_value,
	round(avg(contract_value_inr),2) as avg_contract_value
from dim_clients
group by segment
order by total_contract_value desc;
-- SMB has highest client count but lowest contract value, highest contract value is of enterprise clients

-- Top 10 clients by contract value
select client_name, segment, industry, contract_value_inr, client_status, retainer_type
from dim_clients
order by contract_value_inr desc
limit 10;
-- Enterprise obviously have the highest contract value but most of them are churned

-- Client tenure and loyality analysis
select c.client_name, c.segment, c.client_status, min(year(ca.start_date)) as first_campaign_year,
	max(year(ca.start_date)) as last_campaign_year, max(year(ca.start_date))- min(year(ca.start_date)) as years_active,
    (case when c.client_status= 'churned'
		then max(year(ca.start_date))- min(year(ca.start_date)) else null end) as years_before_churn
from dim_clients c
join dim_campaigns ca on c.client_id= ca.client_id
where ca.campaign_status!= 'cancelled'
group by c.client_name, c.segment, c.client_status
order by c.segment, years_active desc;
-- On an average, churned enterprise clients were active for 1-2 years and SMB clients are active for 4-5 years 

-- Year over year campaign activity by segment
select year(ca.start_date) as year, c.segment, count(distinct c.client_id) as active_clients,
	count(ca.campaign_id) as total_campaigns, round(sum(ca.total_budget_inr),2) as total_budget
from dim_clients c
join dim_campaigns ca on c.client_id= ca.client_id
where ca.campaign_status!= 'cancelled'
group by year(ca.start_date), c.segment
order by year, c.segment;
-- SMB clients grew from 5 to 19 but their budget has negligible growth, enterprise revenue dropped as they churned

-- Enterprise clients churn timeline
select c.client_name, c.segment, c.client_status, year(c.onboarding_date) as onboarded_year,
	count(ca.campaign_id) as total_campaigns_run, min(year(ca.start_date)) as first_campaign_year,
    max(year(ca.start_date)) as last_campaign_year, 
    (case when c.client_status= 'churned' then max(year(ca.start_date))- year(c.onboarding_date) else null end) as years_before_churn
from dim_clients c
join dim_campaigns ca on c.client_id= ca.client_id
where c.segment= 'enterprise' and ca.campaign_status!= 'cancelled'
group by c.client_name, c.segment, c.client_status, c.onboarding_date
order by years_before_churn;
-- 8 out of 12 clients left after 1 year as year_before_churn= 1

-- Campaign performance per client
select c.client_id, c.client_name, c.segment, c.industry, count(distinct ca.campaign_id) as campaigns_run,
	round(sum(ca.total_budget_inr),2) as total_budget, round(avg(f.engagement_rate),2) as avg_engagement_rate,
    round(avg(f.roi_percent),2) as avg_roi, sum(f.reach) as total_reach, sum(f.conversions) as total_conversions
from dim_clients c
join dim_campaigns ca on c.client_id= ca.client_id
join fact_campaign_performance f on ca.campaign_id= f.campaign_id
where f.day_number= 1 and ca.campaign_status!= 'cancelled'
group by c.client_id, c.client_name, c.segment, c.industry
order by c.segment, avg_roi desc;
-- clients with highest budgets have high reach and conversions but low roi and probably that is why they churned
-- but clients with lower budgets have good engagement rates

-- Platform performance comparison
select ca.platform, count(distinct ca.campaign_id) as campaigns, round(sum(ca.total_budget_inr)/10000000,2) as total_budget_cr,
	round(avg(f.engagement_rate),2) as avg_engagement_rate, round(avg(f.roi_percent),2) as avg_roi,
    round(avg(f.reach),0) as avg_reach_per_post
from dim_campaigns ca
join fact_campaign_performance f on ca.campaign_id= f.campaign_id
where f.day_number= 1 and f.roi_percent is not null
group by ca.platform
order by avg_roi desc;
-- instagram delivers the highest roi and gets the most budget but facebook and twitter have higher engagement rate
-- maybe these platforms have more engaged niche audiences but engagement is not translating to roi and reach is lower too

-- content format performance comparison
select f.content_format, count(distinct f.post_id) as total_posts,
	round(avg(f.engagement_rate),2) as avg_engagement_rate, round(avg(f.reach),0) as avg_reach,
    round(avg(f.conversions), 1) as avg_conversions_per_post
from fact_campaign_performance f
where f.day_number= 1
group by f.content_format
order by avg_engagement_rate desc;
-- youtube has the highest reach, reel is the second highest and lowest are static post and story and same for conversions too

-- Influencer tier cost vs actual performance
select i.tier, count(distinct f.post_id) as total_posts, round(avg(f.spend_inr),1) as avg_spend_per_post,
	round(avg(f.engagement_rate),2) as avg_engagement_rate, round(avg(f.reach),0) as avg_reach,
    round(avg(f.engagement_rate)/ nullif(avg(f.spend_inr),0)* 100000, 4) as engagement_per_lakh_spent
from fact_campaign_performance f
join dim_influencers i on f.influencer_id= i.influencer_id
where f.day_number= 1 and f.spend_inr> 0
group by i.tier
order by engagement_per_lakh_spent desc;
-- nano influencers deliver 199 engagement units per 1L, mega influencers deliver only 0.21 engagement units per 1L spent
-- mega influencers avg spend per post is too high compared to nano who has way better engagement rate

-- Account manager work analysis
select c.account_manager, c.segment, count(distinct c.client_id) as clients_manged,
	count(ca.campaign_id) as total_campaigns, round(count(ca.campaign_id)/ count(distinct c.client_id),1) as avg_campaigns_per_client,
    round(sum(ca.total_budget_inr)/ 10000000, 2) as total_budget_managed_cr
from dim_clients c
join dim_campaigns ca on c.client_id= ca.client_id
where ca.campaign_status!= 'cancelled'
group by c.account_manager, c.segment
order by c.account_manager, c.segment;

-- enterprise ROI decline over years
with cte1 as (
select year(ca.start_date) as year, round(avg(f.roi_percent),2) as avg_roi
from dim_campaigns ca
join fact_campaign_performance f on ca.campaign_id= f.campaign_id
join dim_clients c on ca.client_id= c.client_id
where c.segment= 'enterprise' and f.roi_percent is not null
	and f.day_number= 1
group by year(ca.start_date))
select year, avg_roi, lag(avg_roi) over(order by year) as prev_year_roi,
	round(avg_roi- lag(avg_roi) over(order by year),2) as roi_change,
    round((avg_roi- lag(avg_roi) over(order by year))/ lag(avg_roi) over(order by year)*100, 2) as roi_change_pct
from cte1
order by year;
-- ROI was stable till 2022, decline started in 2023 and starting 2024 clients started churning

-- Calculating seasonal ROI vs budget allocation
with cte1 as (
select ca.season_tag, count(distinct ca.campaign_id) as total_campaigns,
	sum(ca.total_budget_inr) as total_budget, round(avg(f.roi_percent),2) as avg_roi,
    round(avg(f.reach),0) as avg_reach, round(avg(f.engagement_rate),2) as avg_engagement_rate
from dim_campaigns ca
join fact_campaign_performance f on ca.campaign_id= f.campaign_id
where f.roi_percent is not null and f.day_number= 1 and ca.campaign_status!= 'cancelled'
group by ca.season_tag)
select season_tag, total_campaigns, total_budget/10000000 as total_budget_cr, avg_roi, avg_reach,
	avg_engagement_rate, round(total_budget/sum(total_budget) over()*100, 2) as budget_share_pct,
    round(avg_roi/ sum(avg_roi) over()*100, 2) as roi_share_pct,
    (case when avg_roi> 25 then 'High Performing'
		when avg_roi between 15 and 25 then 'Medium Performing'
        else 'Low Performing' end) as performance_category
from cte1
order by avg_roi desc;
-- Off peak is getting 25% of the total budget but delivers lowest ROI.
-- Festive gives better ROI with approximately teh same budget. Independence day is delivering great ROI but budget allocated is lower

-- Platform budget vs ROI over years
with cte1 as (
select year(ca.start_date) as year, ca.platform, count(distinct ca.campaign_id) as campaigns,
sum(ca.total_budget_inr) as total_budget, round(avg(f.roi_percent), 2) as avg_roi
from dim_campaigns ca
join fact_campaign_performance f on ca.campaign_id= f.campaign_id
where f.roi_percent is not null and f.day_number= 1 and ca.campaign_status!= 'cancelled'
group by year(ca.start_date), ca.platform)
select year, platform, campaigns, (total_budget/10000000) as budget_cr, avg_roi,
	round(sum(total_budget/10000000) over(partition by platform order by year), 2) as running_total_budget_cr,
    round(avg(avg_roi)
		over(partition by platform order by year rows between 2 preceding and current row), 2) as rolling_3yr_avg_roi,
	lag(avg_roi) over(partition by platform order by year) as prev_year_roi, 
    round(avg_roi- lag(avg_roi) over(partition by platform order by year), 2) as roi_change
from cte1
order by year, budget_cr desc;
-- Facebook's ROI has declined, recovered temporarily, then dipped again and running total budget was good but inconsistent performance
-- Twitter's ROI kept fluctuating consistently, budget kind of wasted on low performing platform
-- Instagram's ROI has been good but declined in 2024 and 2025 maybe due to wrong content format mix
-- Youtube's ROI has been the highest consistently but budget allocated is low 

-- Content Format shift over years
with cte1 as (
select year(ca.start_date) as year, f.content_format, count(distinct f.post_id) as total_posts,
	round(avg(f.engagement_rate), 2) as avg_engagement_rate,
    round(avg(f.reach), 0) as avg_reach, round(avg(f.conversions), 1) as avg_conversions
from fact_campaign_performance f
join dim_campaigns ca on f.campaign_id= ca.campaign_id
where f.day_number= 1
group by year(ca.start_date), f.content_format
),
cte2 as (
select year, content_format, total_posts, avg_engagement_rate, avg_reach, avg_conversions, 
	round(total_posts* 100.0/ sum(total_posts) over(partition by year), 2) as format_share_pct,
    rank() over(partition by year order by total_posts desc) as format_rank
from cte1
)
select year, content_format, total_posts, format_share_pct, format_rank, avg_engagement_rate,
	avg_reach, avg_conversions, lag(format_share_pct) over(partition by content_format order by year) as prev_year_share,
    round(format_share_pct- lag(format_share_pct) over(partition by content_format order by year), 2) as share_change
from cte2
order by year, format_rank;
-- 2020: static post ranks 1, youtube 2nd, reel ranks 6
-- 2021: stati post still topped, reel ranks 6 with slow growth of 3.30
-- 2022: static again ranks 1, reel ranks 3 but story ranks 2
-- 2023: static still rank 1 but reel finally ranks 2 showing the shift, youtube ranks 5 despite delivering highest reach
-- 2024: major shift as youtube ranks 1 and reel ranks 2 and static dropped to rank 3
-- 2025: reel ranks 1, sttaic post ranks 2 and this yar youtube ranks 3

-- Influencer tier budget allocation vs ROI by segment
with cte1 as(
select c.segment, i.tier, count(distinct f.post_id) as total_posts,
	round(avg(f.spend_inr), 0) as avg_spend_per_post, round(avg(f.engagement_rate),2) as avg_engagement_rate,
    round(avg(f.reach),0) as avg_reach, round(avg(f.roi_percent),2) as avg_roi,
    round(avg(f.engagement_rate)/ nullif(avg(f.spend_inr),0)* 100000, 4) as engagement_per_lakh
from fact_campaign_performance f
join dim_clients c on f.client_id= c.client_id
join dim_influencers i on f.influencer_id= i.influencer_id
where f.day_number= 1 and f.spend_inr> 0
group by c.segment, i.tier
)
select segment, tier, total_posts, avg_spend_per_post, avg_engagement_rate, avg_reach,
	avg_roi, engagement_per_lakh, 
    round(sum(avg_spend_per_post* total_posts) over(partition by segment), 0) as total_segment_spend,
    round(avg_spend_per_post* total_posts* 100.0/ 
		sum(avg_spend_per_post* total_posts) over(partition by segment),2) as spend_share_pct,
	rank() over(partition by segment order by engagement_per_lakh desc) as efficiency_rank
from cte1
order by segment, efficiency_rank;
-- Nano: efficiency_rank 1, engagement_per_lakh 199.38 but only 0.89% spend share
-- Micro: efficiency_rank 2, engagement_per_lakh 39.83 and only 6.55% spend share
-- Mid-Tier: efficiency_rank 3 and 27.35% spend share
-- Macro: efficiency_rank 4, engagement_per_lakh 1.31 and 39.08% spend share
-- Mega: efficiency_rank 5, engagement_per_lakh 0.21 and 26.13% spend share
-- for enterprise top 2 most efficient tiers(nano & micro) get only 7.44% of total spend
-- bottom 2 least efficient tiers(macro & mega) get 65.21% of total spend that isenterprise was spending 65% of the
-- influencer budget on the least efficient tiers
-- same pattern for mid-market, SMB clients accidentally have better influencer strategy than enterprise because they can't afford macro and mega

-- SMB resource consumption vs revenue contribution
with cte1 as (
select c.segment, c.account_manager, count(distinct c.client_id) as total_clients,
	count(distinct ca.campaign_id) as total_campaigns, round(sum(ca.total_budget_inr)/10000000, 2) as total_budget_cr,
    round(avg(ca.total_budget_inr)/100000, 2) as avg_budget_per_campaign_lakhs,
    round(avg(f.engagement_rate), 2) as avg_engagement_rate, round(avg(f.roi_percent), 2) as avg_roi
from dim_clients c
join dim_campaigns ca on c.client_id = ca.client_id
join fact_campaign_performance f on ca.campaign_id = f.campaign_id
where ca.campaign_status != 'Cancelled' and f.day_number = 1 and f.roi_percent is not null
group by c.segment, c.account_manager
),
cte2 as (
select sum(total_campaigns) as grand_total_campaigns, sum(total_budget_cr) as grand_total_budget
from cte1
)
select c1.segment, c1.account_manager, c1.total_clients, c1.total_campaigns,
	c1.total_budget_cr, c1.avg_budget_per_campaign_lakhs, c1.avg_engagement_rate, c1.avg_roi,
    round(c1.total_campaigns * 100.0 / c2.grand_total_campaigns, 2) as campaign_share_pct,
    round(c1.total_budget_cr * 100.0 / c2.grand_total_budget, 2) as budget_share_pct,
    round(c1.total_budget_cr / c1.total_campaigns, 4) as revenue_per_campaign_cr
from cte1 c1
cross join cte2 c2
order by c1.segment, c1.total_budget_cr desc;
-- There is a clear resource imbalance, SMB managers show higher engagement rates than enterprise managers confirming that
-- nano or micro influencers used in SMB campaigns deliver better engagement but the revenue impact is negligible

-- Budget reallocation impact simulation
with cte1 as (
select ca.platform, round(sum(ca.total_budget_inr)/10000000, 2) as current_budget_cr,
	round(avg(f.roi_percent), 2) as current_avg_roi, 
    round(sum(ca.total_budget_inr) * avg(f.roi_percent) / 100 / 10000000, 2) as current_returns_cr
from dim_campaigns ca
join fact_campaign_performance f on ca.campaign_id = f.campaign_id
where f.day_number = 1 and f.roi_percent is not null and ca.campaign_status != 'Cancelled'
group by ca.platform
),
cte2 as (
select platform, current_budget_cr, current_avg_roi, current_returns_cr,
	case when platform = 'Instagram' then round(current_budget_cr * 1.20, 2)
		when platform = 'YouTube' then round(current_budget_cr * 1.40, 2)
        when platform = 'Facebook' then round(current_budget_cr * 0.60, 2)
        when platform = 'Twitter-X' then round(current_budget_cr * 0.40, 2) end as proposed_budget_cr,
	current_avg_roi as proposed_roi
from cte1
)
select platform, current_budget_cr, proposed_budget_cr,
	ROUND(proposed_budget_cr - current_budget_cr, 2) as budget_change_cr, current_avg_roi as avg_roi_pct,
    current_returns_cr as current_returns_cr, round(proposed_budget_cr * proposed_roi / 100, 2) as proposed_returns_cr,
    round((proposed_budget_cr * proposed_roi / 100) - current_returns_cr, 2) as additional_returns_cr
from cte2
order by current_budget_cr desc;
-- reallocation of budgets shows positive picture, by simply shifting budget away from facebook and twitter towards
-- instagram and youtube without spending a spending a single rupee more in total, the company can generate 704cr more in returns
-- for their clients, this directly improves client ROI which directly reduces churn
-- reduce facebook budget by 40% which will save 439cr with only 68cr loss in returns. reduce twitter budget by 60% which will save
-- 371cr wih only 55cr loss in returns, redirect 810cr saved to instagram and youtube
