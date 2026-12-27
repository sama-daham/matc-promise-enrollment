# Chart 1: Milwaukee vs. comparison districts, share of on-time graduates
# going straight to an in-state public two-year college
library(dplyr)
library(readr)
library(ggplot2)

panel <- read_csv("data/clean/panel.csv", show_col_types = FALSE)

# No free-tuition program for the class of 2016 or earlier
comparison <- c("Racine Unified", "Kenosha", "Madison Metropolitan",
                "Green Bay Area Public")

trends <- panel |>
  filter(GROUP_BY_VALUE == "All Students",
         DISTRICT_NAME %in% c("Milwaukee", comparison)) |>
  mutate(group = if_else(DISTRICT_NAME == "Milwaukee",
                         "Milwaukee", "Comparison districts")) |>
  group_by(group, class_of) |>
  summarise(two_rate = 100 * sum(two_year) / sum(grads), .groups = "drop")

print(trends, n = Inf)

chart <- ggplot(trends, aes(class_of, two_rate, color = group)) +
  geom_vline(xintercept = 2015.5, linetype = "dashed", color = "grey50") +
  annotate("text", x = 2015.4, y = 19, label = "MATC Promise starts",
           hjust = 1, color = "grey30", size = 3.5) +
  geom_line(linewidth = 1) +
  geom_point(size = 2.5) +
  scale_color_manual(values = c("Milwaukee" = "#C2410C",
                                "Comparison districts" = "#475569")) +
  scale_x_continuous(breaks = 2011:2019) +
  scale_y_continuous(limits = c(0, 20), labels = \(x) paste0(x, "%")) +
  labs(title = "Graduates going straight to a public two-year college",
       subtitle = "Share of on-time high school graduates",
       x = "High school class of", y = NULL, color = NULL,
       caption = paste("Comparison: Racine, Kenosha, Madison, Green Bay.",
                       "Source: Wisconsin DPI (WISEdash).")) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "top", panel.grid.minor = element_blank())

print(chart)
ggsave("output/chart1_trends.png", chart, width = 7, height = 4.5, bg = "white")
