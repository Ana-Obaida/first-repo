select *  from master..CovidDeathSheet 
Where continent is  null
select * from master..CovidVaccinations 
Where continent is not  null



select location, date, total_cases, new_cases, total_deaths,population 
from master..CovidDeathSheet order by 1,2
-- loking at total Cases vs Total cases
-- Shows likelihood of dying if you contract covid in your country
select location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage
From master..CovidDeathSheet
where location like '%states%'
order by 1,2
--looking at Total Cases vs Population
-- Show what percentage of population got Covid
select location, date,  population, total_cases, (total_cases/population)*100 as PopulationPercentage
From master..CovidDeathSheet
--where location like '%states%'
and continent not like ''
order by 3,4

-- Looking at the Countries with Highest Infection Rate compared to Population
select location,  population, Max(total_cases) as HighestInfectionCount , max((total_cases/population))*100 as PopulationPercentageInfected
From master..CovidDeathSheet
--where location like '%states%'
Group by location, population
order by PopulationPercentageInfected desc


-- Showing Countries with Highest Death Count per Population
select location,  Max(cast(total_deaths as int)) as TotalDeathCount 
From master..CovidDeathSheet
--where location like '%states%'
Where continent not like ''
Group by location
order by TotalDeathCount desc   

-- let's break things down by continent
select continent,  Max(cast(total_deaths as int)) as TotalDeathCount 
From master..CovidDeathSheet
--where location like '%states%'
Where continent not like '' 
--or continent= ''
Group by continent
order by TotalDeathCount desc 



-- GLobal Numbers 
select   sum(new_cases) as total_cases,  sum(cast (new_deaths as int)) as total_deaths, sum (cast(new_deaths as int))/sum (new_cases)*100 as DeathPercentage
From master..CovidDeathSheet
--where location like '%states%'
where continent not like ''
--group by date
order by 1,2

with PopasVac (continent, location, date, Population, new_vaccinations, RollingPeopleVaccinated)
as
(
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,sum(convert(int, vac.new_vaccinations)) over (partition by dea.Location order by dea.location,
dea.Date Rows unbounded preceding) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100

from master ..CovidDeathSheet dea
join master ..CovidVaccinations vac
 on  dea.location=vac.location
 and dea.date=vac.date
 where dea.continent not like ''
 --order by 2,3
 )
 Select *,  (RollingPeopleVaccinated/population)*100  from PopasVac



-- temp table
drop table if  exists  #PercentPopoulationVaccinated
Create table #PercentPopoulationVaccinated
(
Continent nvarchar(255),
location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric
)

select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,sum(convert(int, vac.new_vaccinations)) over (partition by dea.Location order by dea.location,
dea.Date Rows unbounded preceding) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100

from master ..CovidDeathSheet dea
join master ..CovidVaccinations vac
 on  dea.location=vac.location
 and dea.date=vac.date
 where dea.continent not like ''
 --order by 2,3
  Select *,  (RollingPeopleVaccinated/population)*100  from #PercentPopoulationVaccinated

  --Creating View to store data for later visualizations

  Create view PercentPopoulationVaccinated as 
  select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,sum(convert(int, vac.new_vaccinations)) over (partition by dea.Location order by dea.location,
dea.Date Rows unbounded preceding) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100

from master ..CovidDeathSheet dea
join master ..CovidVaccinations vac
 on  dea.location=vac.location
 and dea.date=vac.date
 where dea.continent not like ''
 --order by 2,3

 Select * from PercentPopoulationVaccinated