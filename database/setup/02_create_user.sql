-- Name: Hirwa Mihigo Honore
--Student ID: 20252SEN088
--Group: I
--Project Name: Courier Delivery Analytics and Dispatch System (CDADS)

--first we use logging as the sysdba 
CONNECT / AS SYSDBA;

-- we first move in the pdb i created so the user is created inside it
ALTER SESSION SET CONTAINER = i_20252sen088_mihigo_cdads_db;
-- then we create the user
CREATE USER mihigo_admin IDENTIFIED BY "Mihigo";
--we grant the user dba priveleges
GRANT DBA TO mihigo_admin;
-- then we connect the user to the pdb we created
CONNECT mihigo_admin/Mihigo@//localhost:1521/i_20252sen088_mihigo_cdads_db;


