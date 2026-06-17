
  create view "airflow"."public_staging"."stg_hcahps__dbt_tmp"
    
    
  as (
    with source as (
    select * from raw_hcahps
),
renamed as (
    select
        cast(facility_id as varchar)                    as facility_id,
        cast(facility_name as varchar)                  as facility_name,
        cast(state as varchar)                          as state,
        cast(hcahps_measure_id as varchar)              as measure_id,
        cast(patient_survey_star_rating as varchar)     as star_rating_raw,
        cast(hcahps_answer_percent as varchar)          as answer_percent_raw,
        current_timestamp                               as _loaded_at
    from source
    where facility_id is not null
)
select * from renamed
  );