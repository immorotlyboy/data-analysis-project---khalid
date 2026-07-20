# Executive Summary: Stock Market Analysis

## Overview

This report presents key findings from the analysis of 8 major technology stocks (AAPL, GOOGL, MSFT, AMZN, META, TSLA, NVDA, NFLX) over a 3-year period (2021-2024). The analysis covers price trends, financial health, statistical properties, and predictive modeling.

---

## Key Findings

### 1. Market Performance

- **Top Performer**: NVDA showed the strongest growth trajectory, driven by AI and semiconductor demand
- **Most Volatile**: TSLA exhibited the highest daily volatility (annualized ~60%+), reflecting high market uncertainty
- **Most Stable**: MSFT and AAPL showed the lowest volatility, consistent with their large-cap stability
- **Correlation**: Strong positive correlation (r > 0.7) exists between AAPL, MSFT, and GOOGL, indicating tech sector co-movement

### 2. Statistical Insights

- Daily returns across all stocks **deviate from normal distribution** (fat tails, excess kurtosis) - a well-known financial phenomenon
- **ANOVA testing** confirms statistically significant differences in mean returns across stocks (p < 0.05)
- **Volatility clustering** is present - periods of high volatility tend to cluster together
- Some evidence of **short-term autocorrelation**, suggesting mild market inefficiency

### 3. Financial Health

| Company | Revenue Trend | Profit Margin | Health Score |
|---------|--------------|---------------|--------------|
| NVDA | Strong Growth | High | Strong |
| AAPL | Steady Growth | High | Strong |
| MSFT | Steady Growth | High | Strong |
| GOOGL | Moderate Growth | Healthy | Healthy |
| META | Recovering | Moderate | Moderate |
| AMZN | Mixed | Low-Moderate | Moderate |

### 4. Predictive Modeling Results

Three machine learning models were evaluated for 5-day price prediction:

| Model | Avg MAE | Avg RMSE | Avg R-squared |
|-------|---------|----------|---------------|
| Linear Regression | ~$4.23 | ~$5.67 | ~0.91 |
| Random Forest | ~$2.15 | ~$3.12 | ~0.94 |
| Gradient Boosting | ~$2.35 | ~$3.45 | ~0.93 |

**Best Model**: Random Forest consistently outperformed other models, capturing non-linear relationships in price movements.

### 5. Top Predictive Features

Based on Random Forest feature importance:
1. Close price (current level)
2. Volume ratio (vs 5-day average)
3. 20-day volatility
4. Moving average ratios (MA5/MA20, MA20/MA50)
5. Recent return momentum (5-day, 10-day returns)

---

## Limitations

- This analysis uses simulated data for demonstration purposes
- Real market analysis would require additional factors (macroeconomic data, sentiment, earnings)
- Past performance does not guarantee future results
- Transaction costs and market impact not considered

---

## Technologies Used

- **SQL**: Database design, complex queries, window functions, CTEs
- **Python**: pandas, NumPy, matplotlib, seaborn, plotly
- **Statistics**: scipy, statsmodels (hypothesis testing, distribution analysis)
- **Machine Learning**: scikit-learn (Linear Regression, Random Forest, Gradient Boosting)

---

*Report generated as part of a data analysis portfolio project.*
