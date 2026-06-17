select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select avg_satisfaction_rating
from "airflow"."public_intermediate"."fct_patient_satisfaction"
where avg_satisfaction_rating is null



      
    ) dbt_internal_test