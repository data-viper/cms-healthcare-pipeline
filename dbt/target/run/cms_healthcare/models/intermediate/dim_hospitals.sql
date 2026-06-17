
  
    

  create  table "airflow"."public_intermediate"."dim_hospitals__dbt_tmp"
  
  
    as
  
  (
    with hospitals as (
    select * from "airflow"."public_staging"."stg_hospitals"
),
enriched as (
    select
        facility_id,
        facility_name,
        state,
        hospital_type,
        hospital_ownership,
        case
            when hospital_ownership ilike '%government%'
              or hospital_ownership ilike '%federal%'
              or hospital_ownership ilike '%state%'
            then 'Government'
            when hospital_ownership ilike '%non-profit%'
              or hospital_ownership ilike '%voluntary%'
            then 'Non-profit'
            when hospital_ownership ilike '%proprietary%'
              or hospital_ownership ilike '%for profit%'
            then 'For-profit'
            else 'Other'
        end as ownership_category,
        emergency_services,
        case
            when overall_star_rating in ('Not Available','N/A','')
            then null
            else cast(overall_star_rating as integer)
        end as overall_star_rating,
        _loaded_at
    from hospitals
)
select * from enriched
  );
  