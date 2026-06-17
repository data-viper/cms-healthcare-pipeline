
  
    

  create  table "airflow"."public_marts"."mart_hospital_scorecard__dbt_tmp"
  
  
    as
  
  (
    with hospitals as (
    select * from "airflow"."public_intermediate"."dim_hospitals"
),
readmissions as (
    select * from "airflow"."public_intermediate"."fct_readmissions"
),
satisfaction as (
    select * from "airflow"."public_intermediate"."fct_patient_satisfaction"
),
spending as (
    select
        facility_id,
        avg(case
            when avg_spending_hospital in ('Not Available','N/A','') then null
            else cast(avg_spending_hospital as double precision)
        end) as avg_spending_hospital,
        avg(case
            when avg_spending_national in ('Not Available','N/A','') then null
            else cast(avg_spending_national as double precision)
        end) as avg_spending_national
    from "airflow"."public_staging"."stg_spending"
    group by facility_id
),
joined as (
    select
        h.facility_id,
        h.facility_name,
        h.state,
        h.hospital_type,
        h.hospital_ownership,
        h.ownership_category,
        h.emergency_services,
        h.overall_star_rating,
        r.avg_readmission_rate,
        r.risk_score                            as readmission_risk_score,
        r.risk_tier                             as readmission_risk_tier,
        r.national_avg                          as national_avg_readmission,
        r.readm_ami,
        r.readm_heart_failure,
        r.readm_pneumonia,
        r.readm_copd,
        r.readm_hip_knee,
        r.readm_cabg,
        s.avg_satisfaction_rating,
        s.satisfaction_tier,
        s.national_avg_satisfaction,
        sp.avg_spending_hospital,
        sp.avg_spending_national
    from hospitals h
    left join readmissions  r  on h.facility_id = r.facility_id
    left join satisfaction  s  on h.facility_id = s.facility_id
    left join spending      sp on h.facility_id = sp.facility_id
),
scored as (
    select
        *,
        round(cast(
            coalesce(100 - readmission_risk_score, 50) * 0.50
            + coalesce(((avg_satisfaction_rating - 1) / 4) * 100, 50) * 0.30
            + 50 * 0.20
        as numeric), 1)                         as composite_score,
        case
            when readmission_risk_score > 75 then true
            else false
        end                                     as cms_penalty_risk,
        case
            when readmission_risk_score > 85 then 3.0
            when readmission_risk_score > 75 then 2.0
            when readmission_risk_score > 65 then 1.0
            else 0.0
        end                                     as estimated_penalty_pct
    from joined
),
final as (
    select
        *,
        rank() over (
            partition by state
            order by composite_score desc nulls last
        )                                       as state_rank,
        rank() over (
            order by composite_score desc nulls last
        )                                       as national_rank,
        case
            when composite_score >= 75 then 'Top performer'
            when composite_score >= 55 then 'Above average'
            when composite_score >= 40 then 'Below average'
            else 'Needs improvement'
        end                                     as performance_tier,
        current_timestamp                       as _last_updated
    from scored
)
select * from final
  );
  