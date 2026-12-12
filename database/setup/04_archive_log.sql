-- Name: Hirwa Mihigo Honore
--Student ID: 20252SEN088
--Group: I
--Project Name: Courier Delivery Analytics and Dispatch System (CDADS)


CONNECT / AS SYSDBA

-- Show whether archiving is currently on
ARCHIVE LOG LIST
SELECT name, log_mode FROM v$database;