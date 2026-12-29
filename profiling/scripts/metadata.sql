use Catun;

;with metadata as (
    select table_name, column_name, is_nullable, ordinal_position,
        case
            when data_type in ('varchar', 'nvarchar') then concat(data_type,'(',character_maximum_length,')')
            when data_type = 'decimal' then concat(data_type,'(',numeric_precision,',',numeric_scale,')')
            when data_type = 'datetime2' then concat(data_type,'(',datetime_precision,')')
            else data_type
        end as data_type
    from information_schema.columns
    where table_schema = 'dbo'
),
keys_info as (
    select k.table_name, k.column_name, string_agg(t.constraint_type, ', ') as key_type
    from information_schema.key_column_usage k
    join information_schema.table_constraints t on t.constraint_name = k.constraint_name and t.constraint_schema = k.constraint_schema and t.table_name = k.table_name and t.table_schema = k.table_schema
    where k.table_schema = 'dbo'
    group by k.table_name, k.column_name
)
select m.table_name, m.column_name, m.data_type, m.is_nullable, k.key_type
from metadata m
left join keys_info k on m.table_name = k.table_name and m.column_name = k.column_name
order by m.table_name, m.ordinal_position;