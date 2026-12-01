{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}


SELECT {{dbt_utils.generate_surrogate_key(['ID_EMPRUNTEUR','LB_CIVILITE_EMPRUNTEUR', 'LB_NOM_EMPRUNTEUR','LB_PRENOM_EMPRUNTEUR','DT_NAISSANCE_EMPRUNTEUR','LB_EMAIL_EMPRUNTEUR','CD_POSTAL_EMPRUNTEUR','CD_TYPE_EMPRUNTEUR','CD_STATUT_EMPRUNTEUR','rn']) }} as rejection_id,

    ID_EMPRUNTEUR,
    LB_CIVILITE_EMPRUNTEUR,
    LB_NOM_EMPRUNTEUR,
    LB_PRENOM_EMPRUNTEUR,
    DT_NAISSANCE_EMPRUNTEUR,
    LB_EMAIL_EMPRUNTEUR,
    CD_POSTAL_EMPRUNTEUR,
    CD_TYPE_EMPRUNTEUR,
    CD_STATUT_EMPRUNTEUR,
    CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP()) AS rejected_at,
    CASE
        WHEN ID_EMPRUNTEUR IS NULL THEN 'missing id_emprunteur'
        WHEN LB_NOM_EMPRUNTEUR IS NULL THEN 'missing lb_nom_emprunteur'
        WHEN LB_PRENOM_EMPRUNTEUR IS NULL THEN 'missing lb_prenom_emprunteur'
        WHEN CD_TYPE_EMPRUNTEUR IS NULL THEN 'missing cd_type_emprunteur'
        WHEN CD_STATUT_EMPRUNTEUR IS NULL THEN 'missing cd_statut_emprunteur'
        WHEN rn > 1 THEN 'deduplicate value'
    END AS rejected_reason
FROM bronze._stg_emprunteur_deduplicated
WHERE rn > 1
   OR ID_EMPRUNTEUR IS NULL
   OR LB_NOM_EMPRUNTEUR IS NULL
   OR LB_PRENOM_EMPRUNTEUR IS NULL
   OR CD_TYPE_EMPRUNTEUR IS NULL
   OR CD_STATUT_EMPRUNTEUR IS NULL