/*
COVID-19 Data Exploration (SQL Server)
Skills used: Joins, CTEs, Temp Tables, Window Functions, Aggregate Functions, Creating Views, Converting Data Types
*/

USE PortfolioProject;
GO

-- Quick row count check
SELECT COUNT(*) AS DeathsRows FROM PortfolioProject..CovidDeaths;
SELECT COUNT(*) AS VaccinationsRows FROM PortfolioProject..CovidVaccinations;

-- Inspect raw tables
SELECT *
FROM PortfolioProject..CovidDeaths
WHERE continent IS NOT NULL
ORDER BY 3, 4;

SELECT *
FROM PortfolioProject..CovidVaccinations
ORDER BY 3, 4;

-- 1. Total Cases vs. Total Deaths (Likelihood of dying if infected in India)
SELECT location, 
       date, 
       total_cases, 
       total_deaths, 
       (CAST(total_deaths AS FLOAT) / NULLIF(total_cases, 0)) * 100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths
WHERE location LIKE '%India%'
  AND continent IS NOT NULL
ORDER BY 1, 2;

-- 2. Total Cases vs. Population (Percentage of population infected in India)
SELECT location, 
       date, 
       population, 
       total_cases, 
       (CAST(total_cases AS FLOAT) / population) * 100 AS PercentPopulationInfected
FROM PortfolioProject..CovidDeaths
WHERE location LIKE '%India%'
ORDER BY 1, 2;

-- 3. Countries with Highest Infection Rate compared to Population
SELECT location, 
       population, 
       MAX(total_cases) AS HighestInfectionCount, 
       MAX((CAST(total_cases AS FLOAT) / population)) * 100 AS PercentPopulationInfected
FROM PortfolioProject..CovidDeaths
WHERE continent IS NOT NULL
GROUP BY location, population
ORDER BY PercentPopulationInfected DESC;

-- 4. Countries with Highest Death Count per Population
SELECT location, 
       population, 
       MAX(CAST(total_deaths AS INT)) AS TotalDeathCount, 
       MAX((CAST(total_deaths AS FLOAT) / population)) * 100 AS PercentPopulationDeaths
FROM PortfolioProject..CovidDeaths
WHERE continent IS NOT NULL
GROUP BY location, population
ORDER BY TotalDeathCount DESC;

-- 5. Breaking Things Down by Continent (Highest Death Count)
SELECT continent, 
       MAX(CAST(total_deaths AS INT)) AS TotalDeathCount
FROM PortfolioProject..CovidDeaths
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount DESC;

-- 6. Global Numbers
SELECT SUM(new_cases) AS TotalCases, 
       SUM(CAST(new_deaths AS INT)) AS TotalDeaths, 
       (SUM(CAST(new_deaths AS FLOAT)) / SUM(new_cases)) * 100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths
WHERE continent IS NOT NULL
ORDER BY 1, 2;

-- 7. Total Population vs. Vaccinations (Using CTE)
WITH PopvsVac (Continent, Location, Date, Population, New_Vaccinations, RollingPeopleVaccinated)
AS
(
    SELECT dea.continent, 
           dea.location, 
           dea.date, 
           dea.population, 
           vac.new_vaccinations,
           SUM(CONVERT(BIGINT, vac.new_vaccinations)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
    FROM PortfolioProject..CovidDeaths dea
    JOIN PortfolioProject..CovidVaccinations vac
        ON dea.location = vac.location
        AND dea.date = vac.date
    WHERE dea.continent IS NOT NULL
)
SELECT *, 
       (CAST(RollingPeopleVaccinated AS FLOAT) / Population) * 100 AS PercentPopulationVaccinated
FROM PopvsVac
ORDER BY 2, 3;

-- 8. Total Population vs. Vaccinations (Using Temp Table)
DROP TABLE IF EXISTS #PercentPopulationVaccinated;
CREATE TABLE #PercentPopulationVaccinated
(
    Continent NVARCHAR(255),
    Location NVARCHAR(255),
    Date DATETIME,
    Population NUMERIC,
    New_Vaccinations NUMERIC,
    RollingPeopleVaccinated NUMERIC
);

INSERT INTO #PercentPopulationVaccinated
SELECT dea.continent, 
       dea.location, 
       dea.date, 
       dea.population, 
       vac.new_vaccinations,
       SUM(CONVERT(BIGINT, vac.new_vaccinations)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccinations vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;

SELECT *, 
       (CAST(RollingPeopleVaccinated AS FLOAT) / Population) * 100 AS PercentPopulationVaccinated
FROM #PercentPopulationVaccinated
ORDER BY 2, 3;
GO

-- 9. Creating View to Store Data for Later Visualizations
CREATE OR ALTER VIEW dbo.PercentPopulationVaccinated AS
SELECT dea.continent, 
       dea.location, 
       dea.date, 
       dea.population, 
       vac.new_vaccinations,
       SUM(CONVERT(BIGINT, vac.new_vaccinations)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccinations vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;
GO