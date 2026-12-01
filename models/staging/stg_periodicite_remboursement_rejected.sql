 {{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
SELECT {{dbt_utils.generate_surrogate_key(['CD_PERIODICITE_REMBOURSEMENT','LB_PERIODICITE_REMBOURSEMENT','rn']) }} as rejection_id,
    CD_PERIODICITE_REMBOURSEMENT,
    LB_PERIODICITE_REMBOURSEMENT,
    CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP()) AS rejected_at,
    CASE
        WHEN CD_PERIODICITE_REMBOURSEMENT IS NULL THEN 'missing cd_periodicite_remboursement'
        WHEN LB_PERIODICITE_REMBOURSEMENT IS NULL THEN 'missing lb_periodicite_remboursement'
        WHEN rn > 1 THEN 'deduplicate value'
    END AS rejected_reason
FROM {{ ref('_stg_periodicite_remboursement_deduplicated') }}
WHERE rn > 1
   OR CD_PERIODICITE_REMBOURSEMENT IS NULL
   OR LB_PERIODICITE_REMBOURSEMENT IS NULL