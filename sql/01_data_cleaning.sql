
-- =====================================================
-- GLOBAL LAYOFFS DATA CLEANING
-- Tool: MySQL
-- Dataset: Global Layoffs
-- =====================================================


-- Initial review of the original dataset

SELECT *
FROM layoffs;


-- Cleaning Process:
-- Step 1: Remove Duplicates
-- Step 2: Standardize the Data
-- Step 3: Handle NULL and Blank Values
-- Step 4: Remove Unnecessary Rows and Columns



-- =====================================================
-- STEP 0: CREATE STAGING TABLES
-- =====================================================

-- Create a duplicate of the original table to preserve
-- the raw data while performing the cleaning process.

CREATE TABLE layoffs_staging
LIKE layoffs;

SELECT *
FROM layoffs_staging;

-- Copy the original data into the staging table.

INSERT layoffs_staging
SELECT *
FROM layoffs;



-- =====================================================
-- STEP 1: REMOVE DUPLICATES
-- =====================================================

-- Initially identify potential duplicates using
-- company, industry, total layoffs, layoff percentage,
-- and date.

SELECT *,
    ROW_NUMBER() OVER(
        PARTITION BY
            company,
            industry,
            total_laid_off,
            percentage_laid_off,
            `date`
    ) AS row_num
FROM layoffs_staging;


-- Create a CTE to identify duplicate records.
-- Expanded the partition to include all available
-- columns so that only matching records are flagged.

WITH duplicate_cte AS
(
    SELECT *,
        ROW_NUMBER() OVER(
            PARTITION BY
                company,
                location,
                industry,
                total_laid_off,
                percentage_laid_off,
                `date`,
                stage,
                country,
                funds_raised_millions
        ) AS row_num
    FROM layoffs_staging
)

SELECT *
FROM duplicate_cte
WHERE row_num > 1;


-- Check records for Casper to investigate
-- potential duplicate entries.

SELECT *
FROM layoffs_staging
WHERE company = 'Casper';


-- Create a second staging table with an additional
-- row_num column to track duplicate records.

CREATE TABLE layoffs_staging2 (
    `company` TEXT,
    `location` TEXT,
    `industry` TEXT,
    `total_laid_off` INT DEFAULT NULL,
    `percentage_laid_off` TEXT,
    `date` TEXT,
    `stage` TEXT,
    `country` TEXT,
    `funds_raised_millions` INT DEFAULT NULL,
    `row_num` INT
) ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_0900_ai_ci;


SELECT *
FROM layoffs_staging2;


-- Insert records from the first staging table and
-- assign a row number to matching records.

INSERT layoffs_staging2
SELECT *,
    ROW_NUMBER() OVER(
        PARTITION BY
            company,
            location,
            industry,
            total_laid_off,
            percentage_laid_off,
            `date`,
            stage,
            country,
            funds_raised_millions
    ) AS row_num
FROM layoffs_staging;


-- Review records identified as duplicates.

SELECT *
FROM layoffs_staging2
WHERE row_num > 1;


-- Remove duplicate records, keeping the first occurrence.

DELETE
FROM layoffs_staging2
WHERE row_num > 1;



-- =====================================================
-- STEP 2: STANDARDIZE THE DATA
-- =====================================================

-- Review the staging table before standardizing values.

SELECT *
FROM layoffs_staging2;


-- Remove leading and trailing whitespace from company names.

SELECT company, TRIM(company)
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET company = TRIM(company);


-- Review distinct industry values to identify inconsistencies.

SELECT DISTINCT(industry)
FROM layoffs_staging2
ORDER BY 1;

-- Found inconsistent industry labels:
-- "Crypto" and "Crypto Currency".


-- Identify records containing Crypto industry variations.

SELECT *
FROM layoffs_staging2
WHERE industry LIKE 'Crypto%';


-- Standardize both variations to "Crypto".

UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';


-- Review distinct location values.

SELECT DISTINCT(location)
FROM layoffs_staging2
ORDER BY 1;


-- Review distinct country values.

SELECT DISTINCT country
FROM layoffs_staging2
ORDER BY 1;

-- Found inconsistent country formatting:
-- "United States" and "United States."


-- Identify records with United States variations.

SELECT *
FROM layoffs_staging2
WHERE country LIKE 'United States%'
ORDER BY 1;


-- Remove the trailing period from country names.

SELECT DISTINCT
    country,
    TRIM(TRAILING '.' FROM country)
FROM layoffs_staging2
ORDER BY 1;


UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';


-- Review the date column before converting its data type.

SELECT `date`
FROM layoffs_staging2;


-- Convert text dates into the proper DATE format.

SELECT
    `date`,
    STR_TO_DATE(`date`, '%m/%d/%Y')
FROM layoffs_staging2;


UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');


-- Change the column data type from TEXT to DATE.
-- This change is made on the staging table, not the raw table.

ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;



-- =====================================================
-- STEP 3: HANDLE NULL AND BLANK VALUES
-- =====================================================

-- Identify records where both layoff measurements
-- are missing.

SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
    AND percentage_laid_off IS NULL;


-- Identify missing or blank industry values.

SELECT *
FROM layoffs_staging2
WHERE industry IS NULL
    OR industry = '';


-- Review Airbnb records to see if another record
-- contains the missing industry information.

SELECT *
FROM layoffs_staging2
WHERE company = 'Airbnb';


-- Compare records from the same company and location
-- to see if a missing industry value can be recovered
-- from another record.

SELECT
    t1.industry,
    t2.industry
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
    ON t1.company = t2.company
    AND t1.location = t2.location
WHERE (t1.industry IS NULL OR t1.industry = '')
    AND t2.industry IS NOT NULL;


-- Convert blank industry values into NULL.
-- This makes missing values easier to identify and handle.

UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = '';


-- Populate missing industry values using another record
-- from the same company when an industry value exists.

UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
    ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
    AND t2.industry IS NOT NULL;


-- Review Bally records to investigate missing information.

SELECT *
FROM layoffs_staging2
WHERE company LIKE 'Bally%';


-- Remaining NULL values were retained because there
-- was insufficient information to reliably determine
-- missing layoff counts or percentages.



-- =====================================================
-- STEP 4: REMOVE UNNECESSARY ROWS AND COLUMNS
-- =====================================================

-- Identify records where both layoff measurements
-- are still missing.

SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
    AND percentage_laid_off IS NULL;


-- Remove records where neither total layoffs nor
-- percentage laid off is available.
-- These records cannot contribute to the layoff analysis.

DELETE
FROM layoffs_staging2
WHERE total_laid_off IS NULL
    AND percentage_laid_off IS NULL;


-- Review the cleaned dataset.

SELECT *
FROM layoffs_staging2;


-- Remove the temporary row_num column used for
-- identifying and removing duplicate records.

ALTER TABLE layoffs_staging2
DROP COLUMN row_num;



-- =====================================================
-- FINAL CLEANED DATASET
-- =====================================================

-- Review the final cleaned dataset.

SELECT *
FROM layoffs_staging2;


-- Data cleaning is not always a straightforward process.
-- It requires reviewing the data, identifying issues,
-- and determining the best way to handle them.
