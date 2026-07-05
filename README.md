# ecommerce-customer-analytics-
SQL analysis of e-commerce customer behavior — cohorts, churn, LTV, retention, product affinity, and segmentation.

## Dataset

This project uses a synthetic (self-generated) e-commerce dataset designed to simulate 
realistic customer purchasing behavior. It includes the following tables:

- **Customers** — customer records with signup dates
- **Orders** — order-level records with dates and totals
- **Products** — product catalog
- **Order Items** — individual line items per order (linking orders to specific products)

The dataset is intentionally small in scale, allowing the full analytical workflow — 
from cohort analysis to segmentation — to be demonstrated clearly and verified by hand. 
The same queries and logic would scale directly to a larger, real-world dataset.

## Analysis 1: Customer Cohorts
What I Did:
Grouped customers by acquisition month (when they first purchased)
Tracked how many orders each cohort made
Calculated total revenue and average revenue per customer

**Key Findings**

- The May 2025 cohort had the highest lifetime value at $539.96, while the Septmber 2025 cohort had the lowest at $29.98

## Analysis 2: Churn Rate
What I Did:
Defined "churn" = no purchase in last 90 days
Categorized customers into: Active, At Risk, Churned, Never Purchased
Calculated average metrics for each segment

**Key Findings**

- 91.67% of customers are churned (no purchase in 90+ days), while 8.33% of the customer is at risk

## Analysis 3: Lifetime Value (LTV) Segmentation
What I Did:
Ranked customers by total revenue (LTV)
Divided into 4 quartiles: VIP (top 25%), High Value, Medium, Low

**Key Findings**

- The top 25% of customers (VIP tier) generate 55.5% of total revenue ($1,289.86 from just 3 customers)
- Revenue is heavily concentrated at the top: VIP + High Value tiers together account for over 85% of total revenue
- The bottom 25% of customers contribute just 5% of revenue ($114.96)

## Analysis 4: Cohort Retention Curve
What I Did:
Tracked each cohort (acquisition month) over 6+ months
Calculated what % stayed active month by month
Showed retention rate decline over time

**Key Findings**

- The May 2025 cohort retained 100% of customers through month 6 — a rare example of strong repeat buying behavior
- Most other cohorts drop to 0% retention by month 3, indicating a "one-and-done" purchase pattern across the majority of customers

## Analysis 5: Product Affinity (Cross-Sell)
What I Did:
Found products frequently bought together
Identified which product combinations sell best
Found bundling opportunities

**Key Findings**

- Wireless Headphones + USB-C Cable is the strongest product pairing, purchased together 3 times
- Wireless Headphones + Phone Case followed as the second most common pairing

## Analysis 6: Customer Risk Segments
What I Did:
Segmented customers into actionable groups
VIP Nurture, At Risk, Growing, Churned, Low Priority
Each segment got a specific action plan

**Key Findings**

- 2 customers fall into the "VIP - Nurture" segment ($404 avg LTV) and should be prioritized for loyalty rewards
- 1 high-value customer is "At Risk" ($539 avg LTV, inactive 5+ months) — a strong candidate for a win-back campaign
- 5 customers are "Churned - Low Priority" ($75 avg LTV), representing low-cost, low-return re-engagement targets

  _**Note: This analysis uses a small sample dataset for demonstration purposes. Insights illustrate the analytical approach and would scale with a larger customer base.**_
