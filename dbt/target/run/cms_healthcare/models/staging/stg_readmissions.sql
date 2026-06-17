
  create view "airflow"."public_staging"."stg_readmissions__dbt_tmp"
    
    
  as (
    with source as (
    select * from raw_readmissions
),
renamed as (
    select
        cast(facility_id as varchar)            as facility_id,
        cast(facility_name as varchar)          as facility_name,
        cast(state as varchar)                  as state,
        cast(measure_id as varchar)             as measure_id,
        cast(compared_to_national as varchar)   as compared_to_national,
        cast(score as varchar)                  as score_raw,
        current_timestamp                       as _loaded_at
    from source
    where measure_id like 'READM_30%'
    and facility_id is not null
)
select * from renamed
  );