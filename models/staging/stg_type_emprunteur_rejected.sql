
   {{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
SELECT {{dbt_utils.generate_surrogate_key(['CD_TYPE_EMPRUNTEUR','LB_TYPE_EMPRUNTEUR' ,'rn']) }} as rejection_id,
    CD_TYPE_EMPRUNTEUR,
    LB_TYPE_EMPRUNTEUR,
    CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP()) AS rejected_at,
    CASE
        WHEN CD_TYPE_EMPRUNTEUR IS NULL THEN 'missing cd_type_emprunteur'
        WHEN LB_TYPE_EMPRUNTEUR IS NULL THEN 'missing lb_type_emprunteur'
        WHEN rn > 1 THEN 'deduplicate value'
    END AS rejected_reason
FROM {{ ref('_stg_type_emprunteur_deduplicated') }}
WHERE rn > 1
   OR CD_TYPE_EMPRUNTEUR IS NULL
   OR LB_TYPE_EMPRUNTEUR IS NULL

