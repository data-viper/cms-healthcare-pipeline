select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select score
from "airflow"."public_staging"."stg_readmissions"
where score is null



      
    ) dbt_internal_test