# Civilian Harm in the 2022 Battle of Kharkiv

SURVMETH 727 Final Project · Mikael Gandilyan · December 2026

This project asks how the timing, location, and nature of civilian harm changed across the stages of the 2022 Battle of Kharkiv. It combines civilian-harm incidents scraped from [Airwars](https://airwars.org) with fighting events from the [Armed Conflict Location & Event Data project (ACLED)](https://acleddata.com), and uses weekly comparisons, maps, and k-means clustering in R.

## Files

| File | Description |
|---|---|
| `final_report.Rmd` | R Markdown file that produces the paper |
| `final_report.pdf` | The knitted paper |
| `01_collect_airwars.R` | Scrapes the Airwars incidents and filters the ACLED events |

## Data

**The data files are not included in this repository.** Airwars and ACLED each own the records they publish. ACLED's terms of use restrict redistribution of its data, and Airwars' incident records include its own written assessments. To respect both organizations, this repository shares the code to collect and prepare the data instead of the data itself.

Both datasets can be recreated by following the steps below. The R Markdown file expects them in a `data/` folder:

```
data/
├── airwars_incidents.csv   # created by 01_collect_airwars.R
└── acled_kharkiv.csv       # created by 01_collect_airwars.R from the ACLED download
```

## How to reproduce

### 1. Set up

Clone or download this repository, open it in RStudio, and create an empty folder called `data` in the project folder. Install the required packages:

```r
install.packages(c("tidyverse", "rvest", "xml2", "jsonlite", "sf",
                   "geodata", "cluster", "knitr", "rmarkdown", "tinytex"))
tinytex::install_tinytex()   # only needed once, to knit to PDF
```

### 2. Download the ACLED events

1. Create a free account at [acleddata.com](https://acleddata.com) and log in to myACLED.
2. Open the **Export Tool**.
3. Set the filters:
   - **Country:** Ukraine
   - **Start date:** 2022-02-24
   - **End date:** 2022-05-13
   - Leave all event types selected.
4. Export the data as a CSV file.
5. Rename the file to `ukraineacled.csv` and save it in the `data/` folder.

### 3. Run the collection script

Run `01_collect_airwars.R`. It:

1. Reads the list of Russian military incidents in Ukraine from the data feed behind Airwars' public map.
2. Visits each incident page and scrapes its details, pausing two seconds between pages and following the site's `robots.txt` rules. This takes several minutes.
3. Saves the result as `data/airwars_incidents.csv`.
4. Filters `data/ukraineacled.csv` to Kharkiv oblast and saves it as `data/acled_kharkiv.csv`.

### 4. Knit the report

Open `final_report.Rmd` and click **Knit**. Region boundaries from [GADM](https://gadm.org) are downloaded automatically the first time it runs.

## Notes

- Airwars and ACLED both update their records over time, so a new download may differ slightly from the data used in the paper (201 Airwars incidents and 590 ACLED battle and bombardment events).
- Credit for the original incident records belongs to Airwars and ACLED. Please cite them as listed in the paper's references, including Raleigh, Kishi, and Linke (2023) for ACLED.
