
  
    

  create  table "airflow"."public_intermediate"."fct_readmissions__dbt_tmp"
  
  
    as
  
  (
    with readmissions as (
    select
        facility_id,
        measure_id,
        case
            when score_raw in ('Not Available','N/A','')
            then null
            else cast(score_raw as double precision)
        end as score
    from "airflow"."public_staging"."stg_readmissions"
),
hospital_readmissions as (
    select
        facility_id,
        avg(score)                                          as avg_readmission_rate,
        count(distinct measure_id)                          as measures_reported,
        avg(case when measure_id='READM_30_AMI' then score end)      as readm_ami,
        avg(case when measure_id='READM_30_HF' then score end)       as readm_heart_failure,
        avg(case when measure_id='READM_30_PN' then score end)       as readm_pneumonia,
        avg(case when measure_id='READM_30_COPD' then score end)     as readm_copd,
        avg(case when measure_id='READM_30_HIP_KNEE' then score end) as readm_hip_knee,
        avg(case when measure_id='READM_30_CABG' then score end)     as readm_cabg
    from readmissions
    where score is not null
    group by facility_id
),
with_stats as (
    select
        *,
        avg(avg_readmission_rate) over ()        as national_avg,
        stddev(avg_readmission_rate) over ()     as national_std
    from hospital_readmissions
),
risk_scored as (
    select
        *,
        round(cast(
            least(greatest(
                ((avg_readmission_rate - national_avg)
                / nullif(national_std, 0) + 3) / 6 * 100,
            0), 100) as numeric), 1)             as risk_score,
        case
            when (avg_readmission_rate - national_avg)
                 / nullif(national_std, 0) >= 1.0 then 'High risk'
            when (avg_readmission_rate - national_avg)
                 / nullif(national_std, 0) >= 0.0 then 'Moderate risk'
            when (avg_readmission_rate - national_avg)
                 / nullif(national_std, 0) >= -1.0 then 'Low risk'
            else 'Excellent'
        end                                      as risk_tier
    from with_stats
)
select * from risk_scored
  );
  