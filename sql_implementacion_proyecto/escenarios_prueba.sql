USE practica;

-- Fecha de referencia para consultar el histórico de la muestra.
SET @fecha_escenarios = DATE('2026-11-29');

-- =========================================================================
-- ARCHIVO DE VALIDACIÓN DE ESCENARIOS DE PRUEBA - PROYECTO ATACHIARARE
-- Cubre: RC01 - RC10 (Requisitos de Conducta) y RN01 - RN03 (Reglas de Negocio)
-- =========================================================================


-- =========================================================================
-- 1. ESCENARIOS DE PRUEBA DE REQUISITOS DE CONDUCTA (RC01 - RC10)
-- =========================================================================

-- -------------------------------------------------------------------------
-- ESCENARIO RC01: Balance económico global y desglosado por misión (Agosto 2026)
-- Esperado:
--   - Apadrinamiento Kpalimé (103): Ingresos 530.00, Gastos 320.00, Balance +210.00
--   - Escuela_Oficios Lomé   (101): Ingresos 400.00, Gastos 250.00, Balance +150.00
--   - Global Consolidado          : Ingresos 930.00, Gastos 570.00, Balance +360.00
-- -------------------------------------------------------------------------
SELECT
    'RC01' AS Escenario,
    ID_Mision AS OID_Mision,
    CASE WHEN Tipo_Mision = 'Escuela de Oficios' THEN 'Escuela_Oficios'
         ELSE Tipo_Mision END AS Tipo_Mision,
    Titulo,
    Localidad,
    FUNC_Balance_Mision(ID_Mision, 'RECAUDACION', 2026, 8) AS Ingresos_EUR,
    FUNC_Balance_Mision(ID_Mision, 'GASTOS', 2026, 8) AS Gastos_EUR,
    FUNC_Balance_Mision(ID_Mision, 'BALANCE', 2026, 8) AS Balance_EUR
FROM V_C12_Misiones_Por_Localidad
WHERE (ID_Mision = 103 AND Tipo_Mision = 'Apadrinamiento')
   OR (ID_Mision = 101 AND Tipo_Mision = 'Escuela de Oficios')
UNION ALL
SELECT
    'RC01' AS Escenario,
    NULL AS OID_Mision,
    'GLOBAL' AS Tipo_Mision,
    'Balance Global Consolidado (Agosto 2026)' AS Titulo,
    'Todas' AS Localidad,
    FUNC_Balance_Global_Misiones('RECAUDACION', 2026, 8),
    FUNC_Balance_Global_Misiones('GASTOS', 2026, 8),
    FUNC_Balance_Global_Misiones('BALANCE', 2026, 8)
ORDER BY OID_Mision DESC;


-- -------------------------------------------------------------------------
-- ESCENARIO RC02: Estado de ejecución y comparación financiera de un proyecto
-- Esperado ("Aula de Informática", OID 1106):
--   - Capital estimado: 6000.00 EUR | Recaudado: 4500.00 EUR (75.00 %)
--   - Coste ejecutado: 4200.00 EUR  | Saldo disponible: +300.00 EUR
-- -------------------------------------------------------------------------
SELECT
    'RC02' AS Escenario,
    eo.Titulo AS Mision,
    eo.Localidad,
    p.titulo AS Proyecto,
    p.capitalEstimado AS Presupuesto_Estimado,
    IFNULL(ap.Total_Recaudado, 0.00) AS Total_Recaudado,
    ROUND((IFNULL(ap.Total_Recaudado, 0.00) / p.capitalEstimado) * 100, 2) AS Porcentaje_Financiacion,
    IFNULL(act.Coste_Ejecutado, 0.00) AS Coste_Ejecutado,
    (IFNULL(ap.Total_Recaudado, 0.00) - IFNULL(act.Coste_Ejecutado, 0.00)) AS Saldo_Disponible
FROM Proyecto p
JOIN ContieneAProyecto cap ON p.OID = cap.OID_P
JOIN Escuela_Oficios eo    ON cap.OID_EO = eo.OID
LEFT JOIN (
    SELECT OID_P, SUM(cantidad) AS Total_Recaudado
    FROM Aportacion_B
    GROUP BY OID_P
) ap ON p.OID = ap.OID_P
LEFT JOIN (
    SELECT OID_P, SUM(coste) AS Coste_Ejecutado
    FROM ActividadProyecto
    GROUP BY OID_P
) act ON p.OID = act.OID_P
WHERE p.OID = 1106;

-- Desglose de aportaciones y actividades del proyecto RC02
SELECT 'RC02 - Aportación' AS Tipo, CONCAT(per.nombre, ' ', per.apellidos) AS Concepto, ab.cantidad AS Importe, ab.fecha
FROM Aportacion_B ab
JOIN Persona per ON ab.OID_Be = per.OID
WHERE ab.OID_P = 1106
UNION ALL
SELECT 'RC02 - Actividad' AS Tipo, actp.titulo AS Concepto, actp.coste AS Importe, actp.fecha_inicio
FROM ActividadProyecto actp
WHERE actp.OID_P = 1106;


-- -------------------------------------------------------------------------
-- ESCENARIO RC03: Auditoría y trazabilidad de pagos de benefactor multi-contrato
-- Esperado: Lucía Fernández (OID 6), 2 contratos vigentes (30 + 25 = 55 EUR)
--           cubiertos por un único Pago (OID 1701) de 55.00 EUR.
-- -------------------------------------------------------------------------
SELECT
    'RC03' AS Escenario,
    CONCAT(pb.nombre, ' ', pb.apellidos) AS Benefactora,
    pg.OID AS OID_Pago,
    pg.fecha AS Fecha_Pago,
    pg.cantidad AS Pago_Conjunto_EUR,
    COUNT(DISTINCT tp.OID_A) AS Num_Apadrinados_Cubiertos,
    GROUP_CONCAT(
        CONCAT(pa.nombre, ' ', pa.apellidos, ' (', tp.importe, ' EUR asignados / ',
               COALESCE(CAST(cp.aportacion AS CHAR), 'sin contrato'), ' EUR pactados)')
        ORDER BY pa.OID SEPARATOR ' + '
    ) AS Detalle_Contratos,
    SUM(tp.importe) AS Importe_Distribuido,
    SUM(cp.aportacion) AS Suma_Cuotas_Comprometidas,
    pg.cantidad - SUM(tp.importe) AS Importe_Sin_Asignar,
    SUM(tp.importe - cp.aportacion) AS Diferencia_Respecto_A_Cuotas
FROM Pago pg
JOIN Persona pb          ON pg.OID_Be = pb.OID
JOIN TienePago tp        ON pg.OID = tp.OID_Pa
JOIN Persona pa          ON tp.OID_A = pa.OID
LEFT JOIN ContratoPadrino cp ON cp.OID_Be = pg.OID_Be
                        AND cp.OID_A = tp.OID_A
                        AND cp.fecha_inicio <= pg.fecha
                        AND (cp.fecha_fin IS NULL OR cp.fecha_fin >= pg.fecha)
WHERE pg.OID = 1701
GROUP BY pg.OID, pb.nombre, pb.apellidos, pg.fecha, pg.cantidad;


-- -------------------------------------------------------------------------
-- ESCENARIO RC04: Boletín académico de apadrinado y datos del tutor legal
-- Esperado: Bakari Sow (Lomé), tutor Koffi Sow, Matemáticas 3 (8.00) y
--           Francés 2 (9.00) impartidas por Ama Tetteh -> Media 8.50.
-- -------------------------------------------------------------------------
SELECT
    'RC04' AS Escenario,
    CONCAT(pa.nombre, ' ', pa.apellidos) AS Apadrinado,
    am.Titulo AS Mision,
    am.Localidad,
    a.nombreTutor AS Tutor_Legal,
    a.telefonoTutor AS Telefono_Tutor,
    a.emailTutor AS Email_Tutor,
    aa.titulo AS Asignatura,
    CONCAT(pt.nombre, ' ', pt.apellidos) AS Profesora,
    na.nota AS Calificacion,
    (SELECT ROUND(AVG(nota), 2) FROM NotaApadrinado WHERE OID_A = a.OID) AS Media_Expediente
FROM Apadrinado a
JOIN Persona pa              ON a.OID = pa.OID
JOIN Apadrinamiento am       ON a.OID_AM = am.OID
JOIN NotaApadrinado na       ON a.OID = na.OID_A
JOIN AsignaturaApadrinado aa ON na.OID_AP = aa.OID
JOIN TrabajaEnApadrinado tea ON aa.OID = tea.OID_AP
JOIN Persona pt              ON tea.OID_T = pt.OID
WHERE a.OID = 39;


-- -------------------------------------------------------------------------
-- ESCENARIO RC05: Expediente académico de estudiantes de oficios y becados
-- Esperado:
--   - Amina Diop (OID 41, Estudiante_O): Curso Carpintería, Corte y Ensamblaje (9), Seguridad en Taller (8)
--   - Kofi Agbeko (OID 42, Estudiante_B): Ingeniería Agrícola en Universidad de Lomé
-- -------------------------------------------------------------------------
SELECT
    'RC05 - Oficios' AS Perfil,
    CONCAT(p.nombre, ' ', p.apellidos) AS Estudiante,
    eo_m.Titulo AS Mision,
    c.Titulo AS Curso_O_Estudios,
    ao.titulo AS Asignatura_O_Destino,
    CAST(no_t.nota AS CHAR) AS Nota_O_Vigencia
FROM Estudiante_O eo
JOIN Persona p               ON eo.OID = p.OID
JOIN Escuela_Oficios eo_m    ON eo.OID_EO = eo_m.OID
JOIN NotaOficios no_t        ON eo.OID = no_t.OID_EO
JOIN AsignaturaOficios ao    ON no_t.OID_AO = ao.OID
JOIN ContieneAAsignatura caa ON ao.OID = caa.OID_AO
JOIN Curso c                 ON caa.OID_C = c.OID AND c.escuelaOficio = eo.OID_EO
WHERE eo.OID = 41

UNION ALL

SELECT
    'RC05 - Becado' AS Perfil,
    CONCAT(p.nombre, ' ', p.apellidos) AS Estudiante,
    b_m.Titulo AS Mision,
    eb.QueEstudia AS Curso_O_Estudios,
    eb.Destino AS Asignatura_O_Destino,
    CONCAT(eb.fecha_inicio, ' a ', IFNULL(CAST(eb.fecha_fin AS CHAR), 'Vigente')) AS Nota_O_Vigencia
FROM Estudiante_B eb
JOIN Persona p  ON eb.OID = p.OID
JOIN Becados b_m ON eb.becado = b_m.OID
WHERE eb.OID = 42;


-- -------------------------------------------------------------------------
-- ESCENARIO RC06: Cuadro docente y personal operativo por contrato vigente
-- Esperado: Excluye el contrato cerrado de Paul Yao (2024) y muestra solo
--           los contratos vigentes de Paul Yao y Mireille Akakpo con sus asignaturas.
-- -------------------------------------------------------------------------
SELECT
    'RC06' AS Escenario,
    CONCAT(p.nombre, ' ', p.apellidos) AS Trabajador,
    t.rol AS Rol,
    ct.OID AS OID_Contrato_Vigente,
    ct.fecha_inicio,
    ct.fecha_fin,
    COALESCE(eo.Titulo, am.Titulo) AS Mision,
    COALESCE(eo.Localidad, am.Localidad) AS Localidad,
    COALESCE(ao.titulo, aa.titulo, 'Sin docencia asignada') AS Asignatura_Impartida
FROM Trabajador t
JOIN Persona p                ON t.OID = p.OID
JOIN ContratoTrabajador ct    ON t.OID = ct.OID_T
LEFT JOIN Escuela_Oficios eo  ON ct.OID_EO = eo.OID
LEFT JOIN Apadrinamiento am   ON ct.OID_AM = am.OID
LEFT JOIN TrabajaEnOficios teo     ON t.OID = teo.OID_T AND ct.OID_EO IS NOT NULL
LEFT JOIN AsignaturaOficios ao     ON teo.OID_AO = ao.OID
LEFT JOIN TrabajaEnApadrinado tea  ON t.OID = tea.OID_T AND ct.OID_AM IS NOT NULL
LEFT JOIN AsignaturaApadrinado aa  ON tea.OID_AP = aa.OID
WHERE t.OID IN (43, 44)
  AND ct.fecha_inicio <= @fecha_escenarios
  AND (ct.fecha_fin IS NULL OR ct.fecha_fin >= @fecha_escenarios)
ORDER BY Trabajador, Asignatura_Impartida;


-- -------------------------------------------------------------------------
-- ESCENARIO RC07: Alerta automática ante impago total o parcial (Noviembre 2026)
-- Esperado:
--   - Carlos Ruiz -> Youssef Traoré (Cuota 40.00, Pagado 15.00, Pendiente 25.00)
--   - Elena Morales -> Afiavi Kouassi (Cuota 30.00, Pagado 0.00, Pendiente 30.00)
-- -------------------------------------------------------------------------
CALL PROC_Revisar_Impagos_Mes(11, 2026);

-- Una vez cerrado el apadrinamiento en octubre, el contrato aún abierto
-- de Youssef (1613) no debe producir un aviso de noviembre.
SELECT 'RC07 - Apadrinamiento cerrado antes del mes' AS Escenario;
START TRANSACTION;
UPDATE Apadrinado SET fechaFinApadrinado = '2026-10-25' WHERE OID = 46;
CALL PROC_Revisar_Impagos_Mes(11, 2026);
ROLLBACK;


-- -------------------------------------------------------------------------
-- ESCENARIO RC08: Aviso preventivo por proximidad a los 18 años (Noviembre 2026)
-- Esperado: Detecta a Sena Kpegba (cumple 18 el 2026-12-15) con contrato vigente
--           en Kpalimé y sugiere transición a Escuela_Oficios (Kpalimé) o Becados.
-- -------------------------------------------------------------------------
CALL PROC_Avisar_Fin_Apadrinamiento(@fecha_escenarios, 30);

-- -------------------------------------------------------------------------
-- ESCENARIO RC09: Planificación de campañas respetando disponibilidad horaria
-- Esperado: Laura Gómez llama a Carlos Ruiz (11:15 en 10:00-13:00, MUY_BIEN)
--           y a Sofía Martín (18:30 en 17:00-20:00, BIEN), ambas DENTRO DE FRANJA.
-- -------------------------------------------------------------------------
SELECT
    'RC09' AS Escenario,
    CONCAT(pe.nombre, ' ', pe.apellidos) AS Empleada,
    e.rol AS Rol_Empleada,
    CONCAT(pb.nombre, ' ', pb.apellidos) AS Benefactor,
    b.horasPosiblesLlamadas AS Franja_Preferida,
    amk.fecha AS Fecha_Llamada,
    amk.hora AS Hora_Llamada,
    amk.valoracion_E AS Valoracion,
    CASE
        WHEN amk.hora BETWEEN
             TIME(TRIM(SUBSTRING_INDEX(b.horasPosiblesLlamadas, '-', 1)))
             AND TIME(TRIM(SUBSTRING_INDEX(b.horasPosiblesLlamadas, '-', -1)))
        THEN 'RESPETA FRANJA HORARIA'
        WHEN b.horasPosiblesLlamadas IS NULL THEN 'SIN FRANJA REGISTRADA'
        ELSE 'FUERA DE FRANJA'
    END AS Verificacion_Horario
FROM AccionesMarketing amk
JOIN Empleado e   ON amk.OID_E = e.OID
JOIN Persona pe   ON e.OID = pe.OID
JOIN Benefactor b ON amk.OID_Be = b.OID
JOIN Persona pb   ON b.OID = pb.OID
WHERE amk.OID IN (1908, 1909)
ORDER BY amk.hora;


-- -------------------------------------------------------------------------
-- ESCENARIO RC10: Histórico de nóminas abonadas frente al contrato activo
-- Esperado: Kwami Mensah (sueldo 180.00 EUR en Escuela_Oficios Sokodé):
--   - Sep 2026: 180.00 (0.00, CONFORME)
--   - Oct 2026: 180.00 (0.00, CONFORME)
--   - Nov 2026: 150.00 (-30.00, DISCREPANCIA)
-- -------------------------------------------------------------------------
SELECT
    'RC10' AS Escenario,
    CONCAT(p.nombre, ' ', p.apellidos) AS Trabajador,
    eo.Titulo AS Mision,
    eo.Localidad,
    ct.sueldo AS Sueldo_Contractual_EUR,
    sp.fecha AS Fecha_Nomina,
    sp.cantidad AS Nomina_Abonada_EUR,
    (sp.cantidad - ct.sueldo) AS Diferencia_EUR,
    CASE
        WHEN sp.cantidad = ct.sueldo THEN 'CONFORME'
        ELSE 'DISCREPANCIA DETECTADA'
    END AS Estado_Nomina
FROM SueldoPagado sp
JOIN Trabajador t         ON sp.OID_T = t.OID
JOIN Persona p            ON t.OID = p.OID
JOIN ContratoTrabajador ct ON ct.OID_T = t.OID
                          AND ct.OID_EO = sp.OID_EO
                          AND ct.fecha_inicio <= sp.fecha
                          AND (ct.fecha_fin IS NULL OR ct.fecha_fin >= sp.fecha)
JOIN Escuela_Oficios eo   ON sp.OID_EO = eo.OID
WHERE sp.OID_T = 52
ORDER BY sp.fecha;


-- =========================================================================
-- 2. ESCENARIOS DE PRUEBA DE REGLAS DE NEGOCIO (RN01 - RN03)
-- Nota: Se ejecutan en un procedimiento temporal con ROLLBACK por cada prueba
-- para disparar realmente los triggers (TRG_RN01, TRG_RN02, TRG_RN03),
-- registrar el resultado y mantener el script 100% re-ejecutable.
-- =========================================================================

-- Estado previo válido de RN02 (Mamadou Kone: 1 histórico cerrado + 1 vigente)
SELECT
    'RN02 - Estado previo válido' AS Escenario,
    CONCAT(pa.nombre, ' ', pa.apellidos) AS Apadrinado,
    CONCAT(pb.nombre, ' ', pb.apellidos) AS Benefactor,
    cp.fecha_inicio,
    cp.fecha_fin,
    CASE WHEN cp.fecha_inicio > @fecha_escenarios THEN 'PENDIENTE'
         WHEN cp.fecha_fin IS NULL OR cp.fecha_fin >= @fecha_escenarios THEN 'VIGENTE'
         ELSE 'HISTORICO' END AS Estado
FROM ContratoPadrino cp
JOIN Persona pa ON cp.OID_A = pa.OID
JOIN Persona pb ON cp.OID_Be = pb.OID
WHERE cp.OID_A = 55
ORDER BY cp.fecha_inicio;

DELIMITER //

DROP PROCEDURE IF EXISTS PROC_Ejecutar_Pruebas_RN //
CREATE PROCEDURE PROC_Ejecutar_Pruebas_RN()
BEGIN
    DECLARE v_error BOOLEAN DEFAULT FALSE;
    DECLARE v_msg   VARCHAR(255) DEFAULT '';

    -- Solo los errores de negocio (SIGNAL 45000) pueden contar como rechazos previstos.
    DECLARE CONTINUE HANDLER FOR SQLSTATE '45000'
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
        SET v_error = TRUE;
    END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS TMP_Resultados_RN;
    CREATE TEMPORARY TABLE TMP_Resultados_RN (
        Escenario            VARCHAR(60),
        Comportamiento_Esperado VARCHAR(20),
        Resultado_Obtenido   VARCHAR(20),
        Veredicto            VARCHAR(10),
        Mensaje_Sistema      VARCHAR(255)
    );

    -- ---------------------------------------------------------------------
    -- RN01 (Caso VÁLIDO): Amina Diop (OID 53) cerró su apadrinamiento el
    -- 2026-06-14 al cumplir 18 años y pasa a Estudiante_B el 2026-09-01.
    -- ---------------------------------------------------------------------
    SET v_error = FALSE;
    SET v_msg = 'Operación ejecutada sin errores.';
    START TRANSACTION;
        INSERT INTO Estudiante_B (OID, Correo, Telefono, QueEstudia, Destino, fecha_inicio, fecha_fin, becado)
        VALUES (53, 'amina.diop.beca@univ-lome.tg', '+22891998877', 'Medicina', 'Universidad de Lomé', '2026-09-01', NULL, 105);
    ROLLBACK;
    INSERT INTO TMP_Resultados_RN VALUES (
        'RN01 - Caso válido (Amina Diop -> Estudiante_B)',
        'PERMITIDO',
        IF(v_error, 'BLOQUEADO', 'PERMITIDO'),
        IF(NOT v_error, 'OK', 'FALLO'),
        v_msg
    );

    -- ---------------------------------------------------------------------
    -- RN01 (Caso INVÁLIDO): Yao Mensah (OID 54, nacido 2007-03-10, 19 años)
    -- intenta registrarse como Apadrinado activo (fechaFinApadrinado = NULL).
    -- ---------------------------------------------------------------------
    SET v_error = FALSE;
    SET v_msg = 'Operación ejecutada sin errores.';
    START TRANSACTION;
        INSERT INTO Apadrinado (OID, fechaFinApadrinado, localidad, nombreTutor, telefonoTutor, emailTutor, OID_AM)
        VALUES (54, NULL, 'Kpalimé', 'Koku Mensah', '+22890123987', 'koku.mensah@togo.tg', 103);
    ROLLBACK;
    INSERT INTO TMP_Resultados_RN VALUES (
        'RN01 - Caso inválido (Yao Mensah, 19 años -> Apadrinado)',
        'BLOQUEADO',
        IF(v_error, 'BLOQUEADO', 'PERMITIDO'),
        IF(v_error AND v_msg LIKE 'RN01:%', 'OK', 'FALLO'),
        v_msg
    );

    -- ---------------------------------------------------------------------
    -- RN02 (Caso INVÁLIDO): Intento de registrar un 2º ContratoPadrino
    -- vigente simultáneo para Mamadou Kone (55) con Pedro Sánchez (58)
    -- sin haber cerrado el contrato vigente de Marta López (57).
    -- ---------------------------------------------------------------------
    SET v_error = FALSE;
    SET v_msg = 'Operación ejecutada sin errores.';
    START TRANSACTION;
        INSERT INTO ContratoPadrino (OID, aportacion, fecha_inicio, fecha_fin, OID_Be, OID_A)
        VALUES (1699, 35.00, '2026-11-29', NULL, 58, 55);
    ROLLBACK;
    INSERT INTO TMP_Resultados_RN VALUES (
        'RN02 - Caso inválido (2º contrato vigente Mamadou Kone)',
        'BLOQUEADO',
        IF(v_error, 'BLOQUEADO', 'PERMITIDO'),
        IF(v_error AND v_msg LIKE 'RN02:%', 'OK', 'FALLO'),
        v_msg
    );

    -- ---------------------------------------------------------------------
    -- RN03 (Caso VÁLIDO): Laura Gómez (OID 50), que ya es Empleado, se da
    -- de alta también como Benefactor (solapamiento permitido sin ayuda activa).
    -- ---------------------------------------------------------------------
    SET v_error = FALSE;
    SET v_msg = 'Operación ejecutada sin errores.';
    START TRANSACTION;
        INSERT INTO Benefactor (OID, NIF, telefono, horasPosiblesLlamadas, correo, individuo, cuenta_bancaria)
        VALUES (50, '53901678L', '+34680901020', '18:00-20:00', 'laura.gomez.benefactora@correo.es', TRUE, 'ES2800491500058888999900');
    ROLLBACK;
    INSERT INTO TMP_Resultados_RN VALUES (
        'RN03 - Caso válido (Laura Gómez: Empleado + Benefactor)',
        'PERMITIDO',
        IF(v_error, 'BLOQUEADO', 'PERMITIDO'),
        IF(NOT v_error, 'OK', 'FALLO'),
        v_msg
    );

    -- ---------------------------------------------------------------------
    -- RN03 (Caso INVÁLIDO 1): Komla Tossou (OID 59, Estudiante_O activo)
    -- intenta darse de alta simultáneamente como Trabajador.
    -- ---------------------------------------------------------------------
    SET v_error = FALSE;
    SET v_msg = 'Operación ejecutada sin errores.';
    START TRANSACTION;
        INSERT INTO Trabajador (OID, NIF, correo, telefono, rol)
        VALUES (59, 'TG-9999991Z', 'komla.trabajador@atachiarare.org', '+22894999111', 'Ayudante de Taller');
    ROLLBACK;
    INSERT INTO TMP_Resultados_RN VALUES (
        'RN03 - Caso inválido 1 (Komla Tossou: Est_O -> Trabajador)',
        'BLOQUEADO',
        IF(v_error, 'BLOQUEADO', 'PERMITIDO'),
        IF(v_error AND v_msg LIKE 'RN03:%', 'OK', 'FALLO'),
        v_msg
    );

    -- ---------------------------------------------------------------------
    -- RN03 (Caso INVÁLIDO 2): Komla Tossou (OID 59, Estudiante_O activo)
    -- intenta darse de alta simultáneamente como Estudiante_B.
    -- ---------------------------------------------------------------------
    SET v_error = FALSE;
    SET v_msg = 'Operación ejecutada sin errores.';
    START TRANSACTION;
        INSERT INTO Estudiante_B (OID, Correo, Telefono, QueEstudia, Destino, fecha_inicio, fecha_fin, becado)
        VALUES (59, 'komla.becado@univ-lome.tg', '+22891999222', 'Ingeniería Civil', 'Universidad de Lomé', '2026-09-01', NULL, 105);
    ROLLBACK;
    INSERT INTO TMP_Resultados_RN VALUES (
        'RN03 - Caso inválido 2 (Komla Tossou: Est_O -> Estudiante_B)',
        'BLOQUEADO',
        IF(v_error, 'BLOQUEADO', 'PERMITIDO'),
        IF(v_error AND v_msg LIKE 'RN03:%', 'OK', 'FALLO'),
        v_msg
    );

    -- La reactivación de un histórico debe aplicar también RN01.
    SET v_error = FALSE;
    SET v_msg = 'Operación ejecutada sin errores.';
    START TRANSACTION;
        UPDATE Apadrinado SET fechaFinApadrinado = NULL WHERE OID = 53;
    ROLLBACK;
    INSERT INTO TMP_Resultados_RN VALUES (
        'RN01 - Reactivación de apadrinamiento a los 18 años',
        'BLOQUEADO', IF(v_error, 'BLOQUEADO', 'PERMITIDO'),
        IF(v_error AND v_msg LIKE 'RN01:%', 'OK', 'FALLO'), v_msg
    );

    -- RN02 comprueba el solapamiento incluso entre fechas futuras.
    SET v_error = FALSE;
    SET v_msg = 'Operación ejecutada sin errores.';
    START TRANSACTION;
        INSERT INTO ContratoPadrino (OID, aportacion, fecha_inicio, fecha_fin, OID_Be, OID_A)
        VALUES (1698, 35.00, '2027-01-01', '2027-02-01', 56, 55);
    ROLLBACK;
    INSERT INTO TMP_Resultados_RN VALUES (
        'RN02 - Contrato futuro solapado',
        'BLOQUEADO', IF(v_error, 'BLOQUEADO', 'PERMITIDO'),
        IF(v_error AND v_msg LIKE 'RN02:%', 'OK', 'FALLO'), v_msg
    );

    -- La exclusividad se aplica también si el rol de empleado existía antes.
    SET v_error = FALSE;
    SET v_msg = 'Operación ejecutada sin errores.';
    START TRANSACTION;
        INSERT INTO Estudiante_O (OID, correo, telefono, fecha_inicio, fecha_fin, OID_EO)
        VALUES (50, 'laura.alumna@oficios.tg', '+22892991177', '2026-11-01', NULL, 101);
    ROLLBACK;
    INSERT INTO TMP_Resultados_RN VALUES (
        'RN03 - Empleado previo intenta recibir ayuda activa',
        'BLOQUEADO', IF(v_error, 'BLOQUEADO', 'PERMITIDO'),
        IF(v_error AND v_msg LIKE 'RN03:%', 'OK', 'FALLO'), v_msg
    );

    -- Al editar el contrato abierto, no puede invadir el historial anterior.
    SET v_error = FALSE;
    SET v_msg = 'Operación ejecutada sin errores.';
    START TRANSACTION;
        UPDATE ContratoPadrino SET fecha_inicio = '2025-12-31'
        WHERE OID_A = 55 AND fecha_inicio = '2026-01-01' AND fecha_fin IS NULL;
    ROLLBACK;
    INSERT INTO TMP_Resultados_RN VALUES (
        'RN02 - Edición de un contrato con solapamiento',
        'BLOQUEADO', IF(v_error, 'BLOQUEADO', 'PERMITIDO'),
        IF(v_error AND v_msg LIKE 'RN02:%', 'OK', 'FALLO'), v_msg
    );

    SELECT * FROM TMP_Resultados_RN;
    DROP TEMPORARY TABLE IF EXISTS TMP_Resultados_RN;
END //

DELIMITER ;

-- Ejecutar la batería completa de RN01 - RN03 y limpiar el procedimiento auxiliar
CALL PROC_Ejecutar_Pruebas_RN();
DROP PROCEDURE IF EXISTS PROC_Ejecutar_Pruebas_RN;