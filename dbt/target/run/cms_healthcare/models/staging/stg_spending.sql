
  create view "airflow"."public_staging"."stg_spending__dbt_tmp"
    
    
  as (
    with source as (
    select * from raw_spending
),
renamed as (
    select
        cast(facility_id as varchar)                as facility_id,
        cast(facility_name as varchar)              as facility_name,
        cast(state as varchar)                      as state,
        cast(period as varchar)                     as period,
        cast(claim_type as varchar)                 as claim_type,
        cast(avg_spndg_per_ep_hospital as varchar)  as avg_spending_hospital,
        cast(avg_spndg_per_ep_national as varchar)  as avg_spending_national,
        cast(percent_of_spndg_hospital as varchar)  as pct_spending_hospital,
        current_timestamp                           as _loaded_at
    from source
    where facility_id is not null
)
select * from renamed
  );