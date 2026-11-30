USE practica;

-- Ejecutar en una conexión nueva después de cargar los datos y los triggers.
-- Usar el cliente MariaDB con --force para continuar tras los errores esperados.
SET @modo_anterior = @@SESSION.sql_mode;
SET SESSION sql_mode = 'STRICT_ALL_TABLES,NO_ENGINE_SUBSTITUTION';
START TRANSACTION;

-- PRUEBAS VÁLIDAS
SELECT 'V01 - Alta de persona y matrícula de Oficios sin calificaciones' AS Prueba;
INSERT INTO Persona (OID, nombre, apellidos, fechaNacimiento)
VALUES (9901, 'Caso', 'Matrícula', '2005-01-01');
INSERT INTO Estudiante_O (OID, correo, telefono, fecha_inicio, OID_EO)
VALUES (9901, 'caso.matricula@example.org', '+22890009901', '2026-11-20', 101);
INSERT INTO MatriculaOficios (OID_EO, OID_C) VALUES (9901, 201);

SELECT 'V02 - Calificaciones en ambos extremos del intervalo [0, 10]' AS Prueba;
INSERT INTO NotaOficios (OID, nota, OID_AO, OID_EO)
VALUES (9902, 0, 301, 9901), (9903, 10, 302, 9901);

SELECT 'V03 - Pago con dos importes cuyo total coincide con lo ingresado' AS Prueba;
INSERT INTO Pago (OID, cantidad, fecha, OID_Be) VALUES (9904, 55, '2026-11-29', 6);
INSERT INTO TienePago (OID, OID_Pa, OID_A, importe)
VALUES (9905, 9904, 9, 30), (9906, 9904, 37, 25);
SELECT SUM(importe) AS Total_Distribuido FROM TienePago WHERE OID_Pa = 9904;

-- PRUEBAS INVÁLIDAS. Los errores se indican según MariaDB.
SELECT 'I01 - Clave primaria duplicada: 1062' AS Prueba;
INSERT INTO Persona (OID, nombre, apellidos) VALUES (9901, 'Clave', 'Duplicada');

SELECT 'I02 - Clave alternativa duplicada: 1062' AS Prueba;
INSERT INTO Escuela_Oficios (OID, Titulo, Localidad, Descripcion)
SELECT 9990, Titulo, Localidad, Descripcion FROM Escuela_Oficios WHERE OID = 101;

SELECT 'I03 - Matrícula duplicada: 1062' AS Prueba;
INSERT INTO MatriculaOficios (OID_EO, OID_C) VALUES (9901, 201);

SELECT 'I04 - Curso sin escuela obligatoria: 1048' AS Prueba;
INSERT INTO Curso (OID, Titulo, escuelaOficio) VALUES (9990, 'Sin escuela', NULL);

SELECT 'I05 - Curso cuya escuela no existe: 1452' AS Prueba;
INSERT INTO Curso (OID, Titulo, escuelaOficio) VALUES (9990, 'Escuela inexistente', 9999);

SELECT 'I06 - Borrado de una persona referenciada: 1451' AS Prueba;
DELETE FROM Persona WHERE OID = 9901;

SELECT 'I07 - Nota fuera del rango: 4025' AS Prueba;
INSERT INTO NotaOficios (OID, nota, OID_AO, OID_EO) VALUES (9990, 10.01, 301, 9901);

SELECT 'I08 - Nota NULL: 1048' AS Prueba;
INSERT INTO NotaApadrinado (OID, nota, OID_A, OID_AP) VALUES (9990, NULL, 9, 601);

SELECT 'I09 - Proyecto con dos misiones en un mismo vínculo: 4025' AS Prueba;
INSERT INTO ContieneAProyecto (OID, OID_P, OID_EO, OID_B, OID_AM)
VALUES (9991, 1101, 101, 102, NULL);

SELECT 'I10 - Contrato de trabajador sin misión: 4025' AS Prueba;
INSERT INTO ContratoTrabajador (OID, sueldo, fecha_inicio, OID_T, OID_EO, OID_AM)
VALUES (9992, 500.00, '2026-11-19', 1, NULL, NULL);

SELECT 'I11 - Nómina con dos misiones: 4025' AS Prueba;
INSERT INTO SueldoPagado (OID, cantidad, fecha, OID_T, OID_EO, OID_AM)
VALUES (9993, 500.00, '2026-11-19', 1, 101, 103);

SELECT 'I12 - Valor fuera del ENUM de marketing: 1265' AS Prueba;
INSERT INTO AccionesMarketing (OID, hora, fecha, contenido, metodoComunicacion, valoracion_E, OID_E, OID_Be)
VALUES (9994, '12:00:00', '2026-11-19', 'Prueba fallo', 'Email', 'EXCELENTE', 4, 6);

SELECT 'I13 - RN01, alta de un apadrinado mayor: 1644' AS Prueba;
INSERT INTO Apadrinado (OID, localidad, nombreTutor, telefonoTutor, emailTutor, OID_AM)
VALUES (13, 'Lomé', 'Tutor Prueba', '+22890001111', 'tutor@example.org', 103);

SELECT 'I14 - RN02, segundo contrato simultáneo: 1644' AS Prueba;
INSERT INTO ContratoPadrino (OID, aportacion, fecha_inicio, OID_Be, OID_A)
VALUES (9995, 40.00, '2026-11-19', 7, 9);

SELECT 'I15 - RN03, solapamiento entre dos ayudas activas: 1644' AS Prueba;
INSERT INTO Estudiante_B (OID, Correo, Telefono, QueEstudia, Destino, fecha_inicio, becado)
VALUES (59, 'prueba.solapamiento@example.org', '+22899999999', 'Ingeniería', 'Lomé', CURRENT_DATE, 105);

SELECT 'I16 - RN03, ayuda activa incompatible con el rol de empleado: 1644' AS Prueba;
INSERT INTO Empleado (OID, NIF, correo, telefono, rol)
VALUES (59, 'TG-0000000X', 'prueba.empleado@example.org', '+22890000000', 'Administrativa');

SELECT 'I17 - Se supera el importe total del pago: 1644' AS Prueba;
UPDATE TienePago SET importe = 26 WHERE OID = 9906;

SELECT 'I18 - El nuevo total de un pago es inferior a lo asignado: 1644' AS Prueba;
UPDATE Pago SET cantidad = 54 WHERE OID = 9904;

SELECT 'I19 - Matrícula en una escuela distinta: 1644' AS Prueba;
INSERT INTO MatriculaOficios (OID_EO, OID_C) VALUES (9901, 204);

SELECT 'I20 - Cambio de escuela con matrículas existentes: 1644' AS Prueba;
UPDATE Estudiante_O SET OID_EO = 104 WHERE OID = 9901;

SELECT 'I21 - Cambio de escuela de un curso con matrículas existentes: 1644' AS Prueba;
UPDATE Curso SET escuelaOficio = 104 WHERE OID = 201;

ROLLBACK;
SET SESSION sql_mode = @modo_anterior;
