SELECT 
    job_title AS title,
    job_location AS location,
    job_posted_date::DATE AS DATE
FROM job_postings_fact
LIMIT 15;

SELECT job_title AS title,
    job_posted_date AT TIME ZONE 'UTC' AT TIME ZONE 'EEST'
FROM job_postings_fact
LIMIT 15;

SELECT 
    COUNT(job_id) AS count,
    EXTRACT(MONTH FROM job_posted_date) AS month
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
GROUP BY month
ORDER BY count DESC;

SELECT 
    COUNT(job_title),
    AVG(salary_year_avg),
    AVG(salary_hour_avg),
    job_schedule_type
FROM job_postings_fact
WHERE job_posted_date > '2023-06-01'
GROUP BY job_schedule_type
LIMIT 1000;

SELECT 
    c.name AS company,
    jpf.job_title,
    jpf.job_posted_date::DATE AS date
FROM job_postings_fact jpf
    LEFT JOIN company_dim c ON jpf.company_id = c.company_id
WHERE 
    jpf.job_health_insurance IS TRUE AND EXTRACT
    (MONTH FROM job_posted_date) BETWEEN 4 AND 6
LIMIT 1000;

CREATE TABLE january_jobs AS
SELECT *
FROM job_postings_fact
WHERE EXTRACT(MONTH FROM job_posted_date) = 1;

CREATE TABLE february_jobs AS
SELECT *
FROM job_postings_fact
WHERE EXTRACT(MONTH FROM job_posted_date) = 2;

CREATE TABLE march_jobs AS
SELECT *
FROM job_postings_fact
WHERE EXTRACT(MONTH FROM job_posted_date) = 3;

SELECT *
FROM january_jobs;

SELECT COUNT(job_title),
    CASE
        WHEN job_location = 'Ukraine' THEN 'local'
        WHEN job_location = 'Anywhere' THEN 'remote'
        ELSE 'onsite'
    END AS location_category
FROM job_postings_fact
GROUP BY location_category
LIMIT 100;

-- subquery
SELECT name
FROM company_dim
WHERE company_id in(
    SELECT company_id
    FROM job_postings_fact
    WHERE job_no_degree_mention = TRUE
);

-- ctes
WITH company_job_count AS(
    SELECT company_id, count(*) AS job_count
    FROM job_postings_fact
    GROUP BY company_id
)
SELECT c.name, cjc.job_count
FROM company_dim c
LEFT JOIN company_job_count cjc ON cjc.company_id = c.company_id;



WITH company_count AS (
    SELECT company_id, count(*) AS companies
    FROM job_postings_fact
    GROUP BY company_id
)
SELECT c.name, cc.companies,
CASE
    WHEN cc.companies < 10 then 'small'
    WHEN cc.companies BETWEEN 10 AND 50 then 'medium'
    WHEN cc.companies > 50 then 'large'
END AS company_size
FROM company_dim c
LEFT JOIN company_count cc ON cc.company_id = c.company_id;


WITH remote_jobs AS (
    SELECT 
        skills_job_dim.skill_id, 
        count(job_postings_fact.job_id) AS jobs
    FROM 
        job_postings_fact
    LEFT JOIN skills_job_dim 
        ON skills_job_dim.job_id = job_postings_fact.job_id
    where 
        job_postings_fact.job_work_FROM_home IS TRUE AND
        job_postings_fact.job_title_short = 'Data Analyst'    
    GROUP BY 
        skill_id
) 
SELECT 
    skills_dim.skill_id, 
    skills_dim.skills, 
    remote_jobs.jobs
FROM 
    skills_dim
INNER JOIN remote_jobs 
    ON skills_dim.skill_id = remote_jobs.skill_id
ORDER BY
    remote_jobs.jobs DESC
LIMIT 5;

SELECT 
    quarter_one_job_postings.job_title_short,
    quarter_one_job_postings.job_location,
    quarter_one_job_postings.job_via,
    quarter_one_job_postings.job_posted_date::date,
    quarter_one_job_postings.salary_year_avg
FROM (
    SELECT *
    FROM january_jobs
    UNION ALL
    SELECT *
    FROM february_jobs
    UNION ALL
    SELECT *
    FROM march_jobs
) AS quarter_one_job_postings
WHERE
    quarter_one_job_postings.salary_year_avg > 70000 AND
    quarter_one_job_postings.job_title_short = 'Data Analyst'
ORDER BY
    quarter_one_job_postings.salary_year_avg DESC;