df <- read.csv("merged.csv",
               stringsAsFactors = FALSE)

# Google subset
google <- df[!is.na(df$FreedomScore) & !is.na(df$Google_EstCompliancePct) & !is.na(df$Google_TotalRequests), ]

google$Google_EstCompliancePct <- as.numeric(google$Google_EstCompliancePct)
google$ln_GoogleReq <- log(as.numeric(google$Google_TotalRequests) + 1)

cor.test(google$FreedomScore, google$Google_EstCompliancePct, method="spearman")
cor.test(google$FreedomScore, google$ln_GoogleReq, method="spearman")
cor.test(google$ln_GoogleReq, google$Google_EstCompliancePct, method="spearman")

# Regression/dependency
m_g <- lm(Google_EstCompliancePct ~ ln_GoogleReq + FreedomScore, data=google)
summary(m_g)

# Student-test
google$FH_group <- ifelse(google$FreedomScore <= 60, "low", "high")
t.test(Google_EstCompliancePct ~ FH_group, data=google)

# Sensitivity ±5 p.p.
cor.test(google$FreedomScore, google$Google_EstCompliancePct + 5, method="spearman")
cor.test(google$FreedomScore, google$Google_EstCompliancePct - 5, method="spearman")

m_g_plus  <- lm((Google_EstCompliancePct + 5) ~ ln_GoogleReq + FreedomScore, data=google)
m_g_minus <- lm((Google_EstCompliancePct - 5) ~ ln_GoogleReq + FreedomScore, data=google)

summary(m_g_plus)$coefficients
summary(m_g_minus)$coefficients

