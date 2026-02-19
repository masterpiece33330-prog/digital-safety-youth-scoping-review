# ============================================================
# Frequency Analysis for Scoping Review
# Digital Safety Interventions for Vulnerable Youth (2018-2024)
# ============================================================

library(tidyverse)
library(janitor)
library(ggplot2)
library(scales)

# --- Load Data ---
extraction <- read_csv("data/extraction/data_extraction.csv")
screening <- read_csv("data/screening/screening_decisions.csv")
prisma <- read_csv("data/prisma_flow/prisma_scr_flow_data.csv")

# --- Table 1: Study Characteristics ---
# Year distribution
year_dist <- extraction %>%
  count(year, name = "n_studies") %>%
  mutate(pct = round(n_studies / sum(n_studies) * 100, 1))

# Country distribution
country_dist <- extraction %>%
  count(country, income_level, name = "n_studies") %>%
  arrange(desc(n_studies))

# Population subtype
pop_dist <- extraction %>%
  count(population_subtype, name = "n_studies") %>%
  mutate(pct = round(n_studies / sum(n_studies) * 100, 1)) %>%
  arrange(desc(n_studies))

# Study design
design_dist <- extraction %>%
  count(study_design, name = "n_studies") %>%
  mutate(pct = round(n_studies / sum(n_studies) * 100, 1)) %>%
  arrange(desc(n_studies))

# --- Table 2: Intervention Function Distribution ---
function_dist <- extraction %>%
  count(intervention_function, name = "n_studies") %>%
  mutate(pct = round(n_studies / sum(n_studies) * 100, 1)) %>%
  arrange(desc(n_studies))

# --- Table 3: Technology Type Distribution ---
tech_dist <- extraction %>%
  count(tech_type_primary, name = "n_studies") %>%
  mutate(pct = round(n_studies / sum(n_studies) * 100, 1)) %>%
  arrange(desc(n_studies))

# --- Table 4: Deployment Status ---
deploy_dist <- extraction %>%
  count(deployment_status, name = "n_studies") %>%
  mutate(
    deployment_status = factor(deployment_status,
      levels = c("CONCEPTUAL", "PROTOTYPE", "PILOT", "DEPLOYED", "SCALED")),
    pct = round(n_studies / sum(n_studies) * 100, 1)
  ) %>%
  arrange(deployment_status)

# --- Figure 2: Technology Trends Over Time ---
tech_trends <- extraction %>%
  count(year, tech_type_primary) %>%
  complete(year, tech_type_primary, fill = list(n = 0))

fig2 <- ggplot(tech_trends, aes(x = year, y = n, fill = tech_type_primary)) +
  geom_area(alpha = 0.8) +
  scale_fill_brewer(palette = "Set2") +
  labs(
    title = "Technology Type Distribution Over Time (2018-2024)",
    x = "Publication Year",
    y = "Number of Studies",
    fill = "Technology Type"
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")

ggsave("figures/figure2_tech_trends.tiff", fig2,
       width = 10, height = 6, dpi = 300, compression = "lzw")

# --- CAGR Calculation for AI/ML ---
ai_2018 <- extraction %>% filter(tech_type_primary == "AI_ML", year == 2018) %>% nrow()
ai_2024 <- extraction %>% filter(tech_type_primary == "AI_ML", year == 2024) %>% nrow()
cagr_ai <- ((ai_2024 / max(ai_2018, 1))^(1/6) - 1) * 100
cat(sprintf("AI/ML CAGR (2018-2024): %.1f%%\n", cagr_ai))

# --- Inter-rater Reliability ---
# Cohen's kappa calculation
library(irr)
screening_complete <- screening %>%
  filter(!is.na(reviewer1_decision), !is.na(reviewer2_decision))

kappa_title <- kappa2(screening_complete %>%
  select(reviewer1_decision, reviewer2_decision))
cat(sprintf("Cohen's kappa (title/abstract): %.2f\n", kappa_title$value))

# --- Export Summary Tables ---
write_csv(year_dist, "supplementary/table_year_distribution.csv")
write_csv(function_dist, "supplementary/table_intervention_function.csv")
write_csv(tech_dist, "supplementary/table_technology_type.csv")
write_csv(deploy_dist, "supplementary/table_deployment_status.csv")
write_csv(country_dist, "supplementary/table_country_distribution.csv")

cat("\nAll frequency tables exported to supplementary/ directory.\n")
cat("Figure 2 saved to figures/ directory.\n")
