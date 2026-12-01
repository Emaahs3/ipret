select 
row_number() over (order by se.dbt_scd_id) as id_dim_emprunteur,

se.dbt_valid_from as valid_from,
se.dbt_valid_to as valid_to,
case when se.dbt_valid_to is null then 1 else 0 end as is_current_version,
  
se.id_emprunteur,
se.LB_CIVILITE_EMPRUNTEUR, 
se.LB_NOM_EMPRUNTEUR, 
se.LB_PRENOM_EMPRUNTEUR, 
se.DT_NAISSANCE_EMPRUNTEUR, 
se.LB_EMAIL_EMPRUNTEUR, 
se.CD_POSTAL_EMPRUNTEUR as code_postal, 
te.CD_TYPE_EMPRUNTEUR as cd_type_emprunteur, 
te.LB_TYPE_EMPRUNTEUR as lb_type_emprunteur,
ste.CD_STATUT_EMPRUNTEUR as cd_statut_emprunteur,
ste.LB_STATUT_EMPRUNTEUR as lb_statut_emprunteur
from  {{ref('snap_emprunteur')}} se 
    left outer join {{ref('dim_type_emprunteur')}} te on se.cd_type_emprunteur = te.cd_type_emprunteur
    left outer join {{ref('dim_statut_emprunteur')}} ste on se.cd_statut_emprunteur = ste.cd_statut_emprunteur
    left outer join {{ref('dim_code_postal')}} cp on se.CD_POSTAL_EMPRUNTEUR = cp.cd_postal
where cp.cd_postal is not null
and te.cd_type_emprunteur is not null
and se.cd_statut_emprunteur is not null 