with pret_join as (
    select
        sp.dbt_scd_id,
        sp.ID_PRET,
        sp.DT_PRET,
        sp.MT_PRET,
        sp.NB_DUREE_REMBOURSEMENT,
        sp.TX_INTERET_PRET,
        sp.CD_TYPE_PRET,
        sp.ID_EMPRUNTEUR,
        sp.CD_STATUT_PRET,
        sp.CD_PERIODICITE_REMBOURSEMENT,
        tp.cd_type_pret                     as tp_cd,
        stp.cd_statut_pret                  as stp_cd,
        pr.cd_periodicite_remboursement     as pr_cd,
        de.id_dim_emprunteur                as de_id
    from {{ ref('snap_pret') }} sp
    left outer join {{ ref('dim_type_pret') }} tp
        on sp.CD_TYPE_PRET = tp.cd_type_pret
    left outer join {{ ref('dim_statut_pret') }} stp
        on sp.CD_STATUT_PRET = stp.cd_statut_pret
    left outer join {{ ref('dim_periodicite_remboursement') }} pr
        on sp.CD_PERIODICITE_REMBOURSEMENT = pr.cd_periodicite_remboursement
    left outer join {{ ref('dim_emprunteur') }} de
        on sp.ID_EMPRUNTEUR = de.id_emprunteur
        and (sp.DT_PRET < de.valid_to or de.valid_to is null)

    qualify row_number() over (
        partition by sp.dbt_scd_id
        order by de.valid_from desc
    ) = 1
)

select
    ID_PRET,
    DT_PRET,
    MT_PRET,
    NB_DUREE_REMBOURSEMENT,
    TX_INTERET_PRET,
    CD_TYPE_PRET,
    ID_EMPRUNTEUR,
    CD_STATUT_PRET,
    CD_PERIODICITE_REMBOURSEMENT,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when tp_cd  is null then 'missing type pret code'
        when stp_cd is null then 'missing statut pret code'
        when pr_cd  is null then 'missing periodicite code'
        when de_id  is null then 'missing emprunteur'
    end as rejected_reason
from pret_join
where tp_cd  is null
   or stp_cd is null
   or pr_cd  is null
   or de_id  is null