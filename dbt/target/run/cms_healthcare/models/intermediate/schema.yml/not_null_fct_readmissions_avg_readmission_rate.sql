select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select avg_readmission_rate
from "airflow"."public_intermediate"."fct_readmissions"
where avg_readmission_rate is null



      
    ) dbt_internal_test