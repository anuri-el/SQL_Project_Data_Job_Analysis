# Introduction
This project explores the job market for Data Engineers by analyzing job postings data. Using SQL queries, I examined which companies offer the highest-paying roles, what skills are most in demand, and which skills command the highest average salaries.

SQL queries: [project_sql](/project_sql/)

# Background
Data hails from [SQL Course](https://lukebarousse.com/sql)

### The questions I wanted to answer through my SQL queries were:
1. What are the top-paying Data Engineer jobs
2. what skills are required for these top-paying jobs?
3. What skills are most in demand for data engineer?
4. What skills are most in demand for data analysts?
5. What are the most optimal skills to learn?

# Tools I Used
- **SQL**: The backbone of my analysis, allowing me to query, filter, and aggregate job postings data. 
- **PostgreSQL**: The chosen database management system for handling the job posting data.
- **Visual Studio Code** for database management and executing SQL queries.
- **Git & GitHub**: Essential for version control and sharing my SQL scripts and analysis.


# The Analysis
I ran several key SQL queries to answer different questions: 

### 1. Top-paying Data Engineer jobs:
Identified the high paying opportunities with company details. 

```sql
SELECT
    job_id,
    job_title, 
    c.name AS company,
    job_location,
    job_schedule_type,
    salary_year_avg,
    job_posted_date::DATE
FROM
    job_postings_fact j
LEFT JOIN company_dim c
    ON c.company_id = j.company_id
WHERE
    job_title_short = 'Data Engineer' AND
    job_location = 'Anywhere' AND
    salary_year_avg IS NOT NULL
ORDER BY
    salary_year_avg DESC
LIMIT 15;
```
- Leadership and senior roles dominate this list. “Data Engineer” at this level usually means architecting systems, leading teams, and integrating cloud + streaming platforms. 
- Companies pay more for cutting-edge data engineering: Real-time analytics (LTK), Streaming pipelines (Meta, Signify, Hinge), AI-driven infrastructure (AI Startup).

### 2. Skills in top-paying jobs
Found which technologies are most common among these high-paying roles. 

```sql
WITH top_paying_jobs AS(
    SELECT
        job_id,
        job_title, 
        c.name AS company,
        salary_year_avg
    FROM
        job_postings_fact j
    LEFT JOIN company_dim c
        ON c.company_id = j.company_id
    WHERE
        job_title_short = 'Data Engineer' AND
        job_location = 'Anywhere' AND
        salary_year_avg IS NOT NULL
    ORDER BY
        salary_year_avg DESC
    LIMIT 15
)
SELECT 
    skills,
    count(*)
FROM top_paying_jobs
INNER JOIN skills_job_dim
    ON top_paying_jobs.job_id = skills_job_dim.job_id
INNER JOIN skills_dim
    ON skills_job_dim.skill_id = skills_dim.skill_id
GROUP BY
    skills
ORDER BY
    count DESC
LIMIT 10;
```
- Absolute essentials: Python, SQL, Spark (cover nearly all postings). 
- High-value add-ons: Kafka, AWS, Kubernetes (reflect cloud + streaming + orchestration stack). 
- Specialization paths: Cloud-native data engineering (AWS, Kubernetes, Spark), Streaming-first engineering (Kafka, Spark, Python), Legacy/big data maintenance (Hadoop, Scala, Java). 


| skills     | count | 
| ---------- | ----- | 
| Python     | 12    | 
| SQL        | 7     | 
| Spark      | 7     | 
| Kafka      | 6     |
| Scala      | 4     | 
| kubernetes | 4     |
| AWS        | 4     |
| Java       | 3     | 
| Hadoop     | 3     |
| Docker     | 2     |



### 3. Most in-demand skills overall
Counted how often each skill appears across all Data Engineer job postings. 

```sql
SELECT 
    skills_dim.skill_id, 
    skills_dim.skills,
    COUNT(job_postings_fact.job_id) AS demand_count
FROM job_postings_fact
    INNER JOIN skills_job_dim ON skills_job_dim.job_id = job_postings_fact.job_id
    INNER JOIN skills_dim ON skills_dim.skill_id = skills_job_dim.skill_id
WHERE
    job_title_short = 'Data Engineer'
GROUP BY 
    skills_dim.skill_id
ORDER BY 
    demand_count DESC
LIMIT 15;
```
- Baseline skill set: SQL and Python are non-negotiable.
- Modern must-haves: Spark, Airflow, Databricks, Snowflake show you can work in big data + modern cloud environments. 
- Cloud-first hiring: AWS & Azure dominate, but demand is strong across all three (AWS, Azure, GCP). 
- Hybrid expectation: Data Engineers are no longer just pipeline builders. They’re expected to handle infrastructure (cloud platforms, orchestration), work with streaming systems (Kafka), and understand multiple database paradigms (SQL + NoSQL).

| Rank | Skill      | Demand Count |
| ---- | ---------- | ------------ |
| 1    | SQL        | 113,375      |
| 2    | Python     | 108,265      |
| 3    | AWS        | 62,174       |
| 4    | Azure      | 60,823       |
| 5    | Spark      | 53,789       |
| 6    | Java       | 35,642       |
| 7    | Kafka      | 29,163       |
| 8    | Hadoop     | 28,883       |
| 9    | Scala      | 28,791       |
| 10   | Databricks | 27,532       |
| 11   | Snowflake  | 26,681       |
| 12   | Airflow    | 25,556       |
| 13   | GCP        | 22,251       |
| 14   | NoSQL      | 22,017       |
| 15   | Git        | 19,300       |


### 4. Highest-paying skills (by average salary)
Highlighted niche skills that lead to top salaries. 
```sql
SELECT 
    skills_dim.skill_id, 
    skills_dim.skills,
    ROUND(AVG(job_postings_fact.salary_year_avg), 0) AS avg_salary
FROM job_postings_fact
    INNER JOIN skills_job_dim ON skills_job_dim.job_id = job_postings_fact.job_id
    INNER JOIN skills_dim ON skills_dim.skill_id = skills_job_dim.skill_id
WHERE
    job_title_short = 'Data Engineer' AND
    salary_year_avg IS NOT NULL
GROUP BY 
    skills_dim.skill_id
ORDER BY 
    avg_salary DESC
LIMIT 10;
```
- Broader skill sets = higher pay: Many of these are not “traditional” data engineering skills, but rather cross-disciplinary (blockchain, backend, cloud DevOps, visualization).
- Specialization pays off: Rare skills appear in fewer postings, but employers pay a premium.
- Legacy vs. Modern: Unlike the frequency-based queries (where Python, SQL, Spark dominate), this list shows rarer, niche, or hybrid skills drive higher salaries.

| Skill      | Avg Salary (\$) |
| ---------- | --------------- |
| Node.js    | 181,862         |
| MongoDB    | 179,403         |
| ggplot2    | 176,250         |
| Solidity   | 166,250         |
| Vue.js     | 159,375         |
| CodeCommit | 155,000         |
| Ubuntu     | 154,455         |
| Clojure    | 153,663         |
| Cassandra  | 150,255         |
| Rust       | 147,771         |


### 5. Balancing demand vs. pay 
Compared skill popularity with average salary to see trade-offs.
```sql
SELECT
    skills_dim.skill_id, 
    skills_dim.skills,
    COUNT(skills_job_dim.job_id) AS demand_count,
    ROUND(AVG(job_postings_fact.salary_year_avg), 0) AS avg_salary
FROM job_postings_fact
    INNER JOIN skills_job_dim ON skills_job_dim.job_id = job_postings_fact.job_id
    INNER JOIN skills_dim ON skills_dim.skill_id = skills_job_dim.skill_id
WHERE
    job_title_short = 'Data Engineer' AND
    salary_year_avg IS NOT NULL
GROUP BY 
    skills_dim.skill_id
HAVING
    COUNT(skills_job_dim.job_id) > 20
ORDER BY 
    avg_salary DESC,
    demand_count DESC
LIMIT 50;
```

Salary Premium vs. Demand Trade-off 
- Rare, high-paying (Node, MongoDB, Perl, Rust). Few postings, but very lucrative. 
- In-demand, steady pay (Python, SQL, Spark, AWS, Airflow). Core stack = lots of jobs, decent pay. 
- Balanced winners (Spark, Snowflake, Airflow, Kafka)appear frequently and have strong pay. 

Ecosystem Trends
- Big Data Core. Spark, Hadoop, Kafka, Scala remain highly relevant. 
- Modern Data Warehouses. Snowflake, Redshift, BigQuery reflect the cloud-first shift. 
- Cloud/Infra Skills. AWS, Kubernetes, Docker, Terraform are becoming must-haves for top salaries. 
- Data Science Crossovers. Pandas, Numpy, Keras show overlap between engineering and analytics/ML. 

Legacy but Lucrative 
- Perl, C, C++  rarely demanded, but companies pay premium for maintaining legacy systems.

# Conclusions
- Python and SQL are foundational: they appear most frequently and are required in the majority of high-paying roles. 
- Spark and Kafka are central for big data and streaming pipelines, showing strong demand in top jobs. 
- Cloud and orchestration skills (AWS, Kubernetes, Docker) are increasingly valuable in the modern data stack. 
- Rare/niche skills (Rust, Solidity, Clojure) command the highest salaries, even if they are not widely required. 
- There is a trade-off between demand and pay: common skills get you more job opportunities, while niche skills can lead to higher salaries but fewer roles.