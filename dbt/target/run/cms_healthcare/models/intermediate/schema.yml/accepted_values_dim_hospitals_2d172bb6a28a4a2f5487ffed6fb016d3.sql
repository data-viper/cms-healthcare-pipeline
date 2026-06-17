select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    

with all_values as (

    select
        us_region as value_field,
        count(*) as n_records

    from "airflow"."public_intermediate"."dim_hospitals"
    group by us_region

)

select *
from all_values
where value_field not in (
    'Northeast','Midwest','South','West','Other'
)



      
    ) dbt_internal_test