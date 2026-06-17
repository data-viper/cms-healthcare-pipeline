select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select spending_ratio
from "airflow"."public_staging"."stg_spending"
where spending_ratio is null



      
    ) dbt_internal_test