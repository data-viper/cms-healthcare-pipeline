select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select us_region
from "airflow"."public_intermediate"."dim_hospitals"
where us_region is null



      
    ) dbt_internal_test