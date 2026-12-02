select 
row_number() over (order by sr.dbt_scd_id) as id_dim_remboursement,

sr.dbt_valid_from as valid_from,
sr.dbt_valid_to as valid_to,
case when sr.dbt_valid_to is null then 1 else 0 end as is_current_version,
ca.id_dim_calendar, 
sr.ID_REMBOURSEMENT,
sr.DT_REMBOURSEMENT,
sr.MT_REMBOURSE,
sr.MT_CAPITAL_PAYE,
sr.MT_INTERET_PAYE,
sr.CD_MODE_REMBOURSEMENT,
mr.LB_MODE_REMBOURSEMENT, 
sr.ID_PRET,


p.CD_TYPE_PRET, 
p.LB_TYPE_PRET,
p.LB_CIVILITE_EMPRUNTEUR, 
p.id_emprunteur,
p.LB_NOM_EMPRUNTEUR, 
p.LB_PRENOM_EMPRUNTEUR, 
p.DT_NAISSANCE_EMPRUNTEUR, 
p.LB_EMAIL_EMPRUNTEUR, 
p.CODE_POSTAL, 
p.CD_TYPE_EMPRUNTEUR as cd_type_emprunteur, 
p.LB_TYPE_EMPRUNTEUR as lb_type_emprunteur,
p.CD_STATUT_EMPRUNTEUR as cd_statut_emprunteur,
p.LB_STATUT_EMPRUNTEUR,
p.CD_STATUT_PRET,
p.LB_STATUT_PRET,
p.CD_PERIODICITE_REMBOURSEMENT,
p.LB_PERIODICITE_REMBOURSEMENT


from {{ref('snap_remboursement')}} sr 
left outer join {{ref('dim_mode_remboursement')}} mr on sr.CD_MODE_REMBOURSEMENT = mr.cd_mode_remboursement
left outer join {{ref('fact_pret')}} p on sr.ID_PRET = p.id_pret
left outer join  {{ref('dim_calendar')}} ca on sr.DT_REMBOURSEMENT = ca.dt_calendar
where mr.cd_mode_remboursement is not null
and p.id_dim_pret is not null