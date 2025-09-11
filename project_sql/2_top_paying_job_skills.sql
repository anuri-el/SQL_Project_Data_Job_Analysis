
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

/*

Core Must-Haves: 
Python, SQL, and Spark form the backbone of data engineering at the highest salary levels.

Streaming Focus: 
Kafka is a strong signal that real-time data engineering is in high demand.

Cloud-Native Trend: 
Kubernetes and AWS demonstrate that cloud platforms and orchestration are essential for top-tier roles.

Legacy Persistence: 
Hadoop, Scala, and Java show that older ecosystems are not disappearing yet — lucrative roles still value expertise here.

Shift in Tools: 
Docker appears less than Kubernetes, suggesting employers prioritize orchestration-level expertise.

*/