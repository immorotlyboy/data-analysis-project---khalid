-- ============================================
-- ADVANCED SQL QUERIES
-- Demonstrates: Window Functions, CTEs, Complex Aggregations
-- ============================================

-- 1. Rolling 20-Day Moving Average
WITH price_with_ma AS (
    SELECT
        date,
        ticker,
        close,
        ROUND(AVG(close) OVER (
            PARTITION BY ticker ORDER BY date
            ROWS BETWEEN 19 PRECEDING AND CURRENT ROW
        ), 2) AS ma_20_day,
        ROUND(AVG(close) OVER (
            PARTITION BY ticker ORDER BY date
            ROWS BETWEEN 49 PRECEDING AND CURRENT ROW
        ), 2) AS ma_50_day
    FROM stock_prices
    WHERE close IS NOT NULL
)
SELECT * FROM price_with_ma
WHERE ma_50_day IS NOT NULL
ORDER BY ticker, date;

-- 2. Volatility (Standard Deviation of Returns) Per Stock Using CTE
WITH daily_returns AS (
    SELECT
        date,
        ticker,
        close,
        ROUND(((close - LAG(close) OVER (PARTITION BY ticker ORDER BY date))
            / LAG(close) OVER (PARTITION BY ticker ORDER BY date)) * 100, 4) AS daily_return
    FROM stock_prices
    WHERE close IS NOT NULL
),
volatility AS (
    SELECT
        ticker,
        ROUND(AVG(daily_return), 4) AS avg_daily_return,
        ROUND(AVG(daily_return * daily_return) - AVG(daily_return) * AVG(daily_return), 4) AS variance,
        ROUND(SQRT(AVG(daily_return * daily_return) - AVG(daily_return) * AVG(daily_return)), 4) AS daily_volatility,
        ROUND(SQRT(AVG(daily_return * daily_return) - AVG(daily_return) * AVG(daily_return)) * SQRT(252), 4) AS annualized_volatility
    FROM daily_returns
    WHERE daily_return IS NOT NULL
    GROUP BY ticker
)
SELECT * FROM volatility
ORDER BY annualized_volatility DESC;

-- 3. Year-over-Year Revenue Growth
WITH yearly_revenue AS (
    SELECT
        ticker,
        strftime('%Y', report_date) AS year,
        SUM(revenue) AS annual_revenue
    FROM financials
    GROUP BY ticker, year
),
yoy_growth AS (
    SELECT
        ticker,
        year,
        ROUND(annual_revenue / 1e9, 2) AS revenue_billions,
        LAG(ROUND(annual_revenue / 1e9, 2)) OVER (PARTITION BY ticker ORDER BY year) AS prev_year_revenue,
        ROUND(
            ((annual_revenue - LAG(annual_revenue) OVER (PARTITION BY ticker ORDER BY year))
            / LAG(annual_revenue) OVER (PARTITION BY ticker ORDER BY year)) * 100, 2
        ) AS yoy_growth_pct
    FROM yearly_revenue
)
SELECT * FROM yoy_growth
ORDER BY ticker, year;

-- 4. Rank Stocks by Maximum Drawdown
WITH price_series AS (
    SELECT
        date,
        ticker,
        close,
        MAX(close) OVER (PARTITION BY ticker ORDER BY date) AS running_max
    FROM stock_prices
    WHERE close IS NOT NULL
),
drawdowns AS (
    SELECT
        date,
        ticker,
        close,
        running_max,
        ROUND(((close - running_max) / running_max) * 100, 2) AS drawdown_pct
    FROM price_series
),
max_drawdown AS (
    SELECT
        ticker,
        MIN(drawdown_pct) AS max_drawdown_pct,
        MAX(drawdown_pct) AS max_drawup_pct
    FROM drawdowns
    GROUP BY ticker
)
SELECT
    ticker,
    max_drawdown_pct,
    max_drawup_pct,
    RANK() OVER (ORDER BY max_drawdown_pct ASC) AS risk_rank
FROM max_drawdown
ORDER BY risk_rank;

-- 5. Correlation Matrix Preparation (Pairs)
WITH returns AS (
    SELECT
        date,
        ticker,
        ROUND(((close - LAG(close) OVER (PARTITION BY ticker ORDER BY date))
            / LAG(close) OVER (PARTITION BY ticker ORDER BY date)) * 100, 4) AS daily_return
    FROM stock_prices
    WHERE close IS NOT NULL
)
SELECT
    a.ticker AS ticker_a,
    b.ticker AS ticker_b,
    COUNT(*) AS overlapping_days,
    ROUND(AVG(a.daily_return * b.daily_return)
        - AVG(a.daily_return) * AVG(b.daily_return), 6) AS covariance,
    ROUND(
        (AVG(a.daily_return * b.daily_return) - AVG(a.daily_return) * AVG(b.daily_return))
        / (SQRT(AVG(a.daily_return * a.daily_return) - AVG(a.daily_return) * AVG(a.daily_return))
           * SQRT(AVG(b.daily_return * b.daily_return) - AVG(b.daily_return) * AVG(b.daily_return))),
    4) AS correlation
FROM returns a
INNER JOIN returns b ON a.date = b.date AND a.ticker < b.ticker
GROUP BY a.ticker, b.ticker
HAVING overlapping_days > 100
ORDER BY correlation DESC;

-- 6. Best and Worst Trading Days Per Stock
WITH ranked_days AS (
    SELECT
        date,
        ticker,
        open,
        close,
        ROUND(((close - open) / open) * 100, 2) AS intraday_return_pct,
        volume,
        RANK() OVER (PARTITION BY ticker ORDER BY ((close - open) / open) * 100 DESC) AS best_rank,
        RANK() OVER (PARTITION BY ticker ORDER BY ((close - open) / open) * 100 ASC) AS worst_rank
    FROM stock_prices
    WHERE close IS NOT NULL AND open IS NOT NULL
)
SELECT * FROM ranked_days
WHERE best_rank <= 3 OR worst_rank <= 3
ORDER BY ticker, best_rank;

-- 7. Financial Health Scorecard
WITH latest_financials AS (
    SELECT
        ticker,
        report_date,
        revenue,
        net_income,
        total_assets,
        total_liabilities,
        shareholders_equity,
        ROW_NUMBER() OVER (PARTITION BY ticker ORDER BY report_date DESC) AS rn
    FROM financials
)
SELECT
    ticker,
    ROUND(revenue / 1e9, 2) AS revenue_b,
    ROUND(net_income / 1e9, 2) AS net_income_b,
    ROUND((net_income / revenue) * 100, 1) AS profit_margin_pct,
    ROUND(total_assets / total_liabilities, 2) AS current_ratio,
    ROUND((shareholders_equity / total_assets) * 100, 1) AS equity_pct,
    CASE
        WHEN (net_income / revenue) > 0.20 AND (shareholders_equity / total_assets) > 0.5 THEN 'Strong'
        WHEN (net_income / revenue) > 0.10 THEN 'Healthy'
        WHEN (net_income / revenue) > 0 THEN 'Moderate'
        ELSE 'At Risk'
    END AS health_score
FROM latest_financials
WHERE rn = 1
ORDER BY profit_margin_pct DESC;
