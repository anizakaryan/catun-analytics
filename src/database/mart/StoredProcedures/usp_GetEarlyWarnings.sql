create procedure mart.usp_GetEarlyWarnings
    @month date = '2026-11-01',
    @z_threshold float = 2.5,
    @feeding_threshold decimal(5,2) = 70
as
begin
    set nocount on;

    set @month = datefromparts(year(@month),month(@month),1);

    -- Historical population growth statistics
    with population as (
        select *,
            avg(cast(growth_pct as float)) over (partition by district_id order by survey_month rows between 6 preceding and 1 preceding) as historical_mean,
            stdev(growth_pct) over (partition by district_id order by survey_month rows between 6 preceding and 1 preceding) as historical_std,
            count(growth_pct) over (partition by district_id order by survey_month rows between 6 preceding and 1 preceding) as observations
        from mart.vw_PopulationGrowth
    ),
    population_z as (
        select *,
            (growth_pct - historical_mean) / nullif(historical_std,0) as z_score
        from population
    ),

    -- Historical donation statistics
    funding as (
        select *,
            avg(cast(total_donations as float)) over (order by funding_month rows between 6 preceding and 1 preceding) as historical_mean,
            stdev(total_donations) over (order by funding_month rows between 6 preceding and 1 preceding) as historical_std,
            count(*) over (order by funding_month rows between 6 preceding and 1 preceding) as observations
        from mart.vw_MonthlyFunding
    ),
    funding_z as (
        select *,
            (total_donations - historical_mean) / nullif(historical_std,0) as z_score
        from funding
    ),

    -- Warning generation
    alerts as (
        select survey_month as alert_month, district_name,
            'Unusual population growth' as alert_type,
            'Population growth (%)' as subject,
            growth_pct as observed_value,
            historical_mean as reference_value,
            z_score,
            case when z_score >= @z_threshold + 1 then 'Critical' else 'Warning' end as severity
        from population_z
        where survey_month = @month and observations = 6 and z_score >= @z_threshold

        union all

        select funding_month, 'Organization-wide', 'Unusual donation decline',
            'Monthly donations (AMD)', total_donations, historical_mean, z_score,
            case when z_score <= -(@z_threshold + 1) then 'Critical' else 'Warning' end
        from funding_z
        where funding_month = @month and observations = 6 and z_score <= -@z_threshold

        union all

        select budget_month, district_name, 'Budget overrun',
            expense_category, actual_amount, allocated_amount, null,
            case when allocated_amount = 0 or utilization_pct >= 125 then 'Critical' else 'Warning' end
        from mart.vw_BudgetPerformance
        where budget_month = @month and budget_variance < 0

        union all

        select f.survey_month, d.district_name, 'Low feeding regularity',
            concat('Station ',f.facility_id), f.regularity_pct, @feeding_threshold, null,
            case when f.regularity_pct < 50 then 'Critical' else 'Warning' end
        from mart.vw_FeedingRegularity f
        join dbo.Districts d on f.district_id = d.district_id
        where f.survey_month = @month and f.regularity_pct < @feeding_threshold
    )
    select alert_month, district_name, alert_type, subject,
        round(observed_value,2) as observed_value,
        round(reference_value,2) as reference_value,
        round(z_score,2) as z_score, severity
    from alerts
    order by case when severity = 'Critical' then 1 else 2 end, alert_type, district_name;
end;