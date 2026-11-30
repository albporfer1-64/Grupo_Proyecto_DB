USE practica;

-- =========================================================================
-- BLOQUE 1: VISTAS GENERALES DE CONSULTAS DEL PROYECTO (14 VISTAS)
-- Eliminadas por redundancia: C02 (-> V_C08), C06 (-> V_C07), C17 (-> V_C11)
-- Funciones integradas: F01 (V_C13), F06 (V_C15)
-- =========================================================================

-- -------------------------------------------------------------------------
-- C01: Listado completo de apadrinados activos junto con los datos de su
--      benefactor/padrino actual
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_C01_Apadrinados_Benefactores AS
SELECT 
    pa.nombre AS Nombre_Apadrinado,
    pa.apellidos AS Apellidos_Apadrinado,
    a.localidad AS Localidad_Apadrinado,
    pb.nombre AS Nombre_Benefactor,
    pb.apellidos AS Apellidos_Benefactor,
    b.NIF AS NIF_Benefactor,
    b.correo AS Correo_Benefactor,
    b.telefono AS Telefono_Benefactor
FROM Apadrinado a
JOIN Persona pa ON a.OID = pa.OID
LEFT JOIN ContratoPadrino cp ON a.OID = cp.OID_A
    AND cp.fecha_inicio <= CURRENT_DATE
    AND (cp.fecha_fin IS NULL OR cp.fecha_fin >= CURRENT_DATE)
LEFT JOIN Benefactor b ON cp.OID_Be = b.OID
LEFT JOIN Persona pb ON b.OID = pb.OID
WHERE (a.fechaFinApadrinado IS NULL OR a.fechaFinApadrinado >= CURRENT_DATE)
  AND DATE_ADD(pa.fechaNacimiento, INTERVAL 18 YEAR) > CURRENT_DATE
ORDER BY pa.apellidos, pa.nombre;

-- -------------------------------------------------------------------------
-- C03: Para cada misión de apadrinamiento, lista detallada de los
--      apadrinados adscritos a ella
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_C03_Apadrinados_Por_Mision AS
SELECT 
    am.Titulo AS Mision_Apadrinamiento,
    am.Localidad AS Localidad_Mision,
    p.nombre AS Nombre_Apadrinado,
    p.apellidos AS Apellidos_Apadrinado,
    p.fechaNacimiento AS Fecha_Nacimiento,
    a.localidad AS Localidad_Residencia,
    a.fechaFinApadrinado AS Fecha_Fin_Apadrinamiento
FROM Apadrinamiento am
JOIN Apadrinado a ON am.OID = a.OID_AM
JOIN Persona p ON a.OID = p.OID
ORDER BY am.Titulo, p.apellidos, p.nombre;

-- -------------------------------------------------------------------------
-- C04: Para cada misión de Escuela de Oficios, listado de estudiantes
--      matriculados y curso que estudian
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_C04_Estudiantes_Escuela_Oficios AS
SELECT 
    eo.Titulo AS Escuela_De_Oficios,
    eo.Localidad AS Localidad_Escuela,
    p.nombre AS Nombre_Estudiante,
    p.apellidos AS Apellidos_Estudiante,
    IFNULL(GROUP_CONCAT(DISTINCT c.Titulo SEPARATOR ', '), 'Sin curso asignado') AS Curso_Estudiado,
    e.correo AS Correo,
    e.telefono AS Telefono,
    e.fecha_inicio AS Fecha_Inicio,
    e.fecha_fin AS Fecha_Fin
FROM Escuela_Oficios eo
JOIN Estudiante_O e ON eo.OID = e.OID_EO
JOIN Persona p ON e.OID = p.OID
LEFT JOIN NotaOficios no ON e.OID = no.OID_EO
LEFT JOIN ContieneAAsignatura ca ON no.OID_AO = ca.OID_AO
LEFT JOIN Curso c ON ca.OID_C = c.OID AND c.escuelaOficio = eo.OID
GROUP BY 
    eo.OID, eo.Titulo, eo.Localidad, e.OID, 
    p.nombre, p.apellidos, e.correo, e.telefono, e.fecha_inicio, e.fecha_fin
ORDER BY eo.Titulo, p.apellidos, p.nombre;

-- -------------------------------------------------------------------------
-- C05: Alumnos (apadrinados y estudiantes de la Escuela de Oficios) junto
--      con las calificaciones obtenidas en cada asignatura
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_C05_Calificaciones_Alumnos AS
SELECT 
    'Apadrinado' AS Tipo_Alumno,
    p.nombre AS Nombre,
    p.apellidos AS Apellidos,
    aa.titulo AS Asignatura,
    na.nota AS Calificacion
FROM NotaApadrinado na
JOIN Apadrinado a ON na.OID_A = a.OID
JOIN Persona p ON a.OID = p.OID
JOIN AsignaturaApadrinado aa ON na.OID_AP = aa.OID

UNION ALL

SELECT 
    'Escuela de Oficios' AS Tipo_Alumno,
    p.nombre AS Nombre,
    p.apellidos AS Apellidos,
    ao.titulo AS Asignatura,
    no.nota AS Calificacion
FROM NotaOficios no
JOIN Estudiante_O eo ON no.OID_EO = eo.OID
JOIN Persona p ON eo.OID = p.OID
JOIN AsignaturaOficios ao ON no.OID_AO = ao.OID
ORDER BY Tipo_Alumno, Apellidos, Nombre, Asignatura;

-- -------------------------------------------------------------------------
-- C07: Historial contractual completo de los trabajadores (engloba C06)
--      Uso habitual: WHERE ID_Trabajador = X  /  WHERE Estado_Contrato = 'Vigente'
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_C07_Historial_Contratos_Trabajador AS
SELECT 
    t.OID AS ID_Trabajador,
    p.nombre, 
    p.apellidos, 
    t.NIF, 
    ct.OID AS ID_Contrato, 
    ct.sueldo, 
    ct.fecha_inicio, 
    ct.fecha_fin,
    IFNULL(eo.Titulo, am.Titulo) AS Mision,
    CASE 
        WHEN ct.fecha_inicio > CURRENT_DATE THEN 'Pendiente'
        WHEN ct.fecha_fin IS NULL OR ct.fecha_fin >= CURRENT_DATE THEN 'Vigente'
        ELSE 'Finalizado'
    END AS Estado_Contrato
FROM ContratoTrabajador ct
JOIN Trabajador t ON ct.OID_T = t.OID
JOIN Persona p ON t.OID = p.OID
LEFT JOIN Escuela_Oficios eo ON ct.OID_EO = eo.OID
LEFT JOIN Apadrinamiento am ON ct.OID_AM = am.OID
ORDER BY ct.fecha_inicio DESC;

-- -------------------------------------------------------------------------
-- C08: Historial contractual completo de los benefactores (engloba C02)
--      Uso habitual: WHERE ID_Benefactor = X  /  WHERE Estado_Contrato = 'Vigente'
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_C08_Historial_Contratos_Benefactor AS
SELECT 
    b.OID AS ID_Benefactor,
    pb.nombre AS Nombre_Benefactor,
    pb.apellidos AS Apellidos_Benefactor,
    b.NIF AS NIF_Benefactor,
    pa.nombre AS Nombre_Apadrinado,
    pa.apellidos AS Apellidos_Apadrinado,
    cp.OID AS ID_Contrato,
    cp.aportacion,
    cp.fecha_inicio,
    cp.fecha_fin,
    CASE 
        WHEN cp.fecha_inicio > CURRENT_DATE THEN 'Pendiente'
        WHEN cp.fecha_fin IS NULL OR cp.fecha_fin >= CURRENT_DATE THEN 'Vigente'
        ELSE 'Finalizado'
    END AS Estado_Contrato
FROM ContratoPadrino cp
JOIN Benefactor b ON cp.OID_Be = b.OID
JOIN Persona pb ON b.OID = pb.OID
JOIN Apadrinado a ON cp.OID_A = a.OID
JOIN Persona pa ON a.OID = pa.OID
ORDER BY cp.fecha_inicio DESC;

-- -------------------------------------------------------------------------
-- C09: Actividades que componen cada uno de los proyectos, junto con su
--      descripción, coste y periodo de ejecución
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_C09_Actividades_Por_Proyecto AS
SELECT 
    p.titulo AS Proyecto,
    ap.titulo AS Actividad,
    ap.descripcion AS Descripcion,
    ap.coste AS Coste,
    ap.fecha_inicio AS Fecha_Inicio,
    ap.fecha_fin AS Fecha_Fin
FROM Proyecto p
LEFT JOIN ActividadProyecto ap ON p.OID = ap.OID_P
ORDER BY p.titulo, ap.fecha_inicio;

-- -------------------------------------------------------------------------
-- C10: Trabajadores de Togo activos adscritos a cada misión junto con su
--      rol o función. Uso habitual: WHERE Mision = '...'
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_C10_Trabajadores_Por_Mision AS
SELECT DISTINCT
    p.nombre,
    p.apellidos,
    t.NIF,
    t.rol AS Rol_Funcion,
    IFNULL(eo.Titulo, am.Titulo) AS Mision,
    IFNULL(eo.Localidad, am.Localidad) AS Localidad
FROM Trabajador t
JOIN Persona p ON t.OID = p.OID
JOIN ContratoTrabajador ct ON t.OID = ct.OID_T
LEFT JOIN Escuela_Oficios eo ON ct.OID_EO = eo.OID
LEFT JOIN Apadrinamiento am ON ct.OID_AM = am.OID
WHERE ct.fecha_inicio <= CURRENT_DATE
  AND (ct.fecha_fin IS NULL OR ct.fecha_fin >= CURRENT_DATE);

-- -------------------------------------------------------------------------
-- C11: Historial completo de acciones de marketing y seguimiento (engloba C17)
--      Revisión directiva: WHERE Valoracion IN ('MUY_MAL', 'MAL', 'NORMAL')
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_C11_Historial_Acciones_Marketing AS
SELECT
    am.OID AS ID_Accion,
    am.fecha AS Fecha,
    am.hora AS Hora,
    CONCAT(pb.nombre, ' ', pb.apellidos) AS Benefactor,
    b.NIF AS NIF_Benefactor,
    b.correo AS Correo_Benefactor,
    b.telefono AS Telefono_Benefactor,
    CONCAT(pe.nombre, ' ', pe.apellidos) AS Empleado_Responsable,
    e.rol AS Rol_Empleado,
    am.metodoComunicacion AS Metodo_Comunicacion,
    am.contenido AS Contenido,
    am.valoracion_E AS Valoracion
FROM AccionesMarketing am
LEFT JOIN Empleado e ON am.OID_E = e.OID
LEFT JOIN Persona pe ON e.OID = pe.OID
LEFT JOIN Benefactor b ON am.OID_Be = b.OID
LEFT JOIN Persona pb ON b.OID = pb.OID
ORDER BY am.fecha DESC, am.hora DESC, am.OID DESC;

-- -------------------------------------------------------------------------
-- C12: Misiones de las tres modalidades organizadas por localidad
--      Uso habitual: WHERE Localidad = '...'
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_C12_Misiones_Por_Localidad AS
SELECT
    'Apadrinamiento' AS Tipo_Mision,
    OID AS ID_Mision,
    Titulo,
    Localidad
FROM Apadrinamiento

UNION ALL

SELECT
    'Escuela de Oficios' AS Tipo_Mision,
    OID AS ID_Mision,
    Titulo,
    Localidad
FROM Escuela_Oficios

UNION ALL

SELECT
    'Becados' AS Tipo_Mision,
    OID AS ID_Mision,
    Titulo,
    Localidad
FROM Becados
ORDER BY Localidad, Tipo_Mision, Titulo;

-- -------------------------------------------------------------------------
-- C13: Asignaturas impartidas por profesores y nota media de los alumnos
--      activos (usa F01: FUNC_Media_Asignatura)
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_C13_Asignaturas_Profesores_Media AS
SELECT
    'Escuela de Oficios' AS Tipo_Mision,
    t.OID AS ID_Profesor,
    p.nombre AS Nombre_Profesor,
    p.apellidos AS Apellidos_Profesor,
    ao.OID AS ID_Asignatura,
    ao.titulo AS Asignatura,
    FUNC_Media_Asignatura(ao.OID, 'OFICIOS') AS Media_Alumnos_Actuales
FROM (
    SELECT DISTINCT OID_T, OID_AO
    FROM TrabajaEnOficios
) teo
JOIN Trabajador t ON teo.OID_T = t.OID
JOIN Persona p ON t.OID = p.OID
JOIN AsignaturaOficios ao ON teo.OID_AO = ao.OID
WHERE t.rol = 'Profesor'

UNION ALL

SELECT
    'Apadrinamiento' AS Tipo_Mision,
    t.OID AS ID_Profesor,
    p.nombre AS Nombre_Profesor,
    p.apellidos AS Apellidos_Profesor,
    aa.OID AS ID_Asignatura,
    aa.titulo AS Asignatura,
    FUNC_Media_Asignatura(aa.OID, 'APADRINAMIENTO') AS Media_Alumnos_Actuales
FROM (
    SELECT DISTINCT OID_T, OID_AP
    FROM TrabajaEnApadrinado
) tap
JOIN Trabajador t ON tap.OID_T = t.OID
JOIN Persona p ON t.OID = p.OID
JOIN AsignaturaApadrinado aa ON tap.OID_AP = aa.OID
WHERE t.rol = 'Profesor'
ORDER BY Tipo_Mision, Apellidos_Profesor, Nombre_Profesor, Asignatura;

-- -------------------------------------------------------------------------
-- C14: Apadrinados activos, localidad de estudio, tutor legal y nota media
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_C14_Apadrinados_Tutor_Media AS
SELECT
    p.nombre AS Nombre_Apadrinado,
    p.apellidos AS Apellidos_Apadrinado,
    a.localidad AS Localidad_Estudio,
    a.nombreTutor AS Tutor_Legal,
    a.telefonoTutor AS Telefono_Tutor,
    a.emailTutor AS Email_Tutor,
    (SELECT ROUND(AVG(nota), 2) FROM NotaApadrinado WHERE OID_A = a.OID) AS Nota_Media
FROM Apadrinado a
JOIN Persona p ON a.OID = p.OID
WHERE (a.fechaFinApadrinado IS NULL OR a.fechaFinApadrinado >= CURRENT_DATE)
  AND DATE_ADD(p.fechaNacimiento, INTERVAL 18 YEAR) > CURRENT_DATE
ORDER BY Nota_Media DESC, p.apellidos, p.nombre;

-- -------------------------------------------------------------------------
-- C15: Proyectos con financiación pendiente ordenados por necesidad
--      (usa F06: FUNC_Porcentaje_Financiacion_Proyecto)
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_C15_Proyectos_Financiacion_Pendiente AS
SELECT 
    p.titulo AS Proyecto,
    p.capitalEstimado AS Capital_Objetivo,
    IFNULL(SUM(ab.cantidad), 0) AS Total_Recaudado,
    (p.capitalEstimado - IFNULL(SUM(ab.cantidad), 0)) AS Capital_Restante,
    FUNC_Porcentaje_Financiacion_Proyecto(p.OID) AS Porcentaje_Completado
FROM Proyecto p
LEFT JOIN Aportacion_B ab ON p.OID = ab.OID_P
GROUP BY p.OID, p.titulo, p.capitalEstimado
HAVING Capital_Restante > 0
ORDER BY Capital_Restante DESC;

-- -------------------------------------------------------------------------
-- C16: Desglose del gasto total en sueldos agrupado por Misión
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_C16_Gasto_Sueldos_Por_Mision AS
SELECT 
    COALESCE(eo.Titulo, am.Titulo) AS Mision_Destino,
    COUNT(sp.OID) AS Numero_Nominas_Pagadas,
    SUM(sp.cantidad) AS Gasto_Total_Sueldos
FROM SueldoPagado sp
LEFT JOIN Escuela_Oficios eo ON sp.OID_EO = eo.OID
LEFT JOIN Apadrinamiento am ON sp.OID_AM = am.OID
GROUP BY sp.OID_EO, sp.OID_AM, eo.Titulo, am.Titulo;


-- =========================================================================
-- BLOQUE 2: VISTAS PRIVADAS DE SEGURIDAD PARA PADRINOS / BENEFACTORES (4 VISTAS)
-- Filtradas automáticamente por el NIF del usuario conectado en MariaDB.
-- Al ejecutarse como root (SQL SECURITY DEFINER), cada padrino accede
-- únicamente a sus propios registros sin permisos sobre las tablas base.
-- =========================================================================

-- -------------------------------------------------------------------------
-- B01: Información de SUS niños apadrinados y su nota media de apadrinamiento
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_Benefactor_Mis_Apadrinados AS
SELECT
    pa.nombre AS Nombre_Apadrinado,
    pa.apellidos AS Apellidos_Apadrinado,
    pa.fechaNacimiento AS Fecha_Nacimiento,
    a.localidad AS Localidad_Estudio,
    am.Titulo AS Mision_Apadrinamiento,
    cp.aportacion AS Cuota_Mensual,
    cp.fecha_inicio AS Inicio_Apadrinamiento,
    cp.fecha_fin AS Fin_Apadrinamiento,
    CASE
        WHEN cp.fecha_inicio > CURRENT_DATE THEN 'Pendiente'
        WHEN cp.fecha_fin IS NULL OR cp.fecha_fin >= CURRENT_DATE THEN 'Vigente'
        ELSE 'Finalizado'
    END AS Estado_Contrato,
    (SELECT ROUND(AVG(nota), 2) FROM NotaApadrinado WHERE OID_A = a.OID) AS Nota_Media_Actual
FROM Benefactor b
JOIN ContratoPadrino cp ON b.OID = cp.OID_Be
JOIN Apadrinado a ON cp.OID_A = a.OID
JOIN Persona pa ON a.OID = pa.OID
JOIN Apadrinamiento am ON a.OID_AM = am.OID
WHERE b.NIF = SUBSTRING_INDEX(USER(), '@', 1)
ORDER BY Estado_Contrato DESC, pa.apellidos, pa.nombre;

-- -------------------------------------------------------------------------
-- B02: Avance escolar detallado (asignaturas y notas) de SUS apadrinados vigentes
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_Benefactor_Avance_Escolar AS
SELECT
    pa.nombre AS Nombre_Apadrinado,
    pa.apellidos AS Apellidos_Apadrinado,
    aa.titulo AS Asignatura,
    na.nota AS Calificacion
FROM Benefactor b
JOIN ContratoPadrino cp ON b.OID = cp.OID_Be
JOIN Apadrinado a ON cp.OID_A = a.OID
JOIN Persona pa ON a.OID = pa.OID
JOIN NotaApadrinado na ON a.OID = na.OID_A
JOIN AsignaturaApadrinado aa ON na.OID_AP = aa.OID
WHERE b.NIF = SUBSTRING_INDEX(USER(), '@', 1)
  AND cp.fecha_inicio <= CURRENT_DATE
  AND (cp.fecha_fin IS NULL OR cp.fecha_fin >= CURRENT_DATE)
  AND (a.fechaFinApadrinado IS NULL OR a.fechaFinApadrinado >= CURRENT_DATE)
  AND DATE_ADD(pa.fechaNacimiento, INTERVAL 18 YEAR) > CURRENT_DATE
ORDER BY pa.apellidos, pa.nombre, aa.titulo;

-- -------------------------------------------------------------------------
-- B03: Histórico de SUS pagos de apadrinamiento y SUS aportaciones a proyectos
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_Benefactor_Mis_Pagos_Aportaciones AS
SELECT
    'Cuota Apadrinamiento' AS Tipo_Movimiento,
    p.fecha AS Fecha,
    p.cantidad AS Importe,
    IFNULL(GROUP_CONCAT(CONCAT(pa.nombre, ' ', pa.apellidos, ' (', tp.importe, ' EUR)') ORDER BY pa.apellidos, pa.nombre SEPARATOR ', '), 'Cuota general') AS Destino
FROM Pago p
JOIN Benefactor b ON p.OID_Be = b.OID
LEFT JOIN TienePago tp ON p.OID = tp.OID_Pa
LEFT JOIN Apadrinado a ON tp.OID_A = a.OID
LEFT JOIN Persona pa ON a.OID = pa.OID
WHERE b.NIF = SUBSTRING_INDEX(USER(), '@', 1)
GROUP BY p.OID, p.fecha, p.cantidad

UNION ALL

SELECT
    'Aportación a Proyecto' AS Tipo_Movimiento,
    ab.fecha AS Fecha,
    ab.cantidad AS Importe,
    pr.titulo AS Destino
FROM Aportacion_B ab
JOIN Benefactor b ON ab.OID_Be = b.OID
JOIN Proyecto pr ON ab.OID_P = pr.OID
WHERE b.NIF = SUBSTRING_INDEX(USER(), '@', 1)
ORDER BY Fecha DESC;

-- -------------------------------------------------------------------------
-- B04: Comunicaciones y noticias recibidas (oculta la valoración interna valoracion_E)
-- -------------------------------------------------------------------------
CREATE OR REPLACE VIEW V_Benefactor_Mis_Comunicaciones AS
SELECT
    am.fecha AS Fecha,
    am.hora AS Hora,
    am.metodoComunicacion AS Canal,
    am.contenido AS Mensaje_Noticia
FROM AccionesMarketing am
JOIN Benefactor b ON am.OID_Be = b.OID
WHERE b.NIF = SUBSTRING_INDEX(USER(), '@', 1)
ORDER BY am.fecha DESC, am.hora DESC;