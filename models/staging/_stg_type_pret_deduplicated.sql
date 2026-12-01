WITH type_pret AS (
    SELECT
        NULLIF(TRIM(UPPER(CD_TYPE_PRET)), '') AS CD_TYPE_PRET,
        NULLIF(TRIM(REGEXP_REPLACE(INITCAP(LB_TYPE_PRET), '\\s+', ' ')), '') AS LB_TYPE_PRET
    FROM {{ source('bronze', 'TYPE_PRET') }}
)

-- 2. Numérotation des doublons par CD_TYPE_PRET
SELECT
    *,
    ROW_NUMBER() OVER (
        PARTITION BY CD_TYPE_PRET
        ORDER BY LB_TYPE_PRET
    ) AS rn
FROM type_pret
