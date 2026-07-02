df <- read.csv("merged.csv",
               stringsAsFactors = FALSE)

summary(df[["FreedomScore"]])

# Meta
meta <- df[!is.na(df[["FreedomScore"]]) &
             !is.na(df[["Meta_CompliancePct"]]) &
             !is.na(df[["Meta_TotalRequests"]]), ]

meta$ln_MetaReq <- log(meta$Meta_TotalRequests + 1)
meta$Meta_CompliancePct <- as.numeric(meta$Meta_CompliancePct)
meta$ln_MetaReq <- as.numeric(meta$ln_MetaReq)

cor.test(meta$FreedomScore, meta$Meta_CompliancePct, method="spearman")
cor.test(meta$FreedomScore, meta$ln_MetaReq, method="spearman")
cor.test(meta$ln_MetaReq, meta$Meta_CompliancePct, method="spearman")

str(meta$Meta_CompliancePct)
str(meta$ln_MetaReq)

m <- lm(Meta_CompliancePct ~ ln_MetaReq + FreedomScore, data=meta)
m_plus <- lm((Meta_CompliancePct + 5) ~ ln_MetaReq + FreedomScore, data=meta)
m_minus <- lm((Meta_CompliancePct - 5) ~ ln_MetaReq + FreedomScore, data=meta)
summary(m)
summary(m_plus)
summary(m_minus)

meta$FH_group <- ifelse(meta$FreedomScore <= 60, "low", "high")
t.test(Meta_CompliancePct ~ FH_group, data=meta)


