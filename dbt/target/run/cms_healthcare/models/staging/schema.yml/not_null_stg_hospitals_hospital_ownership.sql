select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select hospital_ownership
from "airflow"."public_staging"."stg_hospitals"
where hospital_ownership is null



      
    ) dbt_internal_test