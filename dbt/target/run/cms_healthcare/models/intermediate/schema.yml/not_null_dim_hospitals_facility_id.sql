select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select facility_id
from "airflow"."public_intermediate"."dim_hospitals"
where facility_id is null



      
    ) dbt_internal_test