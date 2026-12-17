-- Usuario de monitorización con mínimo privilegio en MariaDB (Londres - 172.26.2.111)
-- Sustituir <CONTRASENA_EXPORTER> por la contraseña real en despliegue.

CREATE USER IF NOT EXISTS 'exporter'@'localhost' IDENTIFIED BY '<CONTRASENA_EXPORTER>';
GRANT PROCESS, REPLICATION CLIENT, SELECT ON *.* TO 'exporter'@'localhost';
FLUSH PRIVILEGES;
