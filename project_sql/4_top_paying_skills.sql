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

/*
Node, Mongo, and Vue are traditionally associated with web development rather than core data engineering.
Their presence suggests high-paying full-stack / hybrid data engineer roles, or postings where engineers bridge backend systems with data pipelines.

Niche / Specialized Skills
Solidity: Blockchain-oriented data engineering roles command very high salaries.
Rust is prized for performance, so this signals low-level, high-performance data systems demand.
Clojure: Rare language, but when required, companies pay a premium for specialists.

Cloud & DevOps-related
AWS CodeCommit: Shows demand for cloud-native engineers integrated into DevOps workflows.
Ubuntu: Employers still value strong Linux/OS-level expertise in managing data platforms.

Data-specific
MongoDB: High salaries for NoSQL expertise in large-scale data systems.
Cassandra: Another distributed DB, indicating continued demand in high-volume environments.


Broader skill sets = higher pay: Many of these are not “traditional” data engineering skills, but rather cross-disciplinary (blockchain, backend, cloud DevOps, visualization).

Specialization pays off: Rare skills appear in fewer postings, but employers pay a premium.

Legacy vs. Modern: Unlike the frequency-based queries (where Python, SQL, Spark dominate), this list shows rarer, niche, or hybrid skills drive higher salaries.
*/