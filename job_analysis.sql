/*
================================================================================
 PROJECT:   Data Analyst Job Market Analysis
 DATABASE:  PostgreSQL
 TOOLS:     SQL (joins, CTEs, aggregation, filtering)
--------------------------------------------------------------------------------
 OBJECTIVE
 Analyse real job-posting data to answer five questions for aspiring
 Data Analysts:
   1. What are the top-paying remote Data Analyst jobs?
   2. What skills do those top-paying jobs require?
   3. Which skills are most in demand?
   4. Which skills are associated with the highest salaries?
   5. Which skills are optimal to learn (high demand AND high salary)?

 CONTENTS
   Part 1 - Database schema (tables, keys, indexes)
   Part 2 - Data loading
   Part 3 - Analysis queries (Q1 to Q5)
================================================================================
*/


/*
================================================================================
 PART 1: DATABASE SCHEMA
 Star-schema style design: one fact table (job postings) linked to
 dimension tables (companies, skills) through a bridge table.
================================================================================
*/

-- Companies that publish job postings
CREATE TABLE company_dim
(
    company_id  INT PRIMARY KEY,
    name        TEXT,
    link        TEXT,
    link_google TEXT,
    thumbnail   TEXT
);

-- Catalogue of skills (e.g. SQL, Python, Tableau) and their category
CREATE TABLE skills_dim
(
    skill_id INT PRIMARY KEY,
    skills   TEXT,
    type     TEXT
);

-- Fact table: one row per job posting
CREATE TABLE job_postings_fact
(
    job_id                INT PRIMARY KEY,
    company_id            INT,
    job_title_short       VARCHAR(255),
    job_title             TEXT,
    job_location          TEXT,
    job_via               TEXT,
    job_schedule_type     TEXT,
    job_work_from_home    BOOLEAN,
    search_location       TEXT,
    job_posted_date       TIMESTAMP,
    job_no_degree_mention BOOLEAN,
    job_health_insurance  BOOLEAN,
    job_country           TEXT,
    salary_rate           TEXT,
    salary_year_avg       NUMERIC,
    salary_hour_avg       NUMERIC,
    FOREIGN KEY (company_id) REFERENCES company_dim (company_id)
);

-- Bridge table: resolves the many-to-many link between jobs and skills
CREATE TABLE skills_job_dim
(
    job_id   INT,
    skill_id INT,
    PRIMARY KEY (job_id, skill_id),
    FOREIGN KEY (job_id)   REFERENCES job_postings_fact (job_id),
    FOREIGN KEY (skill_id) REFERENCES skills_dim (skill_id)
);

-- Table ownership
ALTER TABLE company_dim       OWNER TO postgres;
ALTER TABLE skills_dim        OWNER TO postgres;
ALTER TABLE job_postings_fact OWNER TO postgres;
ALTER TABLE skills_job_dim    OWNER TO postgres;

-- Indexes on foreign-key columns to speed up joins
CREATE INDEX idx_company_id ON job_postings_fact (company_id);
CREATE INDEX idx_skill_id   ON skills_job_dim (skill_id);
CREATE INDEX idx_job_id     ON skills_job_dim (job_id);


/*
================================================================================
 PART 2: DATA LOADING
 Load order matters: parent tables first, then tables with foreign keys.
 NOTE: replace <path_to_csv_folder> with the local folder holding the CSV files.
================================================================================
*/

COPY company_dim
FROM '<path_to_csv_folder>/company_dim.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

COPY skills_dim
FROM '<path_to_csv_folder>/skills_dim.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

COPY job_postings_fact
FROM '<path_to_csv_folder>/job_postings_fact.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

COPY skills_job_dim
FROM '<path_to_csv_folder>/skills_job_dim.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');


/*
================================================================================
 PART 3: ANALYSIS QUERIES
================================================================================
*/


/*
--------------------------------------------------------------------------------
 Q1. What are the top-paying Data Analyst jobs?
 - Top 10 highest-paying remote Data Analyst roles ('Anywhere' = fully remote)
 - Only postings with a stated salary (NULLs removed)
 - Includes company name
 Why: Highlights the best-paid opportunities and location flexibility.
--------------------------------------------------------------------------------
*/
SELECT
    j.job_id,
    j.job_title,
    c.name AS company_name,
    j.job_location,
    j.job_schedule_type,
    j.salary_year_avg,
    j.job_posted_date
FROM job_postings_fact AS j
LEFT JOIN company_dim AS c
    ON j.company_id = c.company_id
WHERE j.job_title_short = 'Data Analyst'
    AND j.job_location = 'Anywhere'
    AND j.salary_year_avg IS NOT NULL
ORDER BY j.salary_year_avg DESC
LIMIT 10;


/*
--------------------------------------------------------------------------------
 Q2. What skills are required for the top-paying Data Analyst jobs?
 - Reuses the Q1 result as a CTE
 - Joins to the skills tables to list each role's required skills
 Why: Shows which skills to develop to target top salaries.
--------------------------------------------------------------------------------
*/
WITH top_paying_jobs AS (
    SELECT
        j.job_id,
        j.job_title,
        c.name AS company_name,
        j.salary_year_avg
    FROM job_postings_fact AS j
    LEFT JOIN company_dim AS c
        ON j.company_id = c.company_id
    WHERE j.job_title_short = 'Data Analyst'
        AND j.job_location = 'Anywhere'
        AND j.salary_year_avg IS NOT NULL
    ORDER BY j.salary_year_avg DESC
    LIMIT 10
)
SELECT
    tp.*,
    sd.skills
FROM top_paying_jobs AS tp
INNER JOIN skills_job_dim AS sj
    ON tp.job_id = sj.job_id
INNER JOIN skills_dim AS sd
    ON sj.skill_id = sd.skill_id
ORDER BY tp.salary_year_avg DESC;


/*
--------------------------------------------------------------------------------
 Q3. What are the most in-demand skills for Data Analysts?
 - Counts how many remote Data Analyst postings mention each skill
 - Returns the top 5
 Why: Identifies the skills most valued by employers.
--------------------------------------------------------------------------------
*/
SELECT
    sd.skills,
    COUNT(sj.job_id) AS demand_count
FROM job_postings_fact AS j
INNER JOIN skills_job_dim AS sj
    ON j.job_id = sj.job_id
INNER JOIN skills_dim AS sd
    ON sj.skill_id = sd.skill_id
WHERE j.job_title_short = 'Data Analyst'
    AND j.job_work_from_home = TRUE
GROUP BY sd.skills
ORDER BY demand_count DESC
LIMIT 5;


/*
--------------------------------------------------------------------------------
 Q4. What are the top skills based on salary?
 - Average yearly salary associated with each skill
 - Remote Data Analyst roles with a stated salary
 - Returns the top 25
 Why: Reveals which skills are linked to the highest pay.
--------------------------------------------------------------------------------
*/
SELECT
    sd.skills,
    ROUND(AVG(j.salary_year_avg), 2) AS avg_salary
FROM job_postings_fact AS j
INNER JOIN skills_job_dim AS sj
    ON j.job_id = sj.job_id
INNER JOIN skills_dim AS sd
    ON sj.skill_id = sd.skill_id
WHERE j.job_title_short = 'Data Analyst'
    AND j.salary_year_avg IS NOT NULL
    AND j.job_work_from_home = TRUE
GROUP BY sd.skills
ORDER BY avg_salary DESC
LIMIT 25;


/*
--------------------------------------------------------------------------------
 Q5. What are the most optimal skills to learn?
     (high demand AND high salary)
 - Combines demand count and average salary per skill
 - Remote Data Analyst roles with a stated salary
 - HAVING filter removes skills with 10 or fewer postings, so averages
   are not skewed by tiny samples
 Why: Targets skills offering both job security and strong pay.
--------------------------------------------------------------------------------
*/
SELECT
    sd.skill_id,
    sd.skills,
    COUNT(sj.job_id)                 AS demand_count,
    ROUND(AVG(j.salary_year_avg), 0) AS avg_salary
FROM job_postings_fact AS j
INNER JOIN skills_job_dim AS sj
    ON j.job_id = sj.job_id
INNER JOIN skills_dim AS sd
    ON sj.skill_id = sd.skill_id
WHERE j.job_title_short = 'Data Analyst'
    AND j.salary_year_avg IS NOT NULL
    AND j.job_work_from_home = TRUE
GROUP BY sd.skill_id, sd.skills
HAVING COUNT(sj.job_id) > 10
ORDER BY avg_salary DESC,
         demand_count DESC
LIMIT 25;