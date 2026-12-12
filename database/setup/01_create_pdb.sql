-- Name: Hirwa Mihigo Honore
--Student ID: 20252SEN088
--Group: I
--Project Name: Courier Delivery Analytics and Dispatch System (CDADS)
 
-- First we connect as the system database admin to create the pdd
CONNECT  / AS SYSDBA;

-- here we create the pdb with the admin and changing the name of the file name which is stored by oracle
CREATE PLUGGABLE DATABASE i_20252sen088_mihigo_cdads_db
ADMIN USER pdb_admin IDENTIFIED BY "capstone_project"
FILE_NAME_CONVERT=('C:\app\ORADATA\ORCL\pdbseed\',
                  'C:\app\ORADATA\ORCL\i_20252SEN088_mihigo_cdads_db\');

-- a new created pdb is closed we have to open it
ALTER PLUGGABLE DATABASE i_20252sen088_mihigo_cdads_db OPEN;

-- remember the state open even after restart
ALTER PLUGGABLE DATABASE i_20252sen088_mihigo_cdads_db SAVE STATE;