-- change data types 
ALTER TABLE PortfolioProject..[CovidDeaths(1)]
ALTER COLUMN total_cases FLOAT

ALTER TABLE PortfolioProject..[CovidDeaths(1)]
ALTER COLUMN total_deaths FLOAT

ALTER TABLE PortfolioProject..[CovidDeaths(1)]
ALTER COLUMN population FLOAT


SELECT * 
FROM PortfolioProject..[CovidDeaths(1)];

-- Looking at total cases vs total deaths
-- liklihood of dying if you contract covid

SELECT 
	location,
	date,
	total_cases,
	total_deaths,
	(total_deaths / total_cases) * 100 AS death_rate
FROM PortfolioProject..[CovidDeaths(1)]
WHERE location like '%state%'
ORDER BY 1, 2;

-- looking at total cases vs population
-- show what % of population got covid
SELECT 
	location,
	date,
	total_cases,
	population,
	( total_cases / population) * 100 AS infection_rate
FROM PortfolioProject..[CovidDeaths(1)]
WHERE location like '%state%'
ORDER BY 5 DESC;

-- look at countries with highest infection rate compared to population
SELECT
	location,
	population,
	MAX(total_cases) AS highestInfectionCount,
	MAX((total_cases / population) * 100) AS PercentPopInfected
FROM PortfolioProject..[CovidDeaths(1)]
GROUP BY location, population
ORDER BY PercentPopInfected DESC;

-- look at countries with highest death count per population
SELECT
	location,
	--population,
	MAX(cast(total_deaths as int)) AS TotalDeathCount
FROM PortfolioProject..[CovidDeaths(1)]
WHERE continent IS NOT null
GROUP BY location, population
ORDER BY TotalDeathCount DESC;



-- deaths by continents
SELECT
	location,
	--population,
	MAX(cast(total_deaths as int)) AS TotalDeathCount
FROM PortfolioProject..[CovidDeaths(1)]
WHERE continent IS null
GROUP BY location
ORDER BY TotalDeathCount DESC;


-- global numbers
SELECT 
	--date,
	SUM(cast(new_cases as float)) AS NewCases,
	SUM(cast(new_deaths as int)) as NewDeaths,
	SUM(cast(new_deaths as int))/SUM(cast(new_cases as float))*100
FROM PortfolioProject..[CovidDeaths(1)]
WHERE continent is not null
--GROUP BY date
ORDER BY 1, 2;

-- Look at total Population vs Vaccinations

SELECT 
	dea.continent,
	dea.location,
	dea.date,
	dea.population,
	vac.new_vaccinations,
	SUM(cast(vac.new_vaccinations as int)) OVER (Partition by dea.location ORDER BY dea.location, dea.date) as RollingNewVacs,
	MAX(SUM(cast(vac.new_vaccinations as int)) OVER (Partition by dea.location ORDER BY dea.location, dea.date)) / dea.population as PercentPopVac
FROM PortfolioProject..[CovidDeaths(1)] dea
JOIN PortfolioProject..CovidVacs_1 vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent is not null
ORDER BY 2, 3;





--- Use CTE
WITH PopvsVac (Continent, Location, Date, Population, new_vaccionations, RollingNewVacs)
AS 
(
SELECT 
	dea.continent,
	dea.location,
	dea.date,
	dea.population,
	vac.new_vaccinations,
	SUM(cast(vac.new_vaccinations as int)) OVER (Partition by dea.location ORDER BY dea.location, dea.date) as RollingNewVacs
FROM PortfolioProject..[CovidDeaths(1)] dea
JOIN PortfolioProject..CovidVacs_1 vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent is not null
)
SELECT * , (RollingNewVacs/Population)*100
FROM PopvsVac


-- TEMP TABLE
DROP TABLE IF EXISTS #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
(
	Continent nvarchar(255),
	Location nvarchar(255),
	Date datetime, 
	Population numeric, 
	New_Vaccinations numeric, 
	RollingPeopleVaccinated numeric
	)
INSERT INTO #PercentPopulationVaccinated
SELECT 
	dea.continent,
	dea.location,
	dea.date,
	dea.population,
	vac.new_vaccinations,
	SUM(cast(vac.new_vaccinations as int)) OVER (Partition by dea.location ORDER BY dea.location, dea.date) as RollingPeopleVaccinated
FROM PortfolioProject..[CovidDeaths(1)] dea
JOIN PortfolioProject..CovidVacs_1 vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent is not null


SELECT * , (RollingPeopleVaccinated/Population)*100 AS PercentPopVaxed
FROM #PercentPopulationVaccinated


-- Creating View to store data for later visualizations
--CREATE VIEW ViewPercentPopulationVaccinated AS
--SELECT 
--	dea.continent,
--	dea.location,
--	dea.date,
--	dea.population,
--	vac.new_vaccinations,
--	SUM(cast(vac.new_vaccinations as int)) OVER (Partition by dea.location ORDER BY dea.location, dea.date) as RollingNewVacs
--FROM PortfolioProject..[CovidDeaths(1)] dea
--JOIN PortfolioProject..CovidVacs_1 vac
--	ON dea.location = vac.location
--	AND dea.date = vac.date
--WHERE dea.continent is not null

SELECT DB_NAME() AS CurrentDatabase;
USE PortfolioProject;
GO

DROP VIEW IF EXISTS dbo.ViewPercentPopulationVaccinated;
GO

CREATE VIEW ViewPercentPopulationVaccinated AS
SELECT 
	dea.continent,
	dea.location,
	dea.date,
	dea.population,
	vac.new_vaccinations,
	SUM(cast(vac.new_vaccinations as int)) OVER (Partition by dea.location ORDER BY dea.location, dea.date) as RollingNewVacs
FROM PortfolioProject..[CovidDeaths(1)] dea
JOIN PortfolioProject..CovidVacs_1 vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent is not null;


SELECT * 
FROM ViewPercentPopulationVaccinated