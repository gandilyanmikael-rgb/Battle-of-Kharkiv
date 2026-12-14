# 01_collect_airwars.R
# Airwars incidents, Battle of Kharkiv ("Russian Military in Ukraine")
#   Step 1: JSON feed behind Airwars' interactive map -> incident list, dates, coordinates, grading, killed
#   Step 2: scrape each incident page -> strike type, cause, injured, assessment text
# Only URLs without "?" are requested (airwars.org/robots.txt disallows "?" URLs).

library(tidyverse)
library(rvest)
library(xml2)
library(jsonlite)

# ---- Step 1: incident list from the JSON feed -------------------------------
feed <- fromJSON("https://airwars.org/data/conflicts/russian-military-in-ukraine")
incidents <- as_tibble(feed$incidents) %>%
  select(-body_of_water_slug) %>%
  mutate(date = ymd(date))

# ---- Step 2: scrape each incident page --------------------------------------
scrape_incident <- function(permalink) {
  Sys.sleep(2)  # be polite
  page <- read_html(paste0("https://airwars.org", permalink))

  # "Key Information" table: one row per label/value pair
  rows <- page %>%
    html_element("#key-information") %>%
    html_elements(xpath = "./div[@class='text-sm']/div")

  tibble(
    label = rows %>% html_element(xpath = "./div[1]") %>% html_text2(),
    value = rows %>% xml_find_first("./div[2]//text()[normalize-space()]") %>% xml_text(trim = TRUE)
  ) %>%
    pivot_wider(names_from = label, values_from = value) %>%
    select(-any_of(c("Incident Status", "Country", "Civilian Harm Reported", "Civilian Harm Status"))) %>%
    mutate(permalink  = permalink,
           assessment = page %>% html_element("#assessment article") %>% html_text2())
}

permalinks <- incidents$permalink   # quick test first: head(incidents$permalink, 5)
pages <- map_dfr(permalinks, possibly(scrape_incident, NULL)) %>%
  rename_with(~ str_replace_all(str_to_lower(.x), "[^a-z]+", "_"))

# ---- Combine and save -------------------------------------------------------
airwars <- left_join(incidents, pages, by = "permalink")

nrow(airwars)                  # CHECK: 201
sum(is.na(airwars$assessment)) # CHECK: pages that failed to scrape
glimpse(airwars)

dir.create("data", showWarnings = FALSE)
write_csv(airwars, "data/airwars_incidents.csv")

# ---- ACLED: Kharkiv oblast during the battle --------------------------------
# Downloaded from the ACLED Data Export Tool on YYYY-MM-DD (Ukraine, Feb 24 – May 13, 2022)
acled <- read_csv("data/ukraineacled.csv") %>%
  filter(admin1 == "Kharkiv") %>%
  select(event_id_cnty, event_date, event_type, sub_event_type, civilian_targeting,
         admin2, location, latitude, longitude, geo_precision, fatalities, notes)

nrow(acled)   # CHECK: 982
write_csv(acled, "data/acled_kharkiv.csv")
