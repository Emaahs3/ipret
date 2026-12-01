with remboursement_join as (
    select
        sr.dbt_scd_id,
        sr.ID_REMBOURSEMENT,
        sr.ID_PRET,
        sr.DT_REMBOURSEMENT,
        sr.CD_MODE_REMBOURSEMENT,
        sr.MT_REMBOURSE,
        sr.MT_CAPITAL_PAYE,
        sr.MT_INTERET_PAYE,
        sr.dbt_valid_from,
        sr.dbt_valid_to,
        mr.cd_mode_remboursement as mr_cd_mode,
        p.id_dim_pret
    from {{ ref('snap_remboursement') }} sr
    left outer join {{ ref('dim_mode_remboursement') }} mr
        on sr.CD_MODE_REMBOURSEMENT = mr.cd_mode_remboursement
    left outer join {{ ref('fact_pret') }} p
        on sr.ID_PRET = p.id_pret

    qualify row_number() over (
        partition by sr.dbt_scd_id
        order by p.id_dim_pret desc
    ) = 1
)

select
    ID_REMBOURSEMENT,
    ID_PRET,
    DT_REMBOURSEMENT,
    CD_MODE_REMBOURSEMENT,
    MT_REMBOURSE,
    MT_CAPITAL_PAYE,
    MT_INTERET_PAYE,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when mr_cd_mode is null and id_dim_pret is null then 'missing mode and loan'
        when mr_cd_mode is null then 'missing mode remboursement code'
        when id_dim_pret is null then 'missing loan (orphan remboursement)'
    end as rejected_reason
from remboursement_join
where mr_cd_mode is null
   or id_dim_pret is null