
column nr_sqls_using      format 99,999,999
column nr_plans           format 99,999,999
column owner       format A10
column table_name  format A32
column index_name  format A32

set linesize 120

set verify off

DEFINE TBL_OWNER=&1
DEFINE TBL_NAME=&2

-- start by finding the less-used indexes.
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
where p. object_owner = i.owner and p.object_name = i.index_name 
group by i.owner, i.table_name, i.index_name 
order by 1 desc, i.owner, i.table_name, i.index_name ;
-- find 0-used indexes as well
--
-- later, I re-wrote to make sure zeros would appear 
-- to show an index was not used in V$SQL_PLAN at all
--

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
GROUP BY i.owner, i.table_name, i.index_name
ORDER BY 1 DESC, i.owner, i.table_name, i.index_name;
