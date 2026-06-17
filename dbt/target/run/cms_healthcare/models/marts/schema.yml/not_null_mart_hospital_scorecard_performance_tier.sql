select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select performance_tier
from "airflow"."public_marts"."mart_hospital_scorecard"
where performance_tier is null



      
    ) dbt_internal_test