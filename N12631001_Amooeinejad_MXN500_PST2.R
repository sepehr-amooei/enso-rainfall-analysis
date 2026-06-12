library(tidyverse)

# Q1.1:

# fetching both datasets

total_seasonal_rainfall <- read_csv("total_seasonal_rainfall (1).csv")  %>% 
  select(id, name, Year, Season, total_seas_prcp)
seasonal_soi_data <- read_csv("seasonal_soi_data (1).csv") %>% 
  select(Season, Year, SeasonalSOI, Phase)

# joining them together 

total_seasonal_rainfall <- left_join(
  total_seasonal_rainfall,
  seasonal_soi_data,
  by = c("Season", "Year")
)

head(total_seasonal_rainfall, 3)

# Q1.2:

# set the seasons on Southern Hemisphere calendar order
total_seasonal_rainfall$Season <- factor(
  total_seasonal_rainfall$Season,
  levels = c("Summer", "Autumn", "Winter", "Spring")
)

# set the phases from the lowest to highest based on SOI
total_seasonal_rainfall$Phase <- factor(
  total_seasonal_rainfall$Phase,
  levels = c("ElNino", "Neutral", "LaNina")
)

levels(total_seasonal_rainfall$Season)
levels(total_seasonal_rainfall$Phase)

# Q2.1:

ggplot(data = total_seasonal_rainfall,
       aes(x = SeasonalSOI, y = total_seas_prcp)) + # seeting the x and y axis
  geom_point() +
  geom_smooth(method = "lm", formula = y ~ 1, # creates a flat line with the value being mean of y
              colour = "red", se = TRUE) + # se = TRUE adds a grey confidence band around it.
  geom_smooth(method = "lm", formula = y ~ x, # predicts y based on SOI 
              colour = "blue", se = TRUE) +# se = TRUE adds a grey confidence band around it.
  facet_wrap(~ Season) + # group them based on seasons 
  labs(
    title = "Total Seasonal Precipitation vs Mean Seasonal SOI",
    x = "Mean Seasonal SOI",
    y = "Total Seasonal Precipitation (mm)"
  ) +
  theme_bw()

# Q3.2:
# for writing the parameter values I need to fit the summer data to the simple 
# linear regression model using lm
summer_data = total_seasonal_rainfall %>%
  filter(Season == "Summer")


lm_summer <- lm(data = summer_data,
                total_seas_prcp ~ SeasonalSOI
                )

summary(lm_summer)

# Q3.3:
# getting the confidence interval
confint(lm_summer, level = 0.95)

# Q3.4:
# calculating how much variability the model explains

library(broom)
glance(lm_summer)$r.squared


# Q3.5:
lm_summer_fort <- fortify(lm_summer) # extracts fitted values and standardised residuals 
# Residuals vs Fitted 
ggplot(data = lm_summer_fort, aes(x = .fitted, y = .resid)) +
  geom_point() +
  geom_smooth(method = "loess", se = FALSE, colour = "blue") +
  # adds a loess smoother which is a curved line following the residuals mean
  geom_hline(yintercept = 0, linetype = "dashed") +
  # adds a horizental line with y = 0 residuals should be scattered around this line
  labs(title = "Residuals vs Fitted",
       x = "Fitted values",
       y = "Residuals") +
  theme_bw()


# Q-Q plot
ggplot(data = lm_summer_fort, aes(sample = .stdresid)) + # use standard residual
  stat_qq() +
  # Plots the quantiles of standardised residuals against the theoretical
  # quantiles of a standard normal distribution.
  geom_abline(intercept = 0, slope = 1) + # refrencne line
  coord_equal() + # Makes both axes the same scale 
  labs(title = "Normal Q-Q Plot",
       x = "Theoretical quantiles",
       y = "Standardised residuals") +
  theme_bw()

# Q3.6:
summary(lm_summer)


# Q4.1 # fit data to a quadratic model
lm_summer_quad <- lm(data = summer_data,
                     total_seas_prcp ~ poly(SeasonalSOI, 2, raw = T)) # put both SOI and SOI^2 as explanatory variables

summary(lm_summer_quad)


# Q4.3
anova(lm_summer, lm_summer_quad) # using F test to compare both models 


# Q4.4
new_soi <- data.frame(SeasonalSOI = c(-25, 25)) 

predict(object = lm_summer_quad, # use the quadratic model to predict for SOI = -25 and 25
        newdata = new_soi,
        interval = "prediction",
        level = 0.95)# it gives a 95% prediction interval for a single future observation


range(summer_data$SeasonalSOI, na.rm = TRUE) # shows the observed SOI range


# Q5.1
aov_summer <- aov(total_seas_prcp ~ Phase, data = summer_data)
# fits a one way ANOVE but this time we are looking at phase which is categorical variable
# and answers does it differ across these levels or not
summary(aov_summer)

# Q5.2
# This gives you the mean, standard deviation and sample size for each ENSO phase group
group_means <- tapply(summer_data$total_seas_prcp, summer_data$Phase, mean)
group_sds   <- tapply(summer_data$total_seas_prcp, summer_data$Phase, sd)
group_ns    <- tapply(summer_data$total_seas_prcp, summer_data$Phase, length)

print(round(group_means, 2))
print(round(group_sds, 2))
print(group_ns)

# Extracting the residuals and fitted values from the ANOVA model
residual_vals <- residuals(aov_summer)
fitted_vals   <- fitted(aov_summer)
# Plots the Q-Q plot of residuals
qqnorm(residual_vals, main = "ANOVA residuals: normal Q-Q plot")
qqline(residual_vals, col = "red", lwd = 2)
# Plots residuals against fitted values

plot(fitted_vals, residual_vals,
     xlab = "Fitted values",
     ylab = "Residuals",
     main = "Residual plot")
abline(h = 0, lty = 2, col = "red", lwd = 2)


# Calculating the ratio of the largest to smallest group SD.
sd_ratio <- max(group_sds) / min(group_sds)
cat("Largest SD / smallest SD =", round(sd_ratio, 3), "\n")

# Bartlett's test for equal variances
bartlett.test(total_seas_prcp ~ Phase, data = summer_data)

# Q5.3

TukeyHSD(aov_summer)


# Q5.4
lm_phase <- lm(data = summer_data, # fitting to the lm() with Phase as a categorical explanatory variable
               total_seas_prcp ~ Phase)

summary(lm_phase)


# Q6.1

phase_counts <- table(summer_data$Phase) # counts how many summers fall into the each phase in the dataset
print(phase_counts)

chisq_result <- chisq.test(phase_counts) # Performs a chi-square goodness-of-fit test.
print(chisq_result)

chisq_result$expected # showes the expected counts (1/3 for each)

