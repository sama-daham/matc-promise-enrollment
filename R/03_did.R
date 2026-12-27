# Difference-in-differences for the class of 2016, plus a permutation test
library(dplyr)
library(readr)
library(ggplot2)

comparison <- c("Racine Unified", "Kenosha", "Madison Metropolitan",
                "Green Bay Area Public")

# 2017 on is left out: comparison districts got their own programs
panel <- read_csv("data/clean/panel.csv", show_col_types = FALSE) |>
  filter(GROUP_BY_VALUE == "All Students", class_of <= 2016)

# --- 1. DiD regression --------------------------------------------------
# promise = 1 only for Milwaukee's class of 2016.
# factor(DISTRICT_NAME): absorbs permanent differences between districts
# factor(class_of): absorbs changes shared by every district that year
did_data <- panel |>
  filter(DISTRICT_NAME %in% c("Milwaukee", comparison)) |>
  mutate(promise = as.numeric(DISTRICT_NAME == "Milwaukee" & class_of == 2016))

run_did <- function(outcome, data = did_data) {
  model <- lm(reformulate(c("promise", "factor(DISTRICT_NAME)",
                            "factor(class_of)"), outcome),
              data = data, weights = grads)
  unname(round(coef(model)["promise"], 1))
}

results <- tibble(
  outcome = c("Public two-year", "Four-year", "Any college"),
  did_points = c(run_did("two_rate"), run_did("four_rate"), run_did("any_rate"))
)
print(results)

# --- 2. Permutation test ------------------------------------------------
# Is Milwaukee's jump unusual next to every other sizable district?
# Milwaukee-area counties are dropped, since MATC's district covers some of them
near_matc <- c("Milwaukee", "Ozaukee", "Washington", "Waukesha")

counties <- read_csv("data/raw/hs_completion_certified_2014-15.csv",
                     col_types = cols(.default = "c"), trim_ws = TRUE,
                     locale = locale(encoding = "latin1")) |>
  distinct(DISTRICT_CODE, COUNTY)

jumps <- panel |>
  left_join(counties, by = "DISTRICT_CODE") |>
  filter(DISTRICT_NAME == "Milwaukee" | !COUNTY %in% near_matc) |>
  group_by(DISTRICT_CODE, DISTRICT_NAME) |>
  filter(n() == 6, min(grads) >= 200) |>
  summarise(jump = two_rate[class_of == 2016] - mean(two_rate[class_of < 2016]),
            jump_four = four_rate[class_of == 2016] - mean(four_rate[class_of < 2016]),
            jump_any = any_rate[class_of == 2016] - mean(any_rate[class_of < 2016]),
            .groups = "drop") |>
  arrange(desc(jump))

# p-value: share of districts with a change at least as big as Milwaukee's
is_mke <- jumps$DISTRICT_NAME == "Milwaukee"
p_value <- function(x) round(mean(abs(x) >= abs(x[is_mke])), 2)

cat("Districts compared:", nrow(jumps), "\n")
cat("Milwaukee's rank (two-year):", sum(jumps$jump >= jumps$jump[is_mke]), "\n")
results$p_value <- c(p_value(jumps$jump), p_value(jumps$jump_four),
                     p_value(jumps$jump_any))
print(results)
print(head(jumps, 5))

chart <- ggplot(jumps, aes(jump, fill = DISTRICT_NAME == "Milwaukee")) +
  geom_histogram(binwidth = 1, boundary = 0, color = "white") +
  scale_fill_manual(values = c("#94A3B8", "#C2410C"),
                    labels = c("Other districts", "Milwaukee")) +
  scale_y_continuous(breaks = seq(0, 12, 3)) +
  labs(title = "How unusual was Milwaukee's jump?",
       subtitle = "Class of 2016 vs. 2011-2015 average, public two-year enrollment",
       x = "Change (percentage points)", y = "Number of districts", fill = NULL,
       caption = "Districts with 200+ graduates a year.\nSource: Wisconsin DPI (WISEdash).") +
  theme_minimal(base_size = 12) +
  theme(legend.position = "top", panel.grid.minor = element_blank())

print(chart)
ggsave("output/chart2_permutation.png", chart, width = 7, height = 4.5, bg = "white")

# --- 3. Robustness: drop one comparison district at a time --------------
drop_one <- sapply(comparison, function(d)
  run_did("two_rate", filter(did_data, DISTRICT_NAME != d)))
print(drop_one)