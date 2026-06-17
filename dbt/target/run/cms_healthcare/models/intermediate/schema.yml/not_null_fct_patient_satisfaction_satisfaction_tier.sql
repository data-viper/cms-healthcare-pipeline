select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select satisfaction_tier
from "airflow"."public_intermediate"."fct_patient_satisfaction"
where satisfaction_tier is null



      
    ) dbt_internal_test