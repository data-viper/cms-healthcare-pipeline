
    
    

with all_values as (

    select
        risk_tier as value_field,
        count(*) as n_records

    from "airflow"."public_intermediate"."fct_readmissions"
    group by risk_tier

)

select *
from all_values
where value_field not in (
    'High risk','Moderate risk','Low risk','Excellent'
)


