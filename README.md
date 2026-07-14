# Netflix-SQL-Analysis
SQL data analysis project using Netflix dataset

## Overview
Exploratory analysis of the Netflix titles dataset (8,807 movies and TV shows) using MySQL. This project focuses on answering real business-style questions about Netflix's content library: what's on the platform, where it comes from, how the catalog has grown over time, and where the data itself has gaps.

## Dataset
- Source: Netflix Movies and TV Shows dataset (Kaggle)
- Rows: 8,807
- Columns: show_id, type, title, director, cast, country, date_added, release_year, rating, duration, listed_in (genres), description

## Tools
MySQL 8 (MySQL Workbench)

# What this project covers
The queries progress from basic filtering and aggregation up through more advanced SQL techniques:

## SQL Skills Demonstrated

| # | Query | Skill Demonstrated |
|---|-------|---------------------|
| 1 | Movies vs. TV Shows | `GROUP BY` |
| 2 | Top 10 countries by content volume | `GROUP BY`, `ORDER BY`, `LIMIT` |
| 3 | Titles added per year | Date parsing (`STR_TO_DATE`) |
| 4 | Top 10 directors | `GROUP BY`, filtering nulls |
| 5 | Most common genres | Recursive CTE to split comma-separated values |
| 6 | Rating distribution by type | Multi-column `GROUP BY` |
| 7 | Avg. movie duration by year | String parsing (`SUBSTRING_INDEX`, `CAST`) |
| 8 | TV shows with the most seasons | String parsing |
| 9 | Best month for content drops | `MONTHNAME`, seasonality analysis |
| 10 | Top 3 directors per content type | Window function (`RANK() OVER PARTITION BY`) |
| 11 | Year-over-year growth in titles added | Window function (`LAG()`) |
| 12 | Data quality check (% missing values) | Conditional aggregation |
| 13 | Recent international movies | Multi-condition business filter |

## Key findings
- Netflix's catalog is roughly 70% movies, 30% TV shows.
- The United States, India, and the United Kingdom are the top three content-producing countries.
- International Movies, Dramas, and Comedies are the most common genres.
- Content additions to the platform peaked around 2019–2020 before slowing down.
- A meaningful share of rows are missing director and cast data, which matters for any downstream analysis that groups by those fields.
  
 ## Hoy to run
1. Import netflix_titles.csv into a MySQL table named netflix_titles (see the column notes at the top of the .sql file — cast is a reserved word in MySQL, so that column is renamed to cast_members).
2. Run the queries in netflix_portfolio_queries.sql in order, or pick individual ones — each is commented with what it does and why.
