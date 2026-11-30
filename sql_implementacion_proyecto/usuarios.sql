-- =========================================================================
-- GESTIÓN DE USUARIOS, ROLES Y PERMISOS (BD: practica)
-- Orden de ejecución:
--   1. Tablas y triggers
--   2. funciones_procedimientos.sql
--   3. consultas.sql (14 vistas V_C* + 4 vistas V_Benefactor_*)
--   4. usuarios.sql (este archivo, conectado como root)
-- =========================================================================

-- Limpieza previa de usuarios y roles
DROP USER IF EXISTS 'admin_ong'@'localhost';
DROP USER IF EXISTS 'contable_ong'@'localhost';
DROP USER IF EXISTS 'gestor_misiones'@'localhost';
DROP USER IF EXISTS 'marketing_ong'@'localhost';
DROP USER IF EXISTS 'profesor_ong'@'localhost';
DROP USER IF EXISTS 'coordinador_togo'@'localhost';
DROP USER IF EXISTS 'benefactor_ong'@'localhost';
DROP USER IF EXISTS '12345678A'@'localhost';
DROP USER IF EXISTS '30987654L'@'localhost';
DROP ROLE IF EXISTS 'rol_benefactor';


-- =========================================================================
-- GRUPO 1: EMPLEADOS DE LA ASOCIACIÓN (permisos según función)
-- =========================================================================

-- -------------------------------------------------------------------------
-- 1. ADMINISTRADOR / DIRECCIÓN: control total sobre la base de datos
-- -------------------------------------------------------------------------
CREATE USER 'admin_ong'@'localhost' IDENTIFIED BY 'AdminOng2026!';
GRANT ALL PRIVILEGES ON practica.* TO 'admin_ong'@'localhost';

-- -------------------------------------------------------------------------
-- 2. CONTABLE / TESORERÍA: gestión económica, pagos, gastos, contratos e impagos
-- -------------------------------------------------------------------------
CREATE USER 'contable_ong'@'localhost' IDENTIFIED BY 'Contable2026!';

-- Lectura de entidades de referencia
GRANT SELECT ON practica.Persona TO 'contable_ong'@'localhost';
GRANT SELECT ON practica.Apadrinado TO 'contable_ong'@'localhost';
GRANT SELECT ON practica.Trabajador TO 'contable_ong'@'localhost';
GRANT SELECT ON practica.Apadrinamiento TO 'contable_ong'@'localhost';
GRANT SELECT ON practica.Escuela_Oficios TO 'contable_ong'@'localhost';
GRANT SELECT ON practica.Becados TO 'contable_ong'@'localhost';
GRANT SELECT ON practica.Proyecto TO 'contable_ong'@'localhost';
GRANT SELECT ON practica.ContieneAProyecto TO 'contable_ong'@'localhost';
GRANT SELECT ON practica.ActividadProyecto TO 'contable_ong'@'localhost';

-- Gestión de cobros, contratos, aportaciones y nóminas (sin DELETE para preservar histórico)
GRANT SELECT, INSERT, UPDATE ON practica.Benefactor TO 'contable_ong'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.ContratoPadrino TO 'contable_ong'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.Pago TO 'contable_ong'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.TienePago TO 'contable_ong'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.Aportacion_B TO 'contable_ong'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.ContratoTrabajador TO 'contable_ong'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.SueldoPagado TO 'contable_ong'@'localhost';

-- Vistas económicas y contractuales
GRANT SELECT ON practica.V_C01_Apadrinados_Benefactores TO 'contable_ong'@'localhost';
GRANT SELECT ON practica.V_C07_Historial_Contratos_Trabajador TO 'contable_ong'@'localhost';
GRANT SELECT ON practica.V_C08_Historial_Contratos_Benefactor TO 'contable_ong'@'localhost';
GRANT SELECT ON practica.V_C09_Actividades_Por_Proyecto TO 'contable_ong'@'localhost';
GRANT SELECT ON practica.V_C12_Misiones_Por_Localidad TO 'contable_ong'@'localhost';
GRANT SELECT ON practica.V_C15_Proyectos_Financiacion_Pendiente TO 'contable_ong'@'localhost';
GRANT SELECT ON practica.V_C16_Gasto_Sueldos_Por_Mision TO 'contable_ong'@'localhost';

-- Rutinas económicas permitidas (P03, P04, P05, F02, F03, F06)
GRANT EXECUTE ON PROCEDURE practica.PROC_Cambiar_Padrino TO 'contable_ong'@'localhost';
GRANT EXECUTE ON PROCEDURE practica.PROC_Nuevo_Contrato_Trabajador TO 'contable_ong'@'localhost';
GRANT EXECUTE ON PROCEDURE practica.PROC_Revisar_Impagos_Mes TO 'contable_ong'@'localhost';
GRANT EXECUTE ON FUNCTION practica.FUNC_Balance_Mision TO 'contable_ong'@'localhost';
GRANT EXECUTE ON FUNCTION practica.FUNC_Balance_Global_Misiones TO 'contable_ong'@'localhost';
GRANT EXECUTE ON FUNCTION practica.FUNC_Porcentaje_Financiacion_Proyecto TO 'contable_ong'@'localhost';

-- -------------------------------------------------------------------------
-- 3. GESTOR DE MISIONES / SECRETARÍA: gestión de apadrinamientos, becas,
--    estudiantes, padrinos, profesores y trabajadores
-- -------------------------------------------------------------------------
CREATE USER 'gestor_misiones'@'localhost' IDENTIFIED BY 'Gestor2026!';

-- Gestión administrativa de personas, alumnos, becas, personal y misiones
GRANT SELECT, INSERT, UPDATE ON practica.Persona TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.Apadrinado TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.Trabajador TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.Estudiante_O TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.Estudiante_B TO 'gestor_misiones'@'localhost';
GRANT SELECT (OID, NIF, telefono, horasPosiblesLlamadas, correo, individuo),
      INSERT, UPDATE (NIF, telefono, horasPosiblesLlamadas, correo, individuo)
ON practica.Benefactor TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.Apadrinamiento TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.Escuela_Oficios TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.Becados TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.Curso TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.MatriculaOficios TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.AsignaturaOficios TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.AsignaturaApadrinado TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.ContieneAAsignatura TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.TrabajaEnOficios TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.TrabajaEnApadrinado TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.Proyecto TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.ContieneAProyecto TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.ActividadProyecto TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.ContratoPadrino TO 'gestor_misiones'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.ContratoTrabajador TO 'gestor_misiones'@'localhost';

-- Consulta del rendimiento académico (sin modificar calificaciones)
GRANT SELECT ON practica.NotaApadrinado TO 'gestor_misiones'@'localhost';
GRANT SELECT ON practica.NotaOficios TO 'gestor_misiones'@'localhost';

-- Vistas de gestión operativa y académica
GRANT SELECT ON practica.V_C01_Apadrinados_Benefactores TO 'gestor_misiones'@'localhost';
GRANT SELECT ON practica.V_C03_Apadrinados_Por_Mision TO 'gestor_misiones'@'localhost';
GRANT SELECT ON practica.V_C04_Estudiantes_Escuela_Oficios TO 'gestor_misiones'@'localhost';
GRANT SELECT ON practica.V_C05_Calificaciones_Alumnos TO 'gestor_misiones'@'localhost';
GRANT SELECT ON practica.V_C07_Historial_Contratos_Trabajador TO 'gestor_misiones'@'localhost';
GRANT SELECT ON practica.V_C08_Historial_Contratos_Benefactor TO 'gestor_misiones'@'localhost';
GRANT SELECT ON practica.V_C09_Actividades_Por_Proyecto TO 'gestor_misiones'@'localhost';
GRANT SELECT ON practica.V_C10_Trabajadores_Por_Mision TO 'gestor_misiones'@'localhost';
GRANT SELECT ON practica.V_C12_Misiones_Por_Localidad TO 'gestor_misiones'@'localhost';
GRANT SELECT ON practica.V_C13_Asignaturas_Profesores_Media TO 'gestor_misiones'@'localhost';
GRANT SELECT ON practica.V_C14_Apadrinados_Tutor_Media TO 'gestor_misiones'@'localhost';
GRANT SELECT ON practica.V_C15_Proyectos_Financiacion_Pendiente TO 'gestor_misiones'@'localhost';

-- Rutinas de altas, contratos y seguimiento docente (P01, P02, P03, P04, F01, F04, F05)
GRANT EXECUTE ON PROCEDURE practica.PROC_Alta_Apadrinado_Segura TO 'gestor_misiones'@'localhost';
GRANT EXECUTE ON PROCEDURE practica.PROC_Alta_Trabajador_Segura TO 'gestor_misiones'@'localhost';
GRANT EXECUTE ON PROCEDURE practica.PROC_Cambiar_Padrino TO 'gestor_misiones'@'localhost';
GRANT EXECUTE ON PROCEDURE practica.PROC_Nuevo_Contrato_Trabajador TO 'gestor_misiones'@'localhost';
GRANT EXECUTE ON PROCEDURE practica.PROC_Avisar_Fin_Apadrinamiento TO 'gestor_misiones'@'localhost';
GRANT EXECUTE ON FUNCTION practica.FUNC_Media_Asignatura TO 'gestor_misiones'@'localhost';
GRANT EXECUTE ON FUNCTION practica.FUNC_Alumnos_Por_Profesor TO 'gestor_misiones'@'localhost';
GRANT EXECUTE ON FUNCTION practica.FUNC_Calcular_Media_Alumno TO 'gestor_misiones'@'localhost';

-- -------------------------------------------------------------------------
-- 4. MARKETING / COMUNICACIÓN / WEB: seguimiento de benefactores y
--    actualización de la información pública (proyectos y actividades)
-- -------------------------------------------------------------------------
CREATE USER 'marketing_ong'@'localhost' IDENTIFIED BY 'Marketing2026!';

-- Consulta de directorio de contactos y estructura de misiones
GRANT SELECT ON practica.Persona TO 'marketing_ong'@'localhost';
GRANT SELECT (OID, NIF, telefono, horasPosiblesLlamadas, correo) ON practica.Benefactor TO 'marketing_ong'@'localhost';
GRANT SELECT ON practica.Empleado TO 'marketing_ong'@'localhost';
GRANT SELECT ON practica.Apadrinamiento TO 'marketing_ong'@'localhost';
GRANT SELECT ON practica.Escuela_Oficios TO 'marketing_ong'@'localhost';
GRANT SELECT ON practica.Becados TO 'marketing_ong'@'localhost';
GRANT SELECT ON practica.ContieneAProyecto TO 'marketing_ong'@'localhost';

-- Registro de campañas/llamadas y actualización de contenidos de proyectos para la web
GRANT SELECT, INSERT, UPDATE ON practica.AccionesMarketing TO 'marketing_ong'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.Proyecto TO 'marketing_ong'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.ActividadProyecto TO 'marketing_ong'@'localhost';

-- Vistas de comunicación y difusión
GRANT SELECT ON practica.V_C09_Actividades_Por_Proyecto TO 'marketing_ong'@'localhost';
GRANT SELECT ON practica.V_C11_Historial_Acciones_Marketing TO 'marketing_ong'@'localhost';
GRANT SELECT ON practica.V_C12_Misiones_Por_Localidad TO 'marketing_ong'@'localhost';
GRANT SELECT ON practica.V_C15_Proyectos_Financiacion_Pendiente TO 'marketing_ong'@'localhost';

-- Rutina para mostrar avance de financiación en campañas/web (F06)
GRANT EXECUTE ON FUNCTION practica.FUNC_Porcentaje_Financiacion_Proyecto TO 'marketing_ong'@'localhost';


-- =========================================================================
-- GRUPO 2: TRABAJADORES DE TOGO
-- =========================================================================

-- -------------------------------------------------------------------------
-- 5. PROFESOR DE TOGO: consulta de alumnos/asignaturas y gestión de notas
-- -------------------------------------------------------------------------
CREATE USER 'profesor_ong'@'localhost' IDENTIFIED BY 'Profesor2026!';

-- Lectura del entorno académico completo
GRANT SELECT ON practica.Persona TO 'profesor_ong'@'localhost';
GRANT SELECT ON practica.Apadrinado TO 'profesor_ong'@'localhost';
GRANT SELECT ON practica.Estudiante_O TO 'profesor_ong'@'localhost';
GRANT SELECT ON practica.Trabajador TO 'profesor_ong'@'localhost';
GRANT SELECT ON practica.Escuela_Oficios TO 'profesor_ong'@'localhost';
GRANT SELECT ON practica.Apadrinamiento TO 'profesor_ong'@'localhost';
GRANT SELECT ON practica.Curso TO 'profesor_ong'@'localhost';
GRANT SELECT ON practica.MatriculaOficios TO 'profesor_ong'@'localhost';
GRANT SELECT ON practica.AsignaturaOficios TO 'profesor_ong'@'localhost';
GRANT SELECT ON practica.AsignaturaApadrinado TO 'profesor_ong'@'localhost';
GRANT SELECT ON practica.ContieneAAsignatura TO 'profesor_ong'@'localhost';
GRANT SELECT ON practica.TrabajaEnOficios TO 'profesor_ong'@'localhost';
GRANT SELECT ON practica.TrabajaEnApadrinado TO 'profesor_ong'@'localhost';

-- Registro y actualización de calificaciones
GRANT SELECT, INSERT, UPDATE ON practica.NotaOficios TO 'profesor_ong'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.NotaApadrinado TO 'profesor_ong'@'localhost';

-- Vistas académicas
GRANT SELECT ON practica.V_C03_Apadrinados_Por_Mision TO 'profesor_ong'@'localhost';
GRANT SELECT ON practica.V_C04_Estudiantes_Escuela_Oficios TO 'profesor_ong'@'localhost';
GRANT SELECT ON practica.V_C05_Calificaciones_Alumnos TO 'profesor_ong'@'localhost';
GRANT SELECT ON practica.V_C10_Trabajadores_Por_Mision TO 'profesor_ong'@'localhost';
GRANT SELECT ON practica.V_C13_Asignaturas_Profesores_Media TO 'profesor_ong'@'localhost';
GRANT SELECT ON practica.V_C14_Apadrinados_Tutor_Media TO 'profesor_ong'@'localhost';

-- Rutinas académicas permitidas (F01, F04, F05)
GRANT EXECUTE ON FUNCTION practica.FUNC_Media_Asignatura TO 'profesor_ong'@'localhost';
GRANT EXECUTE ON FUNCTION practica.FUNC_Alumnos_Por_Profesor TO 'profesor_ong'@'localhost';
GRANT EXECUTE ON FUNCTION practica.FUNC_Calcular_Media_Alumno TO 'profesor_ong'@'localhost';

-- -------------------------------------------------------------------------
-- 6. COORDINADOR / PERSONAL DE SEGUIMIENTO EN TOGO: actividades formativas,
--    establecimiento y actualización de datos de seguimiento de estudiantes
--    (sin acceso a datos económicos, nóminas ni padrinos)
-- -------------------------------------------------------------------------
CREATE USER 'coordinador_togo'@'localhost' IDENTIFIED BY 'TogoCoord2026!';

-- Actualización de datos de alumnos, formación y actividades locales
GRANT SELECT, INSERT, UPDATE ON practica.Persona TO 'coordinador_togo'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.Apadrinado TO 'coordinador_togo'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.Estudiante_O TO 'coordinador_togo'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.Curso TO 'coordinador_togo'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.MatriculaOficios TO 'coordinador_togo'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.AsignaturaOficios TO 'coordinador_togo'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.AsignaturaApadrinado TO 'coordinador_togo'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.ContieneAAsignatura TO 'coordinador_togo'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.TrabajaEnOficios TO 'coordinador_togo'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.TrabajaEnApadrinado TO 'coordinador_togo'@'localhost';
GRANT SELECT, INSERT, UPDATE ON practica.ActividadProyecto TO 'coordinador_togo'@'localhost';

-- Consulta de evolución académica, proyectos y equipo en Togo
GRANT SELECT ON practica.Trabajador TO 'coordinador_togo'@'localhost';
GRANT SELECT ON practica.Escuela_Oficios TO 'coordinador_togo'@'localhost';
GRANT SELECT ON practica.Apadrinamiento TO 'coordinador_togo'@'localhost';
GRANT SELECT ON practica.Becados TO 'coordinador_togo'@'localhost';
GRANT SELECT ON practica.Proyecto TO 'coordinador_togo'@'localhost';
GRANT SELECT ON practica.ContieneAProyecto TO 'coordinador_togo'@'localhost';
GRANT SELECT ON practica.NotaOficios TO 'coordinador_togo'@'localhost';
GRANT SELECT ON practica.NotaApadrinado TO 'coordinador_togo'@'localhost';

-- Vistas operativas de seguimiento en terreno
GRANT SELECT ON practica.V_C03_Apadrinados_Por_Mision TO 'coordinador_togo'@'localhost';
GRANT SELECT ON practica.V_C04_Estudiantes_Escuela_Oficios TO 'coordinador_togo'@'localhost';
GRANT SELECT ON practica.V_C05_Calificaciones_Alumnos TO 'coordinador_togo'@'localhost';
GRANT SELECT ON practica.V_C09_Actividades_Por_Proyecto TO 'coordinador_togo'@'localhost';
GRANT SELECT ON practica.V_C10_Trabajadores_Por_Mision TO 'coordinador_togo'@'localhost';
GRANT SELECT ON practica.V_C12_Misiones_Por_Localidad TO 'coordinador_togo'@'localhost';
GRANT SELECT ON practica.V_C13_Asignaturas_Profesores_Media TO 'coordinador_togo'@'localhost';
GRANT SELECT ON practica.V_C14_Apadrinados_Tutor_Media TO 'coordinador_togo'@'localhost';

-- Rutinas de seguimiento académico (F01, F04, F05)
GRANT EXECUTE ON PROCEDURE practica.PROC_Avisar_Fin_Apadrinamiento TO 'coordinador_togo'@'localhost';
GRANT EXECUTE ON FUNCTION practica.FUNC_Media_Asignatura TO 'coordinador_togo'@'localhost';
GRANT EXECUTE ON FUNCTION practica.FUNC_Alumnos_Por_Profesor TO 'coordinador_togo'@'localhost';
GRANT EXECUTE ON FUNCTION practica.FUNC_Calcular_Media_Alumno TO 'coordinador_togo'@'localhost';


-- =========================================================================
-- GRUPO 3: PADRINOS / BENEFACTORES (usuarios externos, solo lectura)
-- =========================================================================
CREATE ROLE 'rol_benefactor';

-- Información pública sobre la labor de la asociación (misiones, proyectos, actividades)
GRANT SELECT ON practica.V_C09_Actividades_Por_Proyecto TO 'rol_benefactor';
GRANT SELECT ON practica.V_C12_Misiones_Por_Localidad TO 'rol_benefactor';
GRANT SELECT ON practica.V_C15_Proyectos_Financiacion_Pendiente TO 'rol_benefactor';

-- Portal privado: acceso exclusivo a SUS apadrinados, notas, pagos y comunicaciones
GRANT SELECT ON practica.V_Benefactor_Mis_Apadrinados TO 'rol_benefactor';
GRANT SELECT ON practica.V_Benefactor_Avance_Escolar TO 'rol_benefactor';
GRANT SELECT ON practica.V_Benefactor_Mis_Pagos_Aportaciones TO 'rol_benefactor';
GRANT SELECT ON practica.V_Benefactor_Mis_Comunicaciones TO 'rol_benefactor';

-- Usuario genérico de consulta pública
CREATE USER 'benefactor_ong'@'localhost' IDENTIFIED BY 'Benefactor2026!';
GRANT SELECT ON practica.V_C09_Actividades_Por_Proyecto TO 'benefactor_ong'@'localhost';
GRANT SELECT ON practica.V_C12_Misiones_Por_Localidad TO 'benefactor_ong'@'localhost';
GRANT SELECT ON practica.V_C15_Proyectos_Financiacion_Pendiente TO 'benefactor_ong'@'localhost';

-- Usuario padrino real de prueba (sustituir '12345678A' por un NIF real de Benefactor)
CREATE USER '30987654L'@'localhost' IDENTIFIED BY 'Padrino2026!';
GRANT 'rol_benefactor' TO '30987654L'@'localhost';
SET DEFAULT ROLE 'rol_benefactor' FOR '30987654L'@'localhost';

-- Aplicar todos los cambios
FLUSH PRIVILEGES;