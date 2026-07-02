df <- read.csv("merged.csv",
               stringsAsFactors = FALSE)

# TikTok subset (есть свобода + total requests)
tt <- df[!is.na(df$FreedomScore) & !is.na(df$TikTok_Total_requests), ]

# numeric + log
tt$TikTok_Total_requests <- as.numeric(tt$TikTok_Total_requests)
tt$ln_TikTokReq <- log(tt$TikTok_Total_requests + 1)

# compliance (%): legal + emergency (если есть)
tt$TikTok_LegalPct <- as.numeric(tt$TikTok_Percentage_of_legal_requests_where_some_data_was_disclosed)
tt$TikTok_EmergPct <- as.numeric(tt$TikTok_Percentage_of_emergency_requests_where_some_data_was_disclosed)

# оставим строки, где проценты есть (по отдельности)
tt_legal <- tt[!is.na(tt$TikTok_LegalPct), ]
tt_emerg <- tt[!is.na(tt$TikTok_EmergPct), ]

# --- Spearman correlations
cor.test(tt_legal$FreedomScore, tt_legal$TikTok_LegalPct, method="spearman")
cor.test(tt_legal$FreedomScore, tt_legal$ln_TikTokReq,  method="spearman")
cor.test(tt_legal$ln_TikTokReq,  tt_legal$TikTok_LegalPct, method="spearman")

cor.test(tt_emerg$FreedomScore, tt_emerg$TikTok_EmergPct, method="spearman")
cor.test(tt_emerg$FreedomScore, tt_emerg$ln_TikTokReq,  method="spearman")
cor.test(tt_emerg$ln_TikTokReq,  tt_emerg$TikTok_EmergPct, method="spearman")

# --- Regression (dependency)
m_tt_legal <- lm(TikTok_LegalPct ~ ln_TikTokReq + FreedomScore, data=tt_legal)
summary(m_tt_legal)

m_tt_emerg <- lm(TikTok_EmergPct ~ ln_TikTokReq + FreedomScore, data=tt_emerg)
summary(m_tt_emerg)

# --- t-test by freedom groups (<=60 vs >60)
tt_legal$FH_group <- ifelse(tt_legal$FreedomScore <= 60, "low", "high")
t.test(TikTok_LegalPct ~ FH_group, data=tt_legal)

tt_emerg$FH_group <- ifelse(tt_emerg$FreedomScore <= 60, "low", "high")
t.test(TikTok_EmergPct ~ FH_group, data=tt_emerg)
