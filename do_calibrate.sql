
prompt . 
prompt do_calibate.sql : Calibrating IO...
prompt .
prompt Check progress via  " SELECT * FROM v$io_calibration_status; " 

set echo on
set timing on
set feedback on

SET SERVEROUTPUT ON

spool do_calibrate

DECLARE
  v_max_iops       PLS_INTEGER;
  v_max_mbps       PLS_INTEGER;
  v_actual_latency PLS_INTEGER;
BEGIN
  DBMS_RESOURCE_MANAGER.CALIBRATE_IO (
    num_physical_disks => 4,   -- Approximate number of physical disks/LUNs
    max_latency        => 10,  -- Maximum tolerable latency in milliseconds
    max_iops           => v_max_iops,
    max_mbps           => v_max_mbps,
    actual_latency     => v_actual_latency
  );

  DBMS_OUTPUT.PUT_LINE('Max IOPS       = ' || v_max_iops);
  DBMS_OUTPUT.PUT_LINE('Max MBPS       = ' || v_max_mbps);
  DBMS_OUTPUT.PUT_LINE('Actual Latency = ' || v_actual_latency);
END;
/

spool off 

