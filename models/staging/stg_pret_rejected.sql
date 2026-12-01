
 {{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}
SELECT {{dbt_utils.generate_surrogate_key(['ID_PRET','DT_PRET','MT_PRET','NB_DUREE_REMBOURSEMENT','rn']) }} as rejection_id,

    ID_PRET,
    DT_PRET,
    MT_PRET,
    NB_DUREE_REMBOURSEMENT,
    TX_INTERET_PRET,
    CD_TYPE_PRET,
    ID_EMPRUNTEUR,
    CD_STATUT_PRET,
    CD_PERIODICITE_REMBOURSEMENT,
    CONVERT_TIMEZONE('Europe/Paris', CURRENT_TIMESTAMP()) AS rejected_at,
    CASE
        WHEN ID_PRET IS NULL THEN 'missing id_pret'
        WHEN MT_PRET IS NULL OR MT_PRET <= 0 THEN 'invalid or missing mt_pret'
        WHEN NB_DUREE_REMBOURSEMENT IS NULL OR NB_DUREE_REMBOURSEMENT <= 0 THEN 'invalid or missing nb_duree_remboursement'
        WHEN TX_INTERET_PRET IS NULL OR TX_INTERET_PRET < 0 THEN 'invalid or missing tx_interet_pret'
        WHEN CD_TYPE_PRET IS NULL THEN 'missing cd_type_pret'
        WHEN ID_EMPRUNTEUR IS NULL THEN 'missing id_emprunteur'
        WHEN CD_STATUT_PRET IS NULL THEN 'missing cd_statut_pret'
        WHEN CD_PERIODICITE_REMBOURSEMENT IS NULL THEN 'missing cd_periodicite_remboursement'
        WHEN rn > 1 THEN 'deduplicate value'
    END AS rejected_reason
FROM _stg_pret_deduplicated
WHERE rn > 1
   OR ID_PRET IS NULL
   OR MT_PRET IS NULL OR MT_PRET <= 0
   OR NB_DUREE_REMBOURSEMENT IS NULL OR NB_DUREE_REMBOURSEMENT <= 0
   OR TX_INTERET_PRET IS NULL OR TX_INTERET_PRET < 0
   OR CD_TYPE_PRET IS NULL
   OR ID_EMPRUNTEUR IS NULL
   OR CD_STATUT_PRET IS NULL
   OR CD_PERIODICITE_REMBOURSEMENT IS NULL