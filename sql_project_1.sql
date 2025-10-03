select *
from portfolio_project..CovidDeaths
order by 3,4


select *
from portfolio_project..CovidVaccinations
order by 3,4


select location,date,total_cases,new_cases,total_deaths,population
from portfolio_project..CovidDeaths
order by 1,2




-- looking at total cases VS total deaths:
select location,date,total_cases,total_deaths,population,round((total_deaths/total_cases)*100,2) as deathPercentage
from portfolio_project..CovidDeaths
where location like '%States'
order by 1,2

-- looking at total cases VS population
select location,date,total_cases,population,round((total_cases/population)*100,2) as Pop_Percentage
from portfolio_project..CovidDeaths
where location like '%States'
order by 1,2

--looking at countries with highest infection rate compared to population

select location,population,max(total_cases) as Highest_inf_coun,max(round((total_cases/population)*100,2)) as Pop_Percentage_inf
from portfolio_project..CovidDeaths
group by location,population
order by Pop_Percentage_inf desc

-- showing countries with highest death count per population
select location,max(total_deaths) as total_death_count
from portfolio_project..CovidDeaths
where continent is not null
group by location
order by total_death_count desc

--lets break down things by continent
select location,max(total_deaths) as total_death_count
from portfolio_project..CovidDeaths
where continent is  null
group by location
order by total_death_count desc



--global numbers
select sum(new_cases) as total_cases,sum(new_deaths) as total_deaths,round(sum(new_deaths)/sum(new_cases)*100,2) as newdeathPercentage
from portfolio_project..CovidDeaths
where continent is not null
--group by date
order by 1,2


-- looking at total population VS vaccination

select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
sum(vac.new_vaccinations) over (partition  by dea.location order by dea.location,dea.date) as rollingpeoplevaccinated
 from portfolio_project..CovidDeaths dea 
join portfolio_project..CovidVaccinations vac
on dea.location=vac.location
and dea.date=vac.date
where dea.continent is not null
order by 2,3


with popVSvac ( continent,location,date,population,new_vaccinations,rollingpeoplevaccinated)
as (
select dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
sum(vac.new_vaccinations) over (partition  by dea.location order by dea.location,dea.date) as rollingpeoplevaccinated
 from portfolio_project..CovidDeaths dea 
join portfolio_project..CovidVaccinations vac
on dea.location=vac.location
and dea.date=vac.date
where dea.continent is not null
--order by 2,3

)


Select *, (RollingPeopleVaccinated/Population)*100
From PopvsVac




DROP Table if exists #PercentPopulationVaccinated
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
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location, dea.Date) as RollingPeopleVaccinated
--, (RollingPeopleVaccinated/population)*100
From portfolio_project..CovidDeaths dea
Join portfolio_project..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
--where dea.continent is not null 
--order by 2,3

Select *, (RollingPeopleVaccinated/Population)*100
From #PercentPopulationVaccinated


Create View PercentPopulationVaccinated as
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location, dea.Date) as RollingPeopleVaccinated
--, (RollingPeopleVaccinated/population)*100
From portfolio_project..CovidDeaths dea
Join portfolio_project..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null 

