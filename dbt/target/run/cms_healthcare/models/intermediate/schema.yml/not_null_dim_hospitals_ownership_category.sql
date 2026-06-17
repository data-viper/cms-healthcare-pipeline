select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select ownership_category
from "airflow"."public_intermediate"."dim_hospitals"
where ownership_category is null



      
    ) dbt_internal_test