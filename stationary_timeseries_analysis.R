library(readxl)
library(tseries)
library(forecast)
library(urca)
library(ggplot2)
library(ggfortify)
library(seastests)
library(lmtest)

# Import Data

data <- read_excel("C:/Users/himan/Downloads/production_timeseries.xlsx", sheet = 1)
Production <- ts(data[[2]], start = c(2018, 1), frequency = 12)

plot(Production, main = "Original Series", 
     type = "l", col = "blue", lwd = 2, ylab = "y_t", xlab = "Time")

# Unit Root and Stationarity Test

adf_original <- adf.test(Production, alternative = "stationary", k = 0)
print(paste("ADF p-value:", round(adf_original$p.value, 5)))

pp_original <- PP.test(Production)
print(paste("PP p-value:", round(pp_original$p.value, 5)))

kpss_original <- kpss.test(Production)
print(paste("KPSS p-value:", round(kpss_original$p.value, 5)))

# ZA Structural Break Test

A.Z <- ur.za(Production, model = "intercept", lag = 1)
summary(A.Z)
plot(A.Z)

# Differencing

d_Production <- diff(Production, differences = 1)
plot(d_Production, main = "First Differenced Production Series", 
     type = "l", col = "red", lwd = 2, 
     ylab = "Delta_y_t", xlab = "Time")

adf_diff <- adf.test(d_Production, alternative = "stationary", k = 0)
print(paste("ADF(diff) p-value:", round(adf_diff$p.value, 5)))

pp_diff <- PP.test(d_Production)
print(paste("PP(diff) p-value:", round(pp_diff$p.value, 5)))

kpss_diff <- kpss.test(d_Production)
print(paste("KPSS(diff) p-value:", round(kpss_diff$p.value, 5)))

# Seasonality 

ggseasonplot(Production, year.labels = TRUE, 
             main = "Seasonal Plot")

is_seasonal <- isSeasonal(Production)
print(paste("Seasonality detected:", is_seasonal))

seasonal_diffs_needed <- nsdiffs(Production)
print(paste("Seasonal differences required:", seasonal_diffs_needed))

if (seasonal_diffs_needed > 0) {
  s_diff_Production <- diff(Production, lag = frequency(Production))
  plot(s_diff_Production, main = "Seasonally Differenced Production", 
       type = "l", col = "purple", lwd = 2,
       ylab = "Seasonal Diff Production", xlab = "Year")
}

# ACF and PACF Analysis

series_for_modeling <- if (seasonal_diffs_needed > 0) s_diff_Production else d_Production

acf(series_for_modeling, main = "ACF of Production Series", lag.max = 40)

pacf(series_for_modeling, main = "PACF of Production Series", lag.max = 40)

# Identification of lags
acf_vals <- acf(series_for_modeling, plot = FALSE)$acf[-1]
pacf_vals <- pacf(series_for_modeling, plot = FALSE)$acf
critical_value <- 1.96 / sqrt(length(series_for_modeling))

p_candidates <- unique(c(1, which(abs(pacf_vals) > critical_value)))
q_candidates <- unique(c(1, which(abs(acf_vals) > critical_value)))

print(paste("Candidate AR orders (p):", paste(p_candidates, collapse = ", ")))
print(paste("Candidate MA orders (q):", paste(q_candidates, collapse = ", ")))

# Model Selection

model_results <- data.frame(Model = character(), 
                            AIC = numeric(), 
                            BIC = numeric(), 
                            stringsAsFactors = FALSE)
fitted_models_list <- list()
S <- frequency(Production)
D <- seasonal_diffs_needed

for (p in p_candidates) {
  for (q in q_candidates) {
    model_label <- paste0("ARIMA(", p, ",1,", q, ")(1,", D, ",1)[", S, "]")
    fitted_model <- try(Arima(Production, order = c(p, 1, q), 
                              seasonal = c(1, D, 1)), silent = TRUE)
    
    if (!inherits(fitted_model, "try-error")) {
      model_results <- rbind(model_results,
                             data.frame(Model = model_label,
                                        AIC = AIC(fitted_model),
                                        BIC = BIC(fitted_model),
                                        stringsAsFactors = FALSE))
      fitted_models_list[[model_label]] <- fitted_model
    }
  }
}

print(model_results)

auto_model <- auto.arima(Production, seasonal = TRUE, trace = TRUE, 
                         stepwise = FALSE, approximation = FALSE)
summary(auto_model)

cat("\n Auto ARIMA Selected Model:", 
    paste0("ARIMA(", auto_model$arma[1], ",", auto_model$arma[6], ",", auto_model$arma[2], 
           ")(", auto_model$arma[3], ",", auto_model$arma[7], ",", auto_model$arma[4], ")[", 
           auto_model$arma[5], "]"),
    "| AIC:", round(AIC(auto_model), 2),
    "| BIC:", round(BIC(auto_model), 2), "\n")
best_model_info <- model_results[which.min(model_results$BIC), ]
print(paste(" Best model:", best_model_info$Model,
            "| AIC:", round(best_model_info$AIC, 2),
            "| BIC:", round(best_model_info$BIC, 2)))

# DIAGNOSTIC CHECKING

final_model <- fitted_models_list[[best_model_info$Model]]
print(coeftest(final_model))

residuals_final <- final_model$residuals

# ACF and PACF of residuals
acf(residuals_final, main = "ACF of Residuals", lag.max = 40)
pacf(residuals_final, main = "PACF of Residuals", lag.max = 40)

# Ljung-Box test
ljung_box <- Box.test(residuals_final, lag = 20, type = "Ljung-Box")
print(paste("Ljung-Box p-value (lag=20):", round(ljung_box$p.value, 5)))

# QQ plot
qqnorm(residuals_final, main = "Q-Q Plot")
qqline(residuals_final, col = "red", lwd = 2)

# Plot residuals over time
plot(residuals_final, main = "Residuals Over Time", 
     type = "l", col = "darkred", ylab = "Residuals", xlab = "Time")
abline(h = 0, col = "blue", lty = 2)

# Forecasting

forecast_horizon <- 12
production_forecast <- forecast(final_model, h = forecast_horizon)

# Extracting the forecast values
point_forecasts <- production_forecast$mean
lower_95 <- production_forecast$lower[, 2]
upper_95 <- production_forecast$upper[, 2]

# Results
forecast_table <- data.frame(
  Month = 1:12,
  Forecast = round(point_forecasts, 2),
  Lower_95 = round(lower_95, 2),
  Upper_95 = round(upper_95, 2)
)
print(forecast_table)

# Plot of the forecast
plot(production_forecast, main = "Production Forecast",
     ylab = "Production", xlab = "Time", lwd = 2)

# Alternative point forecast plot
plot(1:12, point_forecasts, 
     main = "12-Month Point Forecast", 
     type = "b", col = "blue", pch = 16, lwd = 2,
     xlab = "Month", ylab = "Forecast")
grid()







