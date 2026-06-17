select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select cms_penalty_risk
from "airflow"."public_marts"."mart_hospital_scorecard"
where cms_penalty_risk is null



      
    ) dbt_internal_test