
doc
	spin_pio.sql : generate PIO for &1 sec

notes:
	- if SGA is large compared to accessible data on disk.. this wont work well.
	- any long table with large records may upset the specified time.
#

set serveroutput on
set timing on

declare 
    /* pio */
	starttime	date ;
	-- str 		    varchar2(1000);
	x 		      number;
  n_loops     number ;
  n_max       number := 10000000 ;
  vc2_stmnt   varchar2;
begin
  n_loops := 0 ;
  starttime := sysdate ;

    while (sysdate - starttime) < &1 / (24 * 3600) loop

      <<outer_for>>
      for i in 1..&1 loop
       	for t in (select owner, table_name from all_tables 
                    where (owner,table_name) not in (select owner,table_name from all_external_tables)
                  UNION ALL
                  select owner, view_name from all_views
          ) loop

          begin

            -- only do more work if still inside requested time-window.
            exit outer_for when (sysdate - starttime) > &1 / (24 * 3600);

            -- compose the stmnt (yes, dynamic-sql, big deal?)
            vc2_stmnt := 
              'select /*+ FULL(t) */' 
              || ' /* lpnr:' || to_char ( n_loops ) 
              ||      ' t:' || to_char ( sysdate, 'HH24:MI:SS' ) || ' */ '
              || ' count(*) from '||t.owner||'.'||t.table_name||' t where rownum < :1 ' ;

            -- do some counting, but limit to N rows to avoid runaways on large tables. 
            -- execute immediate 'select /*+ FULL(t) */ count(*) from '||t.owner||'.'||t.table_name||' t where rownum < :1 ' into x using n_max;

            execute immediate vc2_stmnt into x using n_max;
            n_loops := n_loops + 1 ; 

          exception   -- overkill, for the moment...
            when others then null;
          end;

        end loop; -- t
      end loop; -- i, named as "outer_for"

    end loop; -- while

    dbms_output.put_line ( ' ')  ;
    dbms_output.put_line ( 'spin_pio: ' || to_char ( n_loops ) || ' executes done. ' ) ;

end ;
/

