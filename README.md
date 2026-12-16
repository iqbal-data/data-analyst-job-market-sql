# 📊 Data Analyst Job Market Analysis (PostgreSQL)

## Introduction
Choosing which skills to learn is one of the biggest decisions for an aspiring Data Analyst. This project analyses real job-posting data with **PostgreSQL** to find out which remote roles pay the most, which skills employers ask for, and which skills give the best return on learning time.

It demonstrates the full SQL workflow: designing a relational schema, loading data, and writing analytical queries with joins, CTEs, aggregation and filtering.

---

## Dataset File
- The dataset is a set of four CSV files: `company_dim.csv`, `skills_dim.csv`, `job_postings_fact.csv`, `skills_job_dim.csv`.
- 📥 **Download link:** `<add your dataset link here (Google Drive / Kaggle / GitHub)>`
- Place the files in a local folder and update the path in the loading script (see [How to Download and Use](#-how-to-download-and-use-project)).

---

## Questions to Solve
1. What are the **top-paying remote** Data Analyst jobs?
2. What **skills** do those top-paying jobs require?
3. Which skills are **most in demand**?
4. Which skills are associated with the **highest salaries**?
5. Which skills are **optimal to learn** (high demand *and* high salary)?

---

## Skills and Tools Used
| Category | Details |
|---|---|
| Database | PostgreSQL |
| Schema design | Star schema, primary/foreign keys, bridge table, indexes |
| SQL techniques | `INNER JOIN`, `LEFT JOIN`, CTEs (`WITH`), `GROUP BY`, `HAVING`, `ORDER BY`, `LIMIT`, `COUNT`, `AVG`, `ROUND` |
| Data loading | `COPY` command from CSV |
| Version control | Git and GitHub |

---

## Dataset Contains
The data uses a **star-schema** design: one fact table linked to dimension tables through a bridge table.

| Table | Type | Key columns |
|---|---|---|
| `job_postings_fact` | Fact | `job_id`, `company_id`, `job_title_short`, `job_title`, `job_location`, `job_schedule_type`, `job_work_from_home`, `job_posted_date`, `job_country`, `salary_year_avg`, `salary_hour_avg`, plus flags such as `job_no_degree_mention` and `job_health_insurance` |
| `company_dim` | Dimension | `company_id`, `name`, `link`, `link_google`, `thumbnail` |
| `skills_dim` | Dimension | `skill_id`, `skills`, `type` |
| `skills_job_dim` | Bridge | `job_id`, `skill_id` (many-to-many link between jobs and skills) |

---

## KPI Headline
| KPI | Meaning |
|---|---|
| **Average yearly salary** (`salary_year_avg`) | How well a role or skill is paid |
| **Demand count** | Number of postings that mention a skill |
| **Top-10 salary ranking** | Best-paid remote Data Analyst roles |
| **Skill-to-salary link** | Average salary of postings requiring a given skill |
| **Optimal skill list** | Skills with both a high demand count and a high average salary |

---

## Analysis
The analysis follows five steps, each building on the last:

1. **Top-paying jobs:** filter Data Analyst roles with a stated salary and a remote location, join to companies, and rank by salary.
2. **Skills for top jobs:** wrap step 1 in a **CTE** and join to the skills tables to list each role's required skills.
3. **Most in-demand skills:** count postings per skill for remote Data Analyst roles.
4. **Top skills by salary:** average the yearly salary for every skill and rank the results.
5. **Optimal skills:** combine demand and salary, using `HAVING COUNT(...) > 10` so tiny samples do not skew the averages.

The complete code is in the `.sql` file(s) in this repository.

---

## Every KPI in Depth and Insights

### 1. Top-Paying Remote Data Analyst Jobs
- **What it shows:** the 10 highest-paid fully remote roles, with company, schedule type and salary.
- **How to read it:** look for patterns in job titles (e.g. senior or lead roles), company types and salary range.
- **Insight:** `<add your finding, e.g. "Salaries range from $X to $Y, and most roles are senior-level">`

### 2. Skills Required by the Top-Paying Jobs
- **What it shows:** every skill listed in those 10 postings.
- **Insight:** `<add your finding, e.g. "SQL and Python appear in nearly every top role, followed by Tableau/cloud tools">`

### 3. Most In-Demand Skills
- **What it shows:** the 5 skills mentioned in the most remote Data Analyst postings.
- **Insight:** `<add your finding, e.g. "SQL leads demand, followed by Excel, Python, Tableau and Power BI">`

### 4. Top Skills by Average Salary
- **What it shows:** the 25 skills linked to the highest average yearly salary.
- **Insight:** `<add your finding, e.g. "Specialised tools (big data, cloud, ML libraries) command the highest pay but appear in fewer postings">`

### 5. Optimal Skills to Learn
- **What it shows:** skills with more than 10 postings, ranked by average salary and demand.
- **Insight:** `<add your finding, e.g. "Cloud and programming skills balance strong pay with solid demand">`

> 💡 Run each query, then replace the `<...>` placeholders with your actual numbers and findings.

---

## Key Insights
- `<Insight 1: the most demanded skill>`
- `<Insight 2: the highest-paying skill and its trade-off in demand>`
- `<Insight 3: the best skill balance of demand and salary>`
- `<Insight 4: what top-paying remote roles have in common>`
- **Core takeaway:** demand and salary do not always move together, so the best strategy is to master the high-demand foundation first and then add higher-paid specialist skills.

---

## Challenges Faced
- **Many-to-many relationship:** jobs and skills needed a bridge table and careful joins.
- **Missing salary data:** many postings have no salary, so `NULL` values had to be filtered out, which reduces sample size.
- **Small samples:** averages for rarely mentioned skills are unreliable, which led to the `HAVING` filter.
- **Defining "remote":** the data has both a location value (`'Anywhere'`) and a work-from-home flag, which can give different results.
- **Loading data:** `COPY` needs correct file paths, permissions and a load order that respects foreign keys.

---

## Recommendations to Improve
- **For job seekers:** learn SQL, Excel and a BI tool first, then add Python and a cloud skill for higher pay.
- **For the analysis:**
  - Use **one consistent definition of "remote"** across all queries.
  - Use the **median** salary alongside the average to reduce the effect of outliers.
  - Add a **minimum sample size** to Q4 as well, not only Q5.
  - Include **hourly salaries** (`salary_hour_avg`) or convert them to yearly.
  - Break results down by **country and seniority**.
  - Add a **trend over time** using `job_posted_date`.
  - Visualise the results in Tableau, Power BI or Python.

---

## Conclusion
This project turns raw job-posting data into practical career guidance. It shows that SQL is the core skill for Data Analysts, and that adding the right specialist skills can raise earning potential. It also shows my ability to design a database, load data and answer business questions with clean, well-documented SQL.

---

## 🚀 How to Download and Use Project

1. **Clone the repository**
   ```bash
   git clone https://github.com/<your-username>/<your-repo-name>.git
   cd <your-repo-name>
   ```
2. **Install PostgreSQL** (v12 or later) and a client such as pgAdmin, DBeaver or `psql`.
3. **Create a database**
   ```sql
   CREATE DATABASE data_analyst_jobs;
   ```
4. **Download the dataset** (see [Dataset File](#dataset-file)) and save the four CSV files in one folder.
5. **Run the schema script** (Part 1) to create the tables and indexes.
6. **Load the data** (Part 2). Replace `<path_to_csv_folder>` with your folder path. If you get a permission error, use `\copy` in `psql` instead of `COPY`:
   ```sql
   \copy company_dim FROM 'company_dim.csv' WITH (FORMAT csv, HEADER true)
   ```
   Load in this order: `company_dim`, `skills_dim`, `job_postings_fact`, `skills_job_dim`.
7. **Run the analysis queries** (Part 3, Q1 to Q5) one at a time and review the results.

---

## 👤 About Me
Hi, I'm **<Your Name>**, an aspiring Data Analyst who enjoys turning raw data into clear, useful insights. I work with SQL, Excel and `<Python / Power BI / Tableau>`, and I'm building a portfolio of real-world projects.

- 📧 Email: `<your-email>`
- 💼 LinkedIn: `<your-linkedin-url>`
- 🐙 GitHub: `<your-github-url>`

⭐ If you found this project useful, please give it a star!
