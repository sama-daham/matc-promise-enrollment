# Clean WISEdash files: one row per district, year and student group
library(dplyr)
library(readr)

# Read every file of one type as text (keeps codes like "0040"), trim spaces
read_all <- function(pattern) {
  files <- list.files("data/raw", pattern = pattern, full.names = TRUE)
  files <- files[!grepl("layout", files)]
  bind_rows(lapply(files, read_csv,
                   col_types = cols(.default = "c"), na = c("", "*"),
                   trim_ws = TRUE, locale = locale(encoding = "latin1"),
                   progress = FALSE))
}

groups <- c("All Students", "Econ Disadv", "Not Econ Disadv")

# Graduates: on-time (4-year) regular diplomas
grads <- read_all("^hs_completion") |>
  filter(SCHOOL_NAME == "[Districtwide]", GROUP_BY_VALUE %in% groups,
         TIMEFRAME == "4-Year rate",
         startsWith(COMPLETION_STATUS, "Completed - Regular")) |>
  group_by(SCHOOL_YEAR, DISTRICT_CODE, DISTRICT_NAME, GROUP_BY_VALUE) |>
  summarise(grads = sum(as.numeric(STUDENT_COUNT)), .groups = "drop")

# College-goers: students who enrolled the first fall after high school
college <- read_all("^postsecondary") |>
  filter(SCHOOL_NAME == "[Districtwide]", GROUP_BY_VALUE %in% groups,
         INITIAL_ENROLLMENT == "First Fall") |>
  mutate(n = as.numeric(STUDENT_COUNT),
         two_year = INSTITUTION_LOCATION == "In-State" &
           INSTITUTION_LEVEL == "2-Year" & INSTITUTION_TYPE == "Public") |>
  group_by(SCHOOL_YEAR, DISTRICT_CODE, GROUP_BY_VALUE) |>
  summarise(any_college = sum(n), two_year = sum(n[two_year]),
            four_year = sum(n[INSTITUTION_LEVEL == "4-Year"]),
            .groups = "drop")

# Join, compute rates, and blank out impossible values (over 100%)
panel <- grads |>
  inner_join(college, by = c("SCHOOL_YEAR", "DISTRICT_CODE", "GROUP_BY_VALUE")) |>
  mutate(class_of = as.numeric(substr(SCHOOL_YEAR, 1, 4)) + 1,
         bad = any_college > grads,
         any_rate  = if_else(bad, NA, 100 * any_college / grads),
         two_rate  = if_else(bad, NA, 100 * two_year / grads),
         four_rate = if_else(bad, NA, 100 * four_year / grads))

write_csv(panel, "data/clean/panel.csv")