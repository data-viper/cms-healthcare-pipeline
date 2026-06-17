
    
    

select
    facility_id as unique_field,
    count(*) as n_records

from "airflow"."public_marts"."mart_hospital_scorecard"
where facility_id is not null
group by facility_id
having count(*) > 1


