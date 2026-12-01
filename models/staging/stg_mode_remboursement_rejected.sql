 {{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
SELECT {{dbt_utils.generate_surrogate_key(['CD_MODE_REMBOURSEMENT','LB_MODE_REMBOURSEMENT','rn']) }} as rejection_id,

    CD_MODE_REMBOURSEMENT,
    LB_MODE_REMBOURSEMENT,
    CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP()) AS rejected_at,
    CASE
        WHEN CD_MODE_REMBOURSEMENT IS NULL THEN 'missing cd_mode_remboursement'
        WHEN LB_MODE_REMBOURSEMENT IS NULL THEN 'missing lb_mode_remboursement'
        WHEN rn > 1 THEN 'deduplicate value'
    END AS rejected_reason
FROM _stg_mode_remboursement_deduplicated
WHERE rn > 1
   OR CD_MODE_REMBOURSEMENT IS NULL
   OR LB_MODE_REMBOURSEMENT IS NULL