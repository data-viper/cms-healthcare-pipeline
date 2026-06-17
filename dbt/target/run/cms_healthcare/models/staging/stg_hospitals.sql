
  create view "airflow"."public_staging"."stg_hospitals__dbt_tmp"
    
    
  as (
    with source as (
    select * from raw_hospital_general
),
renamed as (
    select
        cast(facility_id as varchar)            as facility_id,
        cast(facility_name as varchar)          as facility_name,
        cast(state as varchar)                  as state,
        cast(hospital_type as varchar)          as hospital_type,
        cast(hospital_ownership as varchar)     as hospital_ownership,
        cast(emergency_services as varchar)     as emergency_services,
        cast(hospital_overall_rating as varchar) as overall_star_rating,
        current_timestamp                       as _loaded_at
    from source
)
select * from renamed where facility_id is not null
  );