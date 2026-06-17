select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select facility_id
from "airflow"."public_marts"."mart_hospital_scorecard"
where facility_id is null



      
    ) dbt_internal_test