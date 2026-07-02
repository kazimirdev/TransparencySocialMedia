df <- read.csv("merged.csv", stringsAsFactors = FALSE)

# helpers
spearman_row <- function(d, x, y, label){
  d <- d[!is.na(d[[x]]) & !is.na(d[[y]]), ]
  ct <- cor.test(d[[x]], d[[y]], method="spearman")
  data.frame(
    block = label,
    n = nrow(d),
    rho = unname(ct$estimate),
    p = ct$p.value
  )
}

lm_row <- function(d, y, x1, x2, label){
  d <- d[!is.na(d[[y]]) & !is.na(d[[x1]]) & !is.na(d[[x2]]), ]
  m <- lm(d[[y]] ~ d[[x1]] + d[[x2]])
  s <- summary(m)
  data.frame(
    block = label,
    n = nrow(d),
    beta_lnReq = unname(coef(m)[2]),
    p_lnReq = s$coefficients[2,4],
    beta_freedom = unname(coef(m)[3]),
    p_freedom = s$coefficients[3,4],
    r2 = s$r.squared
  )
}

# --- META
meta <- df[!is.na(df$FreedomScore) & !is.na(df$Meta_TotalRequests) & !is.na(df$Meta_CompliancePct), ]
meta$Meta_CompliancePct <- as.numeric(meta$Meta_CompliancePct)
meta$ln_Req <- log(as.numeric(meta$Meta_TotalRequests) + 1)

# --- GOOGLE
google <- df[!is.na(df$FreedomScore) & !is.na(df$Google_TotalRequests) & !is.na(df$Google_EstCompliancePct), ]
google$Google_EstCompliancePct <- as.numeric(google$Google_EstCompliancePct)
google$ln_Req <- log(as.numeric(google$Google_TotalRequests) + 1)

# --- TIKTOK
tt <- df[!is.na(df$FreedomScore) & !is.na(df$TikTok_Total_requests), ]
tt$ln_Req <- log(as.numeric(tt$TikTok_Total_requests) + 1)
tt$TikTok_LegalPct <- as.numeric(tt$TikTok_Percentage_of_legal_requests_where_some_data_was_disclosed)
tt$TikTok_EmergPct <- as.numeric(tt$TikTok_Percentage_of_emergency_requests_where_some_data_was_disclosed)

tt_legal <- tt[!is.na(tt$TikTok_LegalPct), ]
tt_emerg <- tt[!is.na(tt$TikTok_EmergPct), ]

# --- Build summary tables
corr_table <- rbind(
  spearman_row(meta,   "FreedomScore", "Meta_CompliancePct", "META: Freedom ~ Compliance%"),
  spearman_row(meta,   "FreedomScore", "ln_Req",             "META: Freedom ~ ln(Requests)"),
  
  spearman_row(google, "FreedomScore", "Google_EstCompliancePct", "GOOGLE: Freedom ~ Compliance%"),
  spearman_row(google, "FreedomScore", "ln_Req",                 "GOOGLE: Freedom ~ ln(Requests)"),
  
  spearman_row(tt_legal, "FreedomScore", "TikTok_LegalPct", "TIKTOK(legal): Freedom ~ Compliance%"),
  spearman_row(tt_legal, "FreedomScore", "ln_Req",          "TIKTOK(legal): Freedom ~ ln(Requests)"),
  
  spearman_row(tt_emerg, "FreedomScore", "TikTok_EmergPct", "TIKTOK(emerg): Freedom ~ Compliance%"),
  spearman_row(tt_emerg, "FreedomScore", "ln_Req",          "TIKTOK(emerg): Freedom ~ ln(Requests)")
)

reg_table <- rbind(
  lm_row(meta,   "Meta_CompliancePct",     "ln_Req", "FreedomScore", "META: Compliance% ~ ln(Requests) + Freedom"),
  lm_row(google, "Google_EstCompliancePct","ln_Req", "FreedomScore", "GOOGLE: Compliance% ~ ln(Requests) + Freedom"),
  lm_row(tt_legal,"TikTok_LegalPct",       "ln_Req", "FreedomScore", "TIKTOK(legal): Compliance% ~ ln(Requests) + Freedom"),
  lm_row(tt_emerg,"TikTok_EmergPct",       "ln_Req", "FreedomScore", "TIKTOK(emerg): Compliance% ~ ln(Requests) + Freedom")
)

# print + save
print(corr_table)
print(reg_table)

write.csv(corr_table, "summary_correlations.csv", row.names = FALSE)
write.csv(reg_table,  "summary_regressions.csv",  row.names = FALSE)

