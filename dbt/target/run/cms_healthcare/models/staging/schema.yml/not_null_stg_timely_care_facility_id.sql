select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select facility_id
from "airflow"."public_staging"."stg_timely_care"
where facility_id is null



      
    ) dbt_internal_test