select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    

with all_values as (

    select
        ownership_category as value_field,
        count(*) as n_records

    from "airflow"."public_intermediate"."dim_hospitals"
    group by ownership_category

)

select *
from all_values
where value_field not in (
    'Government','Non-profit','For-profit','Other'
)



      
    ) dbt_internal_test