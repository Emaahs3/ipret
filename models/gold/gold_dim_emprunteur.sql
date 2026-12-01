{{config (alias='dim_emprunteur')}}

with geographic_area as
  (  
  select 
    cp.id_dim_postal_code,
    cp.cd_postal,
    cp.postal_commune_name,
    d.cd_department,
    d.department_name,
    r.cd_region,
    r.region_name,
    c.cd_country,
    c.lib_country
    
    from {{ref('dim_code_postal')}} cp
    inner join {{ref('dim_departement')}} d
        on cp.id_dim_department = d.id_dim_department
    inner join {{ref('dim_region')}} r       
    on d.id_dim_region = r.id_dim_region

    inner join {{ref('dim_country')}} c
        on c.id_dim_country = r.id_dim_country
   ) 

select 
    
e.id_emprunteur,
e.valid_from,
e.valid_to,
e.LB_CIVILITE_EMPRUNTEUR, 
e.LB_NOM_EMPRUNTEUR, 
e.LB_PRENOM_EMPRUNTEUR, 
e.DT_NAISSANCE_EMPRUNTEUR, 
e.LB_EMAIL_EMPRUNTEUR, 
se.CD_STATUT_EMPRUNTEUR,
se.lb_statut_emprunteur,
te.cd_type_emprunteur,
te.lb_type_emprunteur,
g.id_dim_postal_code,
g.cd_postal,
g.postal_commune_name,
g.cd_department,
g.department_name,
g.cd_region,
g.region_name,
g.cd_country,
g.lib_country

    
    from {{ref('dim_emprunteur')}} e
    inner join {{ref('dim_type_emprunteur')}}   te
        on e.cd_type_emprunteur = te.cd_type_emprunteur
    inner join {{ref('dim_statut_emprunteur')}}  se
        on e.cd_statut_emprunteur = se.cd_statut_emprunteur
    inner join geographic_area  g
        on e.code_postal = g.cd_postal  
    