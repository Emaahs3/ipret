   {{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
SELECT {{dbt_utils.generate_surrogate_key(['CD_STATUT_PRET','LB_STATUT_PRET' ,'rn']) }} as rejection_id,
    CD_STATUT_PRET,
    LB_STATUT_PRET,
    CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP()) AS rejected_at,
    CASE
        WHEN CD_STATUT_PRET IS NULL THEN 'missing cd_statut_pret'
        WHEN LB_STATUT_PRET IS NULL THEN 'missing lb_statut_pret'
        WHEN rn > 1 THEN 'deduplicate value'
    END AS rejected_reason
FROM {{ ref('_stg_statut_pret_deduplicated') }}
WHERE rn > 1
   OR CD_STATUT_PRET IS NULL
   OR LB_STATUT_PRET IS NULL

