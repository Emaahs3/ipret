
   {{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
SELECT {{dbt_utils.generate_surrogate_key(['CD_STATUT_EMPRUNTEUR','LB_STATUT_EMPRUNTEUR' ,'rn']) }} as rejection_id,

    CD_STATUT_EMPRUNTEUR,
    LB_STATUT_EMPRUNTEUR,
    CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP()) AS rejected_at,
    CASE
        WHEN CD_STATUT_EMPRUNTEUR IS NULL THEN 'missing cd_statut_emprunteur'
        WHEN LB_STATUT_EMPRUNTEUR IS NULL THEN 'missing lb_statut_emprunteur'
        WHEN rn > 1 THEN 'deduplicate value'
    END AS rejected_reason
FROM {{ ref('_stg_statut_emprunteur_deduplicated') }}
WHERE rn > 1
   OR CD_STATUT_EMPRUNTEUR IS NULL
   OR LB_STATUT_EMPRUNTEUR IS NULL