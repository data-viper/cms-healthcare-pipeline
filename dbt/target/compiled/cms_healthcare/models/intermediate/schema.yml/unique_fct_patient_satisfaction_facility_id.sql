
    
    

select
    facility_id as unique_field,
    count(*) as n_records

from "airflow"."public_intermediate"."fct_patient_satisfaction"
where facility_id is not null
group by facility_id
having count(*) > 1


