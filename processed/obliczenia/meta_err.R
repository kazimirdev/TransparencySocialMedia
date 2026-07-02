df <- read.csv("merged.csv",
               stringsAsFactors = FALSE)

# META
meta_err <- df[!is.na(df$Meta_TotalRequests) & !is.na(df$Meta_RequestsSomeData), ]
meta_err$N <- as.numeric(meta_err$Meta_TotalRequests)
meta_err$k <- as.numeric(meta_err$Meta_RequestsSomeData)

meta_err$p <- meta_err$k / meta_err$N  # proporcja 0..1
meta_err$SE_pct    <- 100 * sqrt(meta_err$p * (1 - meta_err$p) / meta_err$N)
meta_err$MOE95_pct <- 1.96 * meta_err$SE_pct   # ± p.p.

summary(meta_err$MOE95_pct)
quantile(meta_err$MOE95_pct, c(.5,.75,.9,.95,.99), na.rm=TRUE)

write.csv(meta_err[, c("Country","Meta_TotalRequests","Meta_RequestsSomeData","Meta_CompliancePct","MOE95_pct")],
          "meta_moe95_by_country.csv", row.names=FALSE)

