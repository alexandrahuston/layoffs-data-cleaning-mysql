# Global Layoffs Data Cleaning & Exploratory Analysis | MySQL

## Project Overview

This project focuses on cleaning and exploring a dataset containing company layoffs using MySQL. The dataset includes information such as company names, industries, locations, layoff counts, percentages, dates, funding, and company stages.

I followed along with Alex The Analyst's MySQL data cleaning and exploratory analysis projects and used the exercises to practice applying SQL techniques to a real-world dataset.

The project is divided into two phases:

1. **Data Cleaning:** Identifying duplicate records, correcting inconsistencies, investigating missing information, and preparing the dataset.
2. **Exploratory Data Analysis:** Using SQL queries to explore layoffs across companies, industries, countries, company stages, and time periods.

## Tools Used

- MySQL
- MySQL Workbench
- SQL

## Dataset

**Source:** [Alex The Analyst – MySQL YouTube Series](https://github.com/AlexTheAnalyst/MySQL-YouTube-Series/blob/main/layoffs.csv)

The dataset contains company layoff information across different industries, locations, and countries.

## Data Cleaning Process

I divided the cleaning process into four main steps.

### 1. Identifying and Removing Duplicates

- Created staging tables to preserve the original dataset.
- Used `ROW_NUMBER()` with `PARTITION BY` to identify potential duplicate records.
- Compared records across all available columns to distinguish actual duplicates from separate layoff events.
- Removed duplicate records using the row number assigned during the staging process.

### 2. Standardizing Data

- Used `TRIM()` to remove unwanted whitespace from company names.
- Standardized inconsistent industry labels, including variations of "Crypto".
- Corrected inconsistent country formatting, such as "United States" and "United States."
- Converted the date column from text to the `DATE` data type using `STR_TO_DATE()` and `ALTER TABLE`.

### 3. Investigating NULL and Blank Values

- Identified missing values in the industry, total layoffs, and percentage laid off columns.
- Converted blank industry values into `NULL` to make missing information easier to identify and handle.
- Used a self-join to find records where missing industry values could be populated using another record from the same company.
- Retained missing values when there wasn't enough information to reliably determine what the missing data should be.

### 4. Removing Unusable Records and Finalizing the Dataset

- Removed records where both `total_laid_off` and `percentage_laid_off` were NULL because neither layoff measure was available for analysis.
- Removed the temporary `row_num` column after duplicate removal.
- Reviewed the resulting dataset to verify the cleaning process.

## Exploratory Data Analysis (EDA)

After completing the data cleaning process, I used the cleaned dataset to explore layoff patterns and compare totals across different categories.

### 1. Overall Layoff Statistics

- Queried the maximum values for total layoffs and percentage laid off.
- Identified companies that laid off 100% of their workforce and ordered them by funds raised.
- Compared companies by their total number of layoffs.

### 2. Time-Based Analysis

- Identified the earliest and latest dates in the dataset.
- Compared total layoffs by year.
- Examined monthly layoffs, both by calendar month across all years and by individual year-month periods.

### 3. Industry, Country, and Company Stage Analysis

- Compared total layoffs across industries.
- Compared total layoffs across countries.
- Examined layoffs by company stage.
- Explored company layoff percentages as an additional comparison.

### 4. Rolling Total Layoffs

- Grouped layoffs by year and month.
- Used a CTE to organize monthly layoff totals.
- Applied `SUM()` as a window function to calculate a running total of layoffs over time.

### 5. Company Rankings by Year

- Grouped total layoffs by company and year.
- Used a CTE to organize the company-year totals.
- Applied `DENSE_RANK()` with `PARTITION BY` to rank companies within each year.
- Retrieved the top five ranked companies for each year.

## SQL Concepts Practiced

| SQL Concept | Application |
|---|---|
| Window Functions | Identifying duplicates with `ROW_NUMBER()`, calculating rolling totals, and ranking companies |
| CTEs | Organizing intermediate query results for cleaning and analysis |
| Joins | Investigating and filling missing industry values |
| String Functions | Cleaning and standardizing text |
| Pattern Matching | Finding inconsistent values with `LIKE` |
| Aggregate Functions | Calculating totals, minimums, and maximums |
| GROUP BY | Summarizing layoffs by company, year, industry, country, and stage |
| Date Functions | Converting text dates and extracting years |
| UPDATE | Correcting existing records |
| NULL Handling | Investigating and handling missing values |
| DENSE_RANK() | Ranking companies by yearly layoff totals |
| ALTER TABLE | Modifying column data types and removing temporary columns |

## Project Files

- `sql/01_data_cleaning.sql` – SQL queries used throughout the data cleaning process.
- `sql/02_exploratory_data_analysis.sql` – SQL queries used to explore the cleaned dataset.
- `data/README.md` – Dataset source and import information.

## What I Learned

This project helped me understand that data cleaning involves more than just removing duplicates and fixing formatting. It also requires investigating the data, deciding which values can be corrected, and recognizing when missing information should be left alone rather than making assumptions.

Through the exploratory analysis phase, I practiced using aggregate functions, grouping, CTEs, and window functions to investigate patterns in a dataset. I also gained experience organizing queries to calculate rolling totals and rank companies within individual years.

Overall, this project gave me practice working through two important stages of data analysis: preparing a dataset and then using SQL to explore the information it contains.
