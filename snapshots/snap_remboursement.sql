{%- snapshot snap_remboursement %}
{{ 
    config(
    target_schema='silver',
    unique_key='ID_REMBOURSEMENT',
    strategy='check',
    check_cols=['DT_REMBOURSEMENT', 'MT_REMBOURSE', 'MT_CAPITAL_PAYE', 'MT_INTERET_PAYE', 'CD_MODE_REMBOURSEMENT', 'ID_PRET']
 )
 }}

select 
ID_REMBOURSEMENT,
DT_REMBOURSEMENT,
MT_REMBOURSE,
MT_CAPITAL_PAYE,
MT_INTERET_PAYE,
CD_MODE_REMBOURSEMENT,
ID_PRET
from {{ref('stg_remboursement')}}

{% endsnapshot %}