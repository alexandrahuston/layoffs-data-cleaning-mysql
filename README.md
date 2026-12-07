# Global Layoffs Data Cleaning | MySQL

## Project Overview

This project focuses on cleaning a dataset containing company layoffs using MySQL. The dataset includes information such as company names, industries, locations, layoff counts, percentages, dates, funding, and company stages.

I followed along with Alex The Analyst's MySQL data cleaning project and used the exercise to practice applying SQL techniques to a real-world dataset.

The goal was to identify duplicate records, correct inconsistencies, investigate missing information, and prepare a cleaner dataset for further analysis.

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

## SQL Concepts Practiced

| SQL Concept | Application |
|---|---|
| Window Functions | Identifying duplicate records with `ROW_NUMBER()` |
| CTEs | Organizing intermediate query results |
| Joins | Filling missing industry values |
| String Functions | Cleaning and standardizing text |
| Pattern Matching | Finding inconsistent values with `LIKE` |
| UPDATE | Correcting existing records |
| NULL Handling | Investigating and handling missing values |
| Date Functions | Converting text dates into proper date values |
| ALTER TABLE | Modifying column data types and removing temporary columns |

## Project Files

- `sql/01_data_cleaning.sql` – SQL queries used throughout the cleaning process.
- `data/README.md` – Dataset source and import information.

## Next Steps

This project is the first part of a larger SQL analysis exercise.

The next phase will use the cleaned dataset to perform exploratory data analysis (EDA), looking for patterns and trends in company layoffs across industries, countries, and time periods.

## What I Learned

This project helped me understand that data cleaning involves more than just removing duplicates and fixing formatting. It also requires investigating the data, deciding which values can be corrected, and recognizing when missing information should be left alone rather than making assumptions.

It was also my first opportunity to work through a complete data cleaning process in MySQL, from creating staging tables to preparing a dataset for analysis.
