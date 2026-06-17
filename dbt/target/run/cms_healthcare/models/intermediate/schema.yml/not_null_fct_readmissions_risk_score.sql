select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select risk_score
from "airflow"."public_intermediate"."fct_readmissions"
where risk_score is null



      
    ) dbt_internal_test