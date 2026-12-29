create procedure mart.usp_AllocateResources
    @month date = '2026-11-01',
    @extra_visits int = 100
as
begin
    set nocount on;

    if @extra_visits is null or @extra_visits < 0
        throw 50010, 'Extra visits must be non-negative.', 1;

    set @month = datefromparts(year(@month),month(@month),1);

    with gaps as (
        select d.district_id, d.district_name,
            coalesce(sum(f.missed_days),0) as missed_days
        from dbo.Districts d
        left join mart.vw_FeedingRegularity f on d.district_id = f.district_id and f.survey_month = @month
        group by d.district_id, d.district_name
    ),
    totals as (
        select *, sum(missed_days) over () as total_gap
        from gaps
    ),
    targets as (
        select *,
            case when @extra_visits > total_gap then total_gap
                 else @extra_visits end as target_visits
        from totals
    ),
    quotas as (
        select *,
            coalesce(1.0 * target_visits * missed_days / nullif(total_gap,0),0) as exact_quota
        from targets
    ),
    allocation as (
        select *, cast(floor(exact_quota) as int) as base_visits,
            exact_quota - floor(exact_quota) as remainder
        from quotas
    ),
    ranked as (
        select *,
            target_visits - sum(base_visits) over () as remaining_visits,
            row_number() over (order by remainder desc, district_id) as remainder_rank
        from allocation
    ),
    final as (
        select *,
            base_visits + case when remainder_rank <= remaining_visits then 1 else 0 end as recommended_visits
        from ranked
    )
    select district_name, missed_days,
        round(100.0 * missed_days / nullif(total_gap,0),2) as allocation_share_pct,
        round(exact_quota,2) as exact_quota,
        recommended_visits,
        missed_days - recommended_visits as remaining_gap
    from final
    order by recommended_visits desc, district_name;
end;