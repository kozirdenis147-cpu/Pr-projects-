select *
from CovidAnalysis..CovidDeaths
Where continent is not null
order by 3,4 


select location, date, total_cases, new_cases, total_deaths, population 
From CovidAnalysis..CovidDeaths
Where continent is not null
order by location, date 

-- Looking at Total Cases nd Total Deaths

Select location, date, total_cases,total_deaths, (total_deaths * 100.0 / total_cases) as DeathPercentage 
From CovidAnalysis..CovidDeaths
Where location like '%Ukraine%'
and continent is not null
order by location, date

-- Looking at Total Cases nd Population 

Select location, date, population, total_cases, (total_cases * 100.0 / population) as InfectionRate
From CovidAnalysis..CovidDeaths
Where location like '%Ukraine%'
and continent is not null
order by 1,2 
-- Looking at Countries With Highest Infection Rate compared to Population

Select location, population, MAX(total_cases) as HighetInfectionCount, MAX((total_cases * 100.0 / population)) as InfectionRate
From CovidAnalysis..CovidDeaths
Where continent is not null
Group By location, population
order by InfectionRate desc 



-- Countries with Highest Death Count per Population

Select location, MAX(cast(Total_deaths as int)) as TotalDeathCount 
From CovidAnalysis..CovidDeaths
Where continent is not null
Group By location, population
order by TotalDeathCount  desc 




-- breaking deaths by continents 

Select continent, MAX(cast(Total_deaths as int)) as TotalDeathCount 
From CovidAnalysis..CovidDeaths
Where continent is not null
Group By continent
order by TotalDeathCount  desc 

-- Global numbers 

Select SUM(new_cases)as total_cases, SUM(cast(new_deaths as int))as total_deaths, SUM(cast(new_deaths as int)) * 100.0 / SUM(new_cases) as DeathPercentage
From CovidAnalysis..CovidDeaths
where continent is not null
order by 1,2

-- Total Cases, Total Deaths, Death Percentage per day

Select date, SUM(new_cases)as total_cases, SUM(cast(new_deaths as int))as total_deaths, SUM(cast(new_deaths as int)) * 100.0 / SUM(new_cases) as DeathPercentage
From CovidAnalysis..CovidDeaths
where continent is not null
Group by date 
order by 1,2


-- Looking at Total Population nd Vaccinations

Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations 
, SUM(CONVERT(BIGINT,vac.new_vaccinations)) OVER (Partition by dea.location Order by dea.Date ROWS UNBOUNDED PRECEDING) as RollingPeopleVaccinated
From CovidAnalysis..CovidDeaths dea
Join CovidAnalysis..CovidVaccinations vac
    On dea.location = vac.location 
    and dea.date = vac.date 
    where dea.continent is not null
    order by 2,3

    -- Creating CTE for measuring 

   
WITH PopAndVac (continent, location, date, population, new_vaccinations, RollingPeopleVaccinated)
AS
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations 
, SUM(CONVERT(BIGINT,vac.new_vaccinations)) OVER (Partition by dea.location Order by dea.Date ROWS UNBOUNDED PRECEDING) as RollingPeopleVaccinated
 From CovidAnalysis..CovidDeaths dea
 Join CovidAnalysis..CovidVaccinations vac
 On dea.location = vac.location 
 and dea.date = vac.date 
 where dea.continent is not null
)
Select *, (RollingPeopleVaccinated * 100.0 / Population) as PercentageVaccinated
From PopAndVac

--TEMP TABLE


Drop Table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric 
)

Insert into #PercentPopulationVaccinated
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations 
, SUM(CONVERT(BIGINT,vac.new_vaccinations)) OVER (Partition by dea.location Order by dea.Date ROWS UNBOUNDED PRECEDING) 
 as RollingPeopleVaccinated
 From CovidAnalysis..CovidDeaths dea
 Join CovidAnalysis..CovidVaccinations vac
 On dea.location = vac.location 
 and dea.date = vac.date 
 where dea.continent is not null

 Select *, (RollingPeopleVaccinated * 100.0 / Population) as PercentageVaccinated
 From #PercentPopulationVaccinated


-- Creating View to store data for later visualizations

CREATE OR ALTER VIEW PercentPopulationVaccinated AS
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations 
, SUM(CONVERT(BIGINT,vac.new_vaccinations)) OVER (Partition by dea.location Order by dea.Date ROWS UNBOUNDED PRECEDING)  
 as RollingPeopleVaccinated
 From CovidAnalysis..CovidDeaths dea
 Join CovidAnalysis..CovidVaccinations vac
 On dea.location = vac.location 
 and dea.date = vac.date 
 where dea.continent is not null

GO

CREATE OR ALTER VIEW GlobalNumbers AS

Select SUM(new_cases)as total_cases, 
SUM(cast(new_deaths as int))as total_deaths, 
SUM(cast(new_deaths as int)) * 100.0 / SUM(new_cases) as DeathPercentage
From CovidAnalysis..CovidDeaths
where continent is not null

GO

CREATE OR ALTER VIEW DeathPercentageByDate AS

Select date, SUM(new_cases)as total_cases, 
SUM(cast(new_deaths as int))as total_deaths, 
SUM(cast(new_deaths as int)) * 100.0 / SUM(new_cases) as DeathPercentage
From CovidAnalysis..CovidDeaths
where continent is not null
Group by date

GO

CREATE OR ALTER VIEW HighestInfectionRates AS

Select Location, Population, MAX(total_cases) as HighetInfectionCount, 
MAX((total_cases * 100.0 / population)) as InfectionRate
From CovidAnalysis..CovidDeaths
Where continent is not null
Group By Location, population
