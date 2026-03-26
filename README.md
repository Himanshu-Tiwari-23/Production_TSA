# Time Series Analysis of Production in India

This repository contains a time series analysis of India’s monthly production data from 2018 to 2025. The project applies statistical modeling to uncover trends, seasonality, and structural breaks, and generates forecasts for production levels. The analysis uses SARIMA models and is documented in an R script and a PDF report.

## Project Overview

- **Objective**: Analyze Indian production data to identify patterns, test for stationarity, and forecast future production using a seasonal ARIMA model.
- **Data**: Monthly production values (in US Dollars) from January 2018 to April 2024, sourced from [tradestat.commerce.gov.in](http://tradestat.commerce.gov.in).
- **Methods**:
  - Unit root tests (ADF, KPSS, PP) and Zivot‑Andrews test for structural breaks.
  - Seasonal differencing to achieve stationarity.
  - Model identification via ACF/PACF.
  - SARIMA model selection using AIC/BIC.
  - Diagnostic checks (residual analysis, Ljung‑Box test).
  - 12‑month ahead forecasting.
- **Key Findings**:
  - The original series had a structural break and required both regular and seasonal differencing.
  - The best model was ARIMA(2,1,1)(1,0,1)[12].
  - Forecasts for 2025 showed actual production exceeding predictions from March onward, likely due to supply chain stabilization and government initiatives (e.g., PLI schemes).

## Repository Contents

| File | Description |
|------|-------------|
| `stationary_timeseries_analysis.R` | R script that performs the entire analysis: data import, tests, differencing, model selection, diagnostics, and forecasting. |
| `time_series_project_himanshu_tiwari.pdf` | Comprehensive report with figures, tables, and interpretation of results. |

## Requirements

The R script requires the following packages (install via `install.packages()`):

- `readxl` – for reading Excel data
- `tseries` – for unit root tests
- `forecast` – for ARIMA/SARIMA modeling and forecasting
- `urca` – for Zivot‑Andrews test
- `ggplot2` – for plotting
- `ggfortify` – for enhanced plots
- `seastests` – for seasonality detection
- `lmtest` – for coefficient tests

## How to Run

1. **Clone the repository**:
   ```bash
   git clone https://github.com/yourusername/india-production-timeseries.git
   cd india-production-timeseries
