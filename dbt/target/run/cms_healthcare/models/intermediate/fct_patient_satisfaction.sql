
  
    

  create  table "airflow"."public_intermediate"."fct_patient_satisfaction__dbt_tmp"
  
  
    as
  
  (
    with hcahps as (
    select
        facility_id,
        measure_id,
        case
            when star_rating_raw is null then null
            when trim(star_rating_raw) in ('Not Available','N/A','','Not Applicable') then null
            else cast(star_rating_raw as double precision)
        end as star_rating
    from "airflow"."public_staging"."stg_hcahps"
),
hospital_satisfaction as (
    select
        facility_id,
        avg(star_rating)                as avg_satisfaction_rating,
        count(distinct measure_id)      as measures_reported
    from hcahps
    where star_rating is not null
    group by facility_id
),
with_rank as (
    select
        *,
        avg(avg_satisfaction_rating) over () as national_avg_satisfaction,
        case
            when avg_satisfaction_rating >= 4.5 then 'Excellent'
            when avg_satisfaction_rating >= 3.5 then 'Good'
            when avg_satisfaction_rating >= 2.5 then 'Fair'
            else 'Poor'
        end as satisfaction_tier
    from hospital_satisfaction
)
select * from with_rank
  );
  