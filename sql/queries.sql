-- ============================================
-- CORE ANALYTICAL SQL QUERIES
-- Demonstrates: JOINs, Aggregations, Subqueries, GROUP BY
-- ============================================

-- 1. Daily Returns for Each Stock
SELECT
    date,
    ticker,
    close,
    LAG(close) OVER (PARTITION BY ticker ORDER BY date) AS prev_close,
    ROUND(((close - LAG(close) OVER (PARTITION BY ticker ORDER BY date))
        / LAG(close) OVER (PARTITION BY ticker ORDER BY date)) * 100, 4) AS daily_return_pct
FROM stock_prices
WHERE close IS NOT NULL
ORDER BY ticker, date;

-- 2. Summary Statistics Per Stock
SELECT
    ticker,
    COUNT(*) AS trading_days,
    ROUND(MIN(close), 2) AS min_price,
    ROUND(MAX(close), 2) AS max_price,
    ROUND(AVG(close), 2) AS avg_price,
    ROUND(AVG(volume), 0) AS avg_volume,
    ROUND(MAX(close) - MIN(close), 2) AS price_range,
    ROUND(((MAX(close) - MIN(close)) / MIN(close)) * 100, 2) AS total_return_pct
FROM stock_prices
WHERE close IS NOT NULL
GROUP BY ticker
ORDER BY total_return_pct DESC;

-- 3. Monthly Average Close Price
SELECT
    strftime('%Y-%m', date) AS month,
    ticker,
    ROUND(AVG(close), 2) AS monthly_avg_close,
    ROUND(SUM(volume), 0) AS total_volume,
    COUNT(*) AS trading_days
FROM stock_prices
WHERE close IS NOT NULL
GROUP BY month, ticker
ORDER BY ticker, month;

-- 4. Top 10 Highest Volume Trading Days
SELECT
    date,
    ticker,
    volume,
    close,
    ROUND(volume * close, 2) AS dollar_volume
FROM stock_prices
WHERE volume IS NOT NULL AND close IS NOT NULL
ORDER BY volume DESC
LIMIT 10;

-- 5. Average Analyst Price Target vs Current Price
SELECT
    sp.ticker,
    ROUND(sp.close, 2) AS current_price,
    ROUND(AVG(ar.price_target), 2) AS avg_price_target,
    ROUND(((AVG(ar.price_target) - sp.close) / sp.close) * 100, 2) AS upside_pct
FROM stock_prices sp
INNER JOIN analyst_ratings ar ON sp.ticker = ar.ticker
WHERE sp.date = (SELECT MAX(date) FROM stock_prices WHERE ticker = sp.ticker)
GROUP BY sp.ticker
ORDER BY upside_pct DESC;

-- 6. Rating Distribution Per Stock
SELECT
    ticker,
    rating,
    COUNT(*) AS num_ratings,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY ticker), 1) AS pct_of_total
FROM analyst_ratings
GROUP BY ticker, rating
ORDER BY ticker, num_ratings DESC;

-- 7. Quarterly Financial Performance
SELECT
    f.ticker,
    f.report_date,
    ROUND(f.revenue / 1e9, 2) AS revenue_billions,
    ROUND(f.net_income / 1e9, 2) AS net_income_billions,
    ROUND((f.gross_profit / f.revenue) * 100, 1) AS gross_margin_pct,
    ROUND((f.net_income / f.revenue) * 100, 1) AS net_margin_pct,
    ROUND(f.total_assets / f.total_liabilities, 2) AS debt_to_asset_ratio
FROM financials f
ORDER BY f.ticker, f.report_date;

-- 8. Stock Performance vs Sector Average
SELECT
    sp.ticker,
    ROUND(AVG(((sp.close - sp.open) / sp.open) * 100), 4) AS avg_daily_change_pct,
    sector_avg.sector_avg_change_pct,
    ROUND(
        AVG(((sp.close - sp.open) / sp.open) * 100) - sector_avg.sector_avg_change_pct, 4
    ) AS vs_sector_avg
FROM stock_prices sp
CROSS JOIN (
    SELECT ROUND(AVG(((close - open) / open) * 100), 4) AS sector_avg_change_pct
    FROM stock_prices
    WHERE close IS NOT NULL AND open IS NOT NULL
) sector_avg
WHERE sp.close IS NOT NULL AND sp.open IS NOT NULL
GROUP BY sp.ticker;
