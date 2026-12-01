with emprunteur_join as (
    select
        se.dbt_scd_id,
        se.id_emprunteur,
        se.LB_CIVILITE_EMPRUNTEUR,
        se.LB_NOM_EMPRUNTEUR,
        se.LB_PRENOM_EMPRUNTEUR,
        se.DT_NAISSANCE_EMPRUNTEUR,
        se.LB_EMAIL_EMPRUNTEUR,
        se.CD_POSTAL_EMPRUNTEUR,
        se.CD_TYPE_EMPRUNTEUR,
        se.CD_STATUT_EMPRUNTEUR,
        te.cd_type_emprunteur   as te_cd,
        ste.cd_statut_emprunteur as ste_cd,
        cp.cd_postal            as cp_cd
    from {{ ref('snap_emprunteur') }} se
    left outer join {{ ref('dim_type_emprunteur') }} te
        on se.CD_TYPE_EMPRUNTEUR = te.cd_type_emprunteur
    left outer join {{ ref('dim_statut_emprunteur') }} ste
        on se.CD_STATUT_EMPRUNTEUR = ste.cd_statut_emprunteur
    left outer join {{ ref('dim_code_postal') }} cp
        on se.CD_POSTAL_EMPRUNTEUR = cp.cd_postal

    qualify row_number() over (
        partition by se.dbt_scd_id
        order by cp.cd_postal desc
    ) = 1
)

select
    id_emprunteur,
    LB_CIVILITE_EMPRUNTEUR,
    LB_NOM_EMPRUNTEUR,
    LB_PRENOM_EMPRUNTEUR,
    DT_NAISSANCE_EMPRUNTEUR,
    LB_EMAIL_EMPRUNTEUR,
    CD_POSTAL_EMPRUNTEUR,
    CD_TYPE_EMPRUNTEUR,
    CD_STATUT_EMPRUNTEUR,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when cp_cd  is null then 'missing code postal'
        when te_cd  is null then 'missing type emprunteur code'
        when ste_cd is null then 'missing statut emprunteur code'
    end as rejected_reason
from emprunteur_join
where cp_cd  is null
   or te_cd  is null
   or ste_cd is null