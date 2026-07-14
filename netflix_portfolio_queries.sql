/* ============================================================
   NETFLIX TITLES - PORTFOLIO / INTERVIEW SQL QUERIES
   Dataset: netflix_titles.csv (8,807 rows)
   Written for: MySQL Workbench (MySQL 8+)
   Each query below is something an interviewer could plausibly
   ask you to walk through — they mix basic filtering, GROUP BY,
   date parsing, string splitting, window functions, and CTEs.
   ============================================================ */

-- Suggested table creation (adjust column types if your import differs)
-- CREATE TABLE netflix_titles (
--     show_id      VARCHAR(10),
--     type         VARCHAR(10),
--     title        VARCHAR(255),
--     director     VARCHAR(255),
--     cast_members TEXT,
--     country      VARCHAR(255),
--     date_added   VARCHAR(50),
--     release_year INT,
--     rating       VARCHAR(10),
--     duration     VARCHAR(20),
--     listed_in    VARCHAR(255),
--     description  TEXT
-- );


/* ------------------------------------------------------------
   1. How many Movies vs. TV Shows are on Netflix?
   (Basic GROUP BY — usually the first question you'll get)
------------------------------------------------------------ */
SELECT
    type,
    COUNT(*) AS total_titles
FROM netflix_titles
GROUP BY type
ORDER BY total_titles DESC;


/* ------------------------------------------------------------
   2. Top 10 countries producing the most content
   (Filtering out blank/NULL values, GROUP BY + ORDER BY + LIMIT)
------------------------------------------------------------ */
SELECT
    country,
    COUNT(*) AS total_titles
FROM netflix_titles
WHERE country IS NOT NULL AND country <> ''
GROUP BY country
ORDER BY total_titles DESC
LIMIT 10;


/* ------------------------------------------------------------
   3. How many titles were added to Netflix each year?
   (Date parsing — date_added is stored as text like 'September 25, 2021')
------------------------------------------------------------ */
SELECT
    YEAR(STR_TO_DATE(date_added, '%M %d, %Y')) AS year_added,
    COUNT(*) AS titles_added
FROM netflix_titles
WHERE date_added IS NOT NULL AND date_added <> ''
GROUP BY year_added
ORDER BY year_added DESC;


/* ------------------------------------------------------------
   4. Top 10 directors with the most titles on Netflix
   (Excludes blank directors — lots of rows have none)
------------------------------------------------------------ */
SELECT
    director,
    COUNT(*) AS total_titles
FROM netflix_titles
WHERE director IS NOT NULL AND director <> ''
GROUP BY director
ORDER BY total_titles DESC
LIMIT 10;


/* ------------------------------------------------------------
   5. Most common genres on Netflix
   (listed_in is a comma-separated list, e.g. 'Dramas, Comedies'
   so we split it into individual rows using a recursive CTE —
   this is a great one to show off in an interview.)
------------------------------------------------------------ */
WITH RECURSIVE genre_split AS (
    SELECT
        show_id,
        TRIM(SUBSTRING_INDEX(listed_in, ',', 1)) AS genre,
        CASE
            WHEN LOCATE(',', listed_in) > 0
                THEN SUBSTRING(listed_in, LOCATE(',', listed_in) + 1)
            ELSE NULL
        END AS remaining
    FROM netflix_titles
    WHERE listed_in IS NOT NULL AND listed_in <> ''

    UNION ALL

    SELECT
        show_id,
        TRIM(SUBSTRING_INDEX(remaining, ',', 1)) AS genre,
        CASE
            WHEN LOCATE(',', remaining) > 0
                THEN SUBSTRING(remaining, LOCATE(',', remaining) + 1)
            ELSE NULL
        END AS remaining
    FROM genre_split
    WHERE remaining IS NOT NULL
)
SELECT
    genre,
    COUNT(*) AS total_titles
FROM genre_split
GROUP BY genre
ORDER BY total_titles DESC
LIMIT 10;


/* ------------------------------------------------------------
   6. Rating distribution — how many titles per content rating
   (e.g. TV-MA, PG-13), broken out by Movie vs TV Show
------------------------------------------------------------ */
SELECT
    type,
    rating,
    COUNT(*) AS total_titles
FROM netflix_titles
WHERE rating IS NOT NULL AND rating <> ''
GROUP BY type, rating
ORDER BY type, total_titles DESC;


/* ------------------------------------------------------------
   7. Average movie duration by release year
   (String parsing — duration is stored as text like '90 min')
------------------------------------------------------------ */
SELECT
    release_year,
    ROUND(AVG(CAST(SUBSTRING_INDEX(duration, ' ', 1) AS UNSIGNED)), 1) AS avg_duration_minutes
FROM netflix_titles
WHERE type = 'Movie' AND duration LIKE '%min%'
GROUP BY release_year
ORDER BY release_year DESC
LIMIT 15;


/* ------------------------------------------------------------
   8. TV shows with the most seasons
   (Same string-parsing idea applied to TV Show duration,
   which is stored as text like '3 Seasons')
------------------------------------------------------------ */
SELECT
    title,
    CAST(SUBSTRING_INDEX(duration, ' ', 1) AS UNSIGNED) AS num_seasons
FROM netflix_titles
WHERE type = 'TV Show' AND duration LIKE '%Season%'
ORDER BY num_seasons DESC
LIMIT 10;


/* ------------------------------------------------------------
   9. Which month sees the most content added to Netflix?
   (Seasonality question — good talking point about release strategy)
------------------------------------------------------------ */
SELECT
    MONTHNAME(STR_TO_DATE(date_added, '%M %d, %Y')) AS month_added,
    COUNT(*) AS titles_added
FROM netflix_titles
WHERE date_added IS NOT NULL AND date_added <> ''
GROUP BY month_added
ORDER BY titles_added DESC;


/* ------------------------------------------------------------
   10. Rank the top 3 most-featured directors WITHIN EACH
   content type (Movie vs TV Show) using a window function
   (RANK() — this is the query most likely to come up if an
   interviewer wants to test window function knowledge)
------------------------------------------------------------ */
WITH director_counts AS (
    SELECT
        type,
        director,
        COUNT(*) AS total_titles,
        RANK() OVER (PARTITION BY type ORDER BY COUNT(*) DESC) AS director_rank
    FROM netflix_titles
    WHERE director IS NOT NULL AND director <> ''
    GROUP BY type, director
)
SELECT type, director, total_titles, director_rank
FROM director_counts
WHERE director_rank <= 3
ORDER BY type, director_rank;


/* ------------------------------------------------------------
   11. Year-over-year growth in titles added
   (LAG() window function — compares each year to the prior year)
------------------------------------------------------------ */
WITH yearly_totals AS (
    SELECT
        YEAR(STR_TO_DATE(date_added, '%M %d, %Y')) AS year_added,
        COUNT(*) AS titles_added
    FROM netflix_titles
    WHERE date_added IS NOT NULL AND date_added <> ''
    GROUP BY year_added
)
SELECT
    year_added,
    titles_added,
    LAG(titles_added) OVER (ORDER BY year_added) AS prior_year_titles,
    titles_added - LAG(titles_added) OVER (ORDER BY year_added) AS yoy_change
FROM yearly_totals
ORDER BY year_added;


/* ------------------------------------------------------------
   12. Data quality check — % of rows missing key fields
   (Interviewers love asking about data cleaning / data quality
   awareness — this shows you check for it proactively)
------------------------------------------------------------ */
SELECT
    ROUND(100 * SUM(CASE WHEN director IS NULL OR director = '' THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_missing_director,
    ROUND(100 * SUM(CASE WHEN country IS NULL OR country = '' THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_missing_country,
    ROUND(100 * SUM(CASE WHEN cast_members IS NULL OR cast_members = '' THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_missing_cast,
    ROUND(100 * SUM(CASE WHEN rating IS NULL OR rating = '' THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_missing_rating
FROM netflix_titles;


/* ------------------------------------------------------------
   13. Titles that are both a Movie AND have "International"
   somewhere in their genre list, released in the last 5 years
   (Combines WHERE + LIKE + release_year filter — a realistic
   "find me content for X campaign" style business question)
------------------------------------------------------------ */
SELECT
    title,
    release_year,
    country,
    listed_in
FROM netflix_titles
WHERE type = 'Movie'
  AND listed_in LIKE '%International%'
  AND release_year >= (YEAR(CURDATE()) - 5)
ORDER BY release_year DESC;
