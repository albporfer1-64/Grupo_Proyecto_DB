-- ============================================================
-- CONSULTAS C11-C14
-- ============================================================

USE practica;   -- Base de datos: practica

-- ------------------------------------------------------------
-- C11. Historial completo de acciones de marketing y seguimiento
-- ------------------------------------------------------------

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
LEFT JOIN Empleado e
    ON am.OID_E = e.OID
LEFT JOIN Persona pe
    ON e.OID = pe.OID
LEFT JOIN Benefactor b
    ON am.OID_Be = b.OID
LEFT JOIN Persona pb
    ON b.OID = pb.OID
ORDER BY
    am.fecha DESC,
    am.hora DESC,
    am.OID DESC;


-- ------------------------------------------------------------
-- C12. Misiones de las tres modalidades por localidad
-- ------------------------------------------------------------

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

ORDER BY
    Localidad,
    Tipo_Mision,
    Titulo;


-- ------------------------------------------------------------
-- C13. Asignaturas impartidas por profesores y media de alumnos
--      actualmente activos, para Oficios y Apadrinamiento
-- ------------------------------------------------------------

-- Escuela de Oficios
SELECT
    'Escuela de Oficios' AS Tipo_Mision,
    t.OID AS ID_Profesor,
    p.nombre AS Nombre_Profesor,
    p.apellidos AS Apellidos_Profesor,
    ao.OID AS ID_Asignatura,
    ao.titulo AS Asignatura,
    AVG(notas.nota) AS Media_Alumnos_Actuales
FROM (
    SELECT DISTINCT
        OID_T,
        OID_AO
    FROM TrabajaEnOficios
) teo
JOIN Trabajador t
    ON teo.OID_T = t.OID
JOIN Persona p
    ON t.OID = p.OID
JOIN AsignaturaOficios ao
    ON teo.OID_AO = ao.OID
LEFT JOIN (
    SELECT
        no.OID_AO,
        no.nota
    FROM NotaOficios no
    JOIN Estudiante_O eo
        ON no.OID_EO = eo.OID
    WHERE
        eo.fecha_fin IS NULL
        OR eo.fecha_fin >= CURRENT_DATE
) notas
    ON ao.OID = notas.OID_AO
WHERE t.rol = 'Profesor'
GROUP BY
    t.OID,
    p.nombre,
    p.apellidos,
    ao.OID,
    ao.titulo

UNION ALL

-- Apadrinamiento
SELECT
    'Apadrinamiento' AS Tipo_Mision,
    t.OID AS ID_Profesor,
    p.nombre AS Nombre_Profesor,
    p.apellidos AS Apellidos_Profesor,
    aa.OID AS ID_Asignatura,
    aa.titulo AS Asignatura,
    AVG(notas.nota) AS Media_Alumnos_Actuales
FROM (
    SELECT DISTINCT
        OID_T,
        OID_AP
    FROM TrabajaEnApadrinado
) tap
JOIN Trabajador t
    ON tap.OID_T = t.OID
JOIN Persona p
    ON t.OID = p.OID
JOIN AsignaturaApadrinado aa
    ON tap.OID_AP = aa.OID
LEFT JOIN (
    SELECT
        na.OID_AP,
        na.nota
    FROM NotaApadrinado na
    JOIN Apadrinado a
        ON na.OID_A = a.OID
    WHERE
        a.fechaFinApadrinado IS NULL
        OR a.fechaFinApadrinado >= CURRENT_DATE
) notas
    ON aa.OID = notas.OID_AP
WHERE t.rol = 'Profesor'
GROUP BY
    t.OID,
    p.nombre,
    p.apellidos,
    aa.OID,
    aa.titulo
ORDER BY
    Tipo_Mision,
    Apellidos_Profesor,
    Nombre_Profesor,
    Asignatura;


-- ------------------------------------------------------------
-- C14. Apadrinados activos, datos del tutor y media académica
--      Sustituye la versión anterior de C14 en consultas.sql
-- ------------------------------------------------------------

SELECT
    p.nombre AS Nombre_Apadrinado,
    p.apellidos AS Apellidos_Apadrinado,
    a.localidad AS Localidad_Estudio,
    a.nombreTutor AS Tutor_Legal,
    a.telefonoTutor AS Telefono_Tutor,
    a.emailTutor AS Email_Tutor,
    (
        SELECT AVG(na.nota)
        FROM NotaApadrinado na
        WHERE na.OID_A = a.OID
    ) AS Nota_Media
FROM Apadrinado a
JOIN Persona p
    ON a.OID = p.OID
WHERE
    a.fechaFinApadrinado IS NULL
    OR a.fechaFinApadrinado >= CURRENT_DATE
ORDER BY
    Nota_Media DESC,
    p.apellidos,
    p.nombre;
