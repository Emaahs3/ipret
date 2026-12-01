   {{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
SELECT {{dbt_utils.generate_surrogate_key(['ID_REMBOURSEMENT','DT_REMBOURSEMENT','MT_REMBOURSE' ,'rn']) }} as rejection_id,

    ID_REMBOURSEMENT,
    DT_REMBOURSEMENT,
    MT_REMBOURSE,
    MT_CAPITAL_PAYE,
    MT_INTERET_PAYE,
    CD_MODE_REMBOURSEMENT,
    ID_PRET,
    CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP()) AS rejected_at,
    CASE
        WHEN ID_REMBOURSEMENT IS NULL THEN 'missing id_remboursement'
        WHEN MT_REMBOURSE IS NULL OR MT_REMBOURSE <= 0 THEN 'invalid or missing mt_rembourse'
        WHEN MT_CAPITAL_PAYE IS NULL OR MT_CAPITAL_PAYE < 0 THEN 'invalid or missing mt_capital_paye'
        WHEN MT_INTERET_PAYE IS NULL OR MT_INTERET_PAYE < 0 THEN 'invalid or missing mt_interet_paye'
        WHEN CD_MODE_REMBOURSEMENT IS NULL THEN 'missing cd_mode_remboursement'
        WHEN ID_PRET IS NULL THEN 'missing id_pret'
        WHEN rn > 1 THEN 'deduplicate value'
    END AS rejected_reason
FROM {{ ref('_stg_remboursement_deduplicated') }}
WHERE rn > 1
   OR ID_REMBOURSEMENT IS NULL
   OR MT_REMBOURSE IS NULL OR MT_REMBOURSE <= 0
   OR MT_CAPITAL_PAYE IS NULL OR MT_CAPITAL_PAYE < 0
   OR MT_INTERET_PAYE IS NULL OR MT_INTERET_PAYE < 0
   OR CD_MODE_REMBOURSEMENT IS NULL
   OR ID_PRET IS NULL