{%- snapshot snap_pret %}
{{ 
    config(
    target_schema='silver',
    unique_key='ID_PRET',
    strategy='check',
    check_cols=['DT_PRET', 'MT_PRET', 'NB_DUREE_REMBOURSEMENT', 'TX_INTERET_PRET', 'CD_TYPE_PRET', 'ID_EMPRUNTEUR', 'CD_STATUT_PRET', 'CD_PERIODICITE_REMBOURSEMENT']
 )
 }}
select 
ID_PRET,
DT_PRET,
MT_PRET,
NB_DUREE_REMBOURSEMENT,
TX_INTERET_PRET, 
CD_TYPE_PRET, 
ID_EMPRUNTEUR,
CD_STATUT_PRET,
CD_PERIODICITE_REMBOURSEMENT
from {{ref('stg_pret')}}

{% endsnapshot %}