df <- read.csv("merged.csv",
               stringsAsFactors = FALSE)
names(df)[grepl("Meta|TikTok|Requests|Produced|Legal|Emergency|Accounts", names(df))]
