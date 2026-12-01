WITH statut_pret AS (
    SELECT
        NULLIF(TRIM(UPPER(CD_STATUT_PRET)), '') AS CD_STATUT_PRET,
        NULLIF(TRIM(REGEXP_REPLACE(INITCAP(LB_STATUT_PRET), '\\s+', ' ')), '') AS LB_STATUT_PRET
    FROM {{ source('bronze', 'STATUT_PRET') }}
)

-- 2. Numérotation des doublons par CD_STATUT_PRET
SELECT
    *,
    ROW_NUMBER() OVER (
        PARTITION BY CD_STATUT_PRET
        ORDER BY LB_STATUT_PRET
    ) AS rn
FROM statut_pret