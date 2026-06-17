select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select state
from "airflow"."public_intermediate"."dim_hospitals"
where state is null



      
    ) dbt_internal_test