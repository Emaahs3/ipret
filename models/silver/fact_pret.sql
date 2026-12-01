select
row_number() over (order by sp.dbt_scd_id) as id_dim_pret,

sp.dbt_valid_from as valid_from,
sp.dbt_valid_to as valid_to,
case when sp.dbt_valid_to is null then 1 else 0 end as is_current_version,
ca.id_dim_calendar,
sp.ID_PRET,
sp.DT_PRET,
sp.MT_PRET,
sp.NB_DUREE_REMBOURSEMENT,
sp.TX_INTERET_PRET, 


tp.CD_TYPE_PRET, 
tp.LB_TYPE_PRET,
de.id_emprunteur,
de.LB_CIVILITE_EMPRUNTEUR, 
de.LB_NOM_EMPRUNTEUR, 
de.LB_PRENOM_EMPRUNTEUR, 
de.DT_NAISSANCE_EMPRUNTEUR, 
de.LB_EMAIL_EMPRUNTEUR, 
de.code_postal, 
de.CD_TYPE_EMPRUNTEUR, 
de.LB_TYPE_EMPRUNTEUR,
de.CD_STATUT_EMPRUNTEUR,
de.LB_STATUT_EMPRUNTEUR,
stp.CD_STATUT_PRET,
stp.LB_STATUT_PRET,
pr.CD_PERIODICITE_REMBOURSEMENT,
pr.LB_PERIODICITE_REMBOURSEMENT
from {{ref('snap_pret')}} sp
left outer join {{ref('dim_type_pret')}} tp on sp.CD_TYPE_PRET = tp.cd_type_pret
left outer join {{ref('dim_statut_pret')}} stp on sp.CD_STATUT_PRET = stp.cd_statut_pret
left outer join {{ref('dim_periodicite_remboursement')}} pr on sp.CD_PERIODICITE_REMBOURSEMENT = pr.cd_periodicite_remboursement
left outer join {{ref('dim_emprunteur')}} de on sp.ID_EMPRUNTEUR = de.id_dim_emprunteur
left outer join  {{ref('dim_calendar')}} ca on sp.DT_PRET = ca.dt_calendar

where stp.cd_statut_pret is not null
and tp.cd_type_pret is not null   
and pr.cd_periodicite_remboursement is not null 
and de.id_dim_emprunteur is not null 