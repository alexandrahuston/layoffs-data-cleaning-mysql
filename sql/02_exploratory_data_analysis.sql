
-- =====================================================
-- GLOBAL LAYOFFS EXPLORATORY DATA ANALYSIS
-- Tool: MySQL
-- =====================================================


-- STEP 1: INITIAL DATA EXPLORATION

SELECT *
FROM layoffs_staging2;


-- STEP 2: OVERALL LAYOFF STATISTICS

SELECT
    MAX(total_laid_off),
    MAX(percentage_laid_off)
FROM layoffs_staging2;


-- Companies that laid off 100% of their workforce
-- Ordered by funds raised

SELECT *
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY funds_raised_millions DESC;


-- Companies with the biggest total layoffs

SELECT
    company,
    SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;


-- STEP 3: TIME-BASED ANALYSIS

-- Earliest and latest dates in the dataset

SELECT
    MIN(`date`),
    MAX(`date`)
FROM layoffs_staging2;


-- Total layoffs by year
-- Possible relationship to the COVID-19 pandemic era

SELECT
    YEAR(`date`),
    SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY YEAR(`date`)
ORDER BY 1 DESC;


-- STEP 4: INDUSTRY, COUNTRY, AND COMPANY STAGE ANALYSIS

-- Total layoffs by industry

SELECT
    industry,
    SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY industry
ORDER BY 2 DESC;


-- Total layoffs by country
-- United States had the largest amount

SELECT
    country,
    SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY country
ORDER BY 2 DESC;


-- Total layoffs by year

SELECT
    YEAR(`date`),
    SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY YEAR(`date`)
ORDER BY 1 DESC;


-- Total layoffs by company stage

SELECT
    stage,
    SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY stage
ORDER BY 2 DESC;


-- Exploring percentage of workforce laid off by company
-- Percentage is not as useful for comparison as total layoffs

SELECT
    company,
    SUM(percentage_laid_off)
FROM layoffs_staging2
GROUP BY company
ORDER BY 2 DESC;


-- STEP 5: ROLLING TOTAL LAYOFFS

-- Total layoffs by month across all years

SELECT
    SUBSTRING(`date`, 6, 2) AS `MONTH`,
    SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY `MONTH`;


-- Total layoffs by month and year

SELECT
    SUBSTRING(`date`, 1, 7) AS `MONTH`,
    SUM(total_laid_off)
FROM layoffs_staging2
WHERE `date` IS NOT NULL
GROUP BY `MONTH`
ORDER BY 1 ASC;


-- Rolling total layoffs over time using a CTE

WITH Rolling_Total AS
(
    SELECT
        SUBSTRING(`date`, 1, 7) AS `MONTH`,
        SUM(total_laid_off) AS total_off
    FROM layoffs_staging2
    WHERE `date` IS NOT NULL
    GROUP BY `MONTH`
    ORDER BY 1 ASC
)

SELECT
    `MONTH`,
    total_off,
    SUM(total_off) OVER(ORDER BY `MONTH`) AS rolling_total
FROM Rolling_Total;


-- STEP 6: COMPANY RANKINGS BY YEAR

-- Total layoffs by company and year

SELECT
    company,
    YEAR(`date`),
    SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY company, YEAR(`date`)
ORDER BY 3 DESC;


-- Rank companies by total layoffs for each year
-- Display the top 5 companies for each year

WITH Company_Year (company, years, total_laid_off) AS
(
    SELECT
        company,
        YEAR(`date`),
        SUM(total_laid_off)
    FROM layoffs_staging2
    GROUP BY company, YEAR(`date`)
),

Company_Year_Rank AS
(
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY years
            ORDER BY total_laid_off DESC
        ) AS Ranking
    FROM Company_Year
    WHERE years IS NOT NULL
)

SELECT *
FROM Company_Year_Rank
WHERE Ranking <= 5;
