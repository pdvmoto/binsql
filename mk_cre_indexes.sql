
column nr_sqls_using      format 99,999,999
column nr_plans           format 99,999,999
column owner       format A10
column table_name  format A32
column index_name  format A32

set linesize 100 
column creidx      format A100

DEFINE TBL_OWNER=&1
DEFINE TBL_NAME=&2


spool do_cre_indexes

select 'create index ' || rtrim (  t.table_name || '_' || to_char ( column_id ) || '_' || c.column_name, 31 ) 
|| ' on ' || t.table_name || '  ( ' || c.column_name || ' ) ; '   as creidx
--,  c.*
from dba_tables t
, dba_tab_columns  c
where c.owner = t.owner 
  and c.table_name = t.table_name
  and t.owner       like upper ( '&&TBL_OWNER' || '%' )
  and t.table_name  like upper ( '&&TBL_NAME' || '%' )
order by t.owner, t.table_name, c.column_id ; 
  

prompt .
prompt cre indexes spooled
prompt . 
spool off


With idxes as ( 
  select i.owner
       , i.table_name
       , i.index_name 
  from all_indexes i 
  where i.owner       like upper ( '&&TBL_OWNER' || '%' )
    and i.table_name  like upper ( '&&TBL_NAME' || '%' )
)
select  count (*) nr_sqls_using
, count ( distinct plan_hash_value ) nr_plans
, i.table_name
, i.index_name
--, p.* 
from v$sql_plan p, idxes i
where 1=0
and p. object_owner = i.owner and p.object_name = i.index_name 
group by i.owner, i.table_name, i.index_name 
order by 1 desc, i.owner, i.table_name, i.index_name ;


-- find 0 as well

WITH idxes AS (
    SELECT i.owner
         , i.table_name
         , i.index_name
    FROM all_indexes i
    WHERE i.owner LIKE UPPER('&&TBL_OWNER' || '%')
      AND i.table_name LIKE UPPER('&&TBL_NAME' || '%')
)
SELECT COUNT(p.object_name) nr_sqls_using
     , count ( distinct plan_hash_value ) nr_plans
     , i.table_name
     , i.index_name
--   , p.*
FROM idxes i
LEFT OUTER JOIN v$sql_plan p
    ON p.object_owner = i.owner
   AND p.object_name = i.index_name
where 1=0
GROUP BY i.owner, i.table_name, i.index_name
ORDER BY 1 DESC, i.owner, i.table_name, i.index_name;
