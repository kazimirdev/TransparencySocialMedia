df <- read.csv("merged.csv",
               stringsAsFactors = FALSE)

g_err <- df[!is.na(df$Google_TotalRequests) & !is.na(df$Google_EstRequestsSomeData), ]

g_err$N <- as.numeric(g_err$Google_TotalRequests)
g_err$k <- as.numeric(g_err$Google_EstRequestsSomeData)

g_err$p <- g_err$k / g_err$N

g_err$SE_pct    <- 100 * sqrt(g_err$p * (1 - g_err$p) / g_err$N)
g_err$MOE95_pct <- 1.96 * g_err$SE_pct   # ± punktów procentowych

summary(g_err$MOE95_pct)
quantile(g_err$MOE95_pct, c(.5,.75,.9,.95,.99), na.rm=TRUE)

write.csv(
  g_err[, c("Country","Google_TotalRequests","Google_EstRequestsSomeData","Google_EstCompliancePct","MOE95_pct")],
  "google_moe95_by_country.csv",
  row.names = FALSE
)

