WITH type_emprunteur AS (
    SELECT
        NULLIF(TRIM(UPPER(CD_TYPE_EMPRUNTEUR)), '') AS CD_TYPE_EMPRUNTEUR,
        NULLIF(TRIM(REGEXP_REPLACE(INITCAP(LB_TYPE_EMPRUNTEUR), '\\s+', ' ')), '') AS LB_TYPE_EMPRUNTEUR
    FROM {{ source('bronze', 'TYPE_EMPRUNTEUR') }}
)

-- 2. Numérotation des doublons par CD_TYPE_EMPRUNTEUR
SELECT
    *,
    ROW_NUMBER() OVER (
        PARTITION BY CD_TYPE_EMPRUNTEUR
        ORDER BY LB_TYPE_EMPRUNTEUR
    ) AS rn
FROM type_emprunteur