# Dataset Information

## Source

This project uses the Global Layoffs dataset from Alex The Analyst's MySQL YouTube Series.

**Original Dataset:** [layoffs.csv](https://github.com/AlexTheAnalyst/MySQL-YouTube-Series/blob/main/layoffs.csv)

The dataset contains information about company layoffs, including:

- Company
- Location
- Industry
- Total employees laid off
- Percentage of employees laid off
- Date
- Company stage
- Country
- Funds raised (millions)

## Using the Dataset

The original CSV was imported into MySQL as a table named `layoffs`.

The data cleaning process was performed on staging tables (`layoffs_staging` and `layoffs_staging2`) to preserve the original imported data.

To reproduce the project:

1. Download the original `layoffs.csv` file from the source link above.
2. Import the CSV into MySQL Workbench.
3. Name the imported table `layoffs`.
4. Run the queries in `sql/01_data_cleaning.sql`.

**Note:** The original dataset is maintained by its source repository. This project contains my SQL queries and documentation, rather than a separate copy of the CSV.
