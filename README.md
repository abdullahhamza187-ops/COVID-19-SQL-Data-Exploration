# COVID-19-SQL-Data-Exploration
# COVID-19 Data Exploration (SQL Server)

## Project Overview
Exploratory data analysis of global COVID-19 deaths and vaccination datasets using Microsoft SQL Server (SSMS). This project uncovers infection rates, mortality percentages, continental death counts, and rolling vaccination progress across countries—with a dedicated focus on India and global trends.

## Dataset
* **Source:** [Our World in Data – Coronavirus (COVID-19) Deaths](https://ourworldindata.org/covid-deaths)
* **Tables Used:** `CovidDeaths` and `CovidVaccinations`

## SQL Concepts Demonstrated
* **Joins** (`INNER JOIN` on location and date)
* **CTEs** (Common Table Expressions)
* **Temp Tables** (`#PercentPopulationVaccinated`)
* **Window Functions** (`SUM() OVER (PARTITION BY ... ORDER BY ...)`)
* **Aggregate Functions** (`SUM`, `MAX`, `COUNT`, `GROUP BY`)
* **Data Type Conversions & Null Handling** (`CAST`, `CONVERT`, `NULLIF`)
* **Views** (`CREATE OR ALTER VIEW` for downstream BI visualization)

## Key Analyses in `Covid_Data_Exploration.sql`
1. **Total Cases vs. Total Deaths:** Tracks daily case fatality percentage in India.
2. **Total Cases vs. Population:** Measures the percentage of India's population infected over time.
3. **Highest Infection Rates:** Ranks countries by peak infection percentage relative to population.
4. **Highest Death Counts:** Identifies countries and continents with the highest total mortality.
5. **Global Summary:** Aggregates worldwide cases, deaths, and overall death percentage.
6. **Rolling Vaccination Progress:** Calculates cumulative vaccinations and percentage of population vaccinated per country using a CTE, a Temp Table, and a saved SQL View (`dbo.PercentPopulationVaccinated`).

## Tools Used
* Microsoft SQL Server & SQL Server Management Studio (SSMS)
* Power BI / Tableau *(Visualization dashboard coming next)*
