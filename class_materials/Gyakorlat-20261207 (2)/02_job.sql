BEGIN
  dbms_scheduler.create_job(job_name   => 'test_job',
                            job_type   => 'PLSQL_BLOCK',
                            job_action => '
  DECLARE
    v_act_owner NUMBER;
    v_dog_id    NUMBER := 1;
  BEGIN
    SELECT d.owner_id
      INTO v_act_owner
      FROM dog d
     WHERE d.dog_id = v_dog_id;
  
  EXCEPTION
    WHEN OTHERS THEN
      pkg_err_log.err_log(p_err_message => dbms_utility.format_error_backtrace,
                          p_err_value   => ''v_dog_id = '' || v_dog_id,
                          p_api         => ''dog_owner_dummy_job'');
  END;');
END;

SELECT * FROM user_scheduler_jobs t;
SELECT * FROM user_scheduler_job_log t;

BEGIN
  dbms_scheduler.run_job(job_name => 'TEST_JOB');
END;
