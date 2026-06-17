select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    

with all_values as (

    select
        satisfaction_tier as value_field,
        count(*) as n_records

    from "airflow"."public_intermediate"."fct_patient_satisfaction"
    group by satisfaction_tier

)

select *
from all_values
where value_field not in (
    'Excellent','Good','Fair','Poor'
)



      
    ) dbt_internal_test