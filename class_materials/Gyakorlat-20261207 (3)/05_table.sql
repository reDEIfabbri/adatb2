create table log_service(
  call_time     timestamp default sysdate,
  function_name varchar2(30),
  params        varchar2(4000),
  status        varchar2(50)
);

create table log_mutex(
  id number
);
