df <- read.csv("merged.csv",
               stringsAsFactors = FALSE)

ttL <- df[!is.na(df$TikTok_Legal_requests) &
          !is.na(df$TikTok_Percentage_of_legal_requests_where_some_data_was_disclosed), ]
ttL$N <- as.numeric(ttL$TikTok_Legal_requests)
ttL$p <- as.numeric(ttL$TikTok_Percentage_of_legal_requests_where_some_data_was_disclosed) / 100

ttL$SE_pct    <- 100 * sqrt(ttL$p * (1 - ttL$p) / ttL$N)
ttL$MOE95_pct <- 1.96 * ttL$SE_pct

summary(ttL$MOE95_pct)
quantile(ttL$MOE95_pct, c(.5,.75,.9,.95,.99), na.rm=TRUE)

ttE <- df[!is.na(df$TikTok_Emergency_requests) &
          !is.na(df$TikTok_Percentage_of_emergency_requests_where_some_data_was_disclosed), ]
ttE$N <- as.numeric(ttE$TikTok_Emergency_requests)
ttE$p <- as.numeric(ttE$TikTok_Percentage_of_emergency_requests_where_some_data_was_disclosed) / 100

ttE$SE_pct    <- 100 * sqrt(ttE$p * (1 - ttE$p) / ttE$N)
ttE$MOE95_pct <- 1.96 * ttE$SE_pct

summary(ttE$MOE95_pct)
quantile(ttE$MOE95_pct, c(.5,.75,.9,.95,.99), na.rm=TRUE)

write.csv(ttL[, c("Country","TikTok_Legal_requests",
                  "TikTok_Percentage_of_legal_requests_where_some_data_was_disclosed","MOE95_pct")],
          "tiktok_legal_moe95_by_country.csv", row.names=FALSE)

write.csv(ttE[, c("Country","TikTok_Emergency_requests",
                  "TikTok_Percentage_of_emergency_requests_where_some_data_was_disclosed","MOE95_pct")],
          "tiktok_emergency_moe95_by_country.csv", row.names=FALSE)

