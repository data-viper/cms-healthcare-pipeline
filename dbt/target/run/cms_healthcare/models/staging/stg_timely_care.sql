
  create view "airflow"."public_staging"."stg_timely_care__dbt_tmp"
    
    
  as (
    with source as (
    select * from raw_timely_care
),
renamed as (
    select
        cast(facility_id as varchar)    as facility_id,
        cast(facility_name as varchar)  as facility_name,
        cast(state as varchar)          as state,
        cast(measure_id as varchar)     as measure_id,
        cast(measure_name as varchar)   as measure_name,
        cast(score as varchar)          as score_raw,
        current_timestamp               as _loaded_at
    from source
    where facility_id is not null
)
select * from renamed
  );