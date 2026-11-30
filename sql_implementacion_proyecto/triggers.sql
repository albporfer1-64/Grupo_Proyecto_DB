USE practica;

-- =========================================================================
-- 6.5 SCRIPT DE CREACIÓN DE TRIGGERS ASOCIADOS A REGLAS DE NEGOCIO
-- Nota: Ejecutar después del poblado inicial (6.2) para no bloquear históricos
-- =========================================================================
DELIMITER //

-- -------------------------------------------------------------------------
-- RN01: Límite de edad en Apadrinamiento (Solo menores de 18 años)
-- -------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS PROC_Validar_Edad_Apadrinado //
CREATE PROCEDURE PROC_Validar_Edad_Apadrinado(IN p_OID INT, IN p_fecha_fin DATE)
READS SQL DATA
BEGIN
    DECLARE v_fecha_nac DATE;
    SELECT fechaNacimiento INTO v_fecha_nac FROM Persona WHERE OID = p_OID;

    IF p_fecha_fin IS NULL OR p_fecha_fin > CURRENT_DATE THEN
        IF v_fecha_nac IS NULL OR v_fecha_nac > CURRENT_DATE
           OR DATE_ADD(v_fecha_nac, INTERVAL 18 YEAR) <= CURRENT_DATE THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN01: El apadrinamiento activo requiere una fecha de nacimiento válida y ser menor de 18 años.';
        END IF;
    END IF;

    IF p_fecha_fin > DATE_ADD(v_fecha_nac, INTERVAL 18 YEAR) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN01: La fecha de fin no puede superar el día en que se cumplen 18 años.';
    END IF;
END //

DROP TRIGGER IF EXISTS TRG_RN01_Apadrinado_Edad //
CREATE TRIGGER TRG_RN01_Apadrinado_Edad
BEFORE INSERT ON Apadrinado
FOR EACH ROW
BEGIN
    CALL PROC_Validar_Edad_Apadrinado(NEW.OID, NEW.fechaFinApadrinado);
END //


DROP TRIGGER IF EXISTS TRG_RN01_Apadrinado_Edad_UPD //
CREATE TRIGGER TRG_RN01_Apadrinado_Edad_UPD
BEFORE UPDATE ON Apadrinado
FOR EACH ROW
BEGIN
    IF NEW.OID <> OLD.OID OR NOT (NEW.fechaFinApadrinado <=> OLD.fechaFinApadrinado) THEN
        CALL PROC_Validar_Edad_Apadrinado(NEW.OID, NEW.fechaFinApadrinado);
    END IF;
END //

DROP TRIGGER IF EXISTS TRG_RN01_Persona_Nacimiento_UPD //
CREATE TRIGGER TRG_RN01_Persona_Nacimiento_UPD
BEFORE UPDATE ON Persona
FOR EACH ROW
BEGIN
    IF NOT (NEW.fechaNacimiento <=> OLD.fechaNacimiento)
       AND EXISTS (
           SELECT 1 FROM Apadrinado a
           WHERE a.OID = OLD.OID
             AND (
                 ((a.fechaFinApadrinado IS NULL OR a.fechaFinApadrinado > CURRENT_DATE)
                    AND (NEW.fechaNacimiento IS NULL OR NEW.fechaNacimiento > CURRENT_DATE
                         OR DATE_ADD(NEW.fechaNacimiento, INTERVAL 18 YEAR) <= CURRENT_DATE))
                 OR a.fechaFinApadrinado > DATE_ADD(NEW.fechaNacimiento, INTERVAL 18 YEAR)
             )
       ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN01: La fecha de nacimiento es incompatible con el apadrinamiento registrado.';
    END IF;
END //


-- -------------------------------------------------------------------------
-- RN02: Los intervalos de contratos del mismo apadrinado no pueden solaparse
-- -------------------------------------------------------------------------

DROP TRIGGER IF EXISTS TRG_RN02_ContratoPadrino_INS //
CREATE TRIGGER TRG_RN02_ContratoPadrino_INS
BEFORE INSERT ON ContratoPadrino
FOR EACH ROW
BEGIN
    DECLARE v_apadrinado INT;
    DECLARE v_contratos_solapados INT;

    SELECT OID INTO v_apadrinado FROM Apadrinado WHERE OID = NEW.OID_A FOR UPDATE;

    SELECT COUNT(*) INTO v_contratos_solapados
    FROM ContratoPadrino
    WHERE OID_A = NEW.OID_A
      AND (NEW.fecha_fin IS NULL OR fecha_inicio <= NEW.fecha_fin)
      AND (fecha_fin IS NULL OR NEW.fecha_inicio <= fecha_fin)
    LOCK IN SHARE MODE;

    IF v_contratos_solapados > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN02: Las fechas se solapan con otro contrato del apadrinado.';
    END IF;
END //

DROP TRIGGER IF EXISTS TRG_RN02_ContratoPadrino_UPD //
CREATE TRIGGER TRG_RN02_ContratoPadrino_UPD
BEFORE UPDATE ON ContratoPadrino
FOR EACH ROW
BEGIN
    DECLARE v_apadrinado INT;
    DECLARE v_contratos_solapados INT;

    SELECT OID INTO v_apadrinado FROM Apadrinado WHERE OID = NEW.OID_A FOR UPDATE;

    SELECT COUNT(*) INTO v_contratos_solapados
    FROM ContratoPadrino
    WHERE OID_A = NEW.OID_A
      AND OID <> OLD.OID
      AND (NEW.fecha_fin IS NULL OR fecha_inicio <= NEW.fecha_fin)
      AND (fecha_fin IS NULL OR NEW.fecha_inicio <= fecha_fin)
    LOCK IN SHARE MODE;

    IF v_contratos_solapados > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'RN02: Las fechas se solapan con otro contrato del apadrinado.';
    END IF;
END //


-- -------------------------------------------------------------------------
-- RN03: Una ayuda activa es incompatible con otras ayudas o roles.
-- Los roles de Trabajador, Empleado y Benefactor sí pueden coexistir entre ellos.
-- -------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS PROC_Validar_Exclusividad_Ayuda //
CREATE PROCEDURE PROC_Validar_Exclusividad_Ayuda(IN p_OID INT, IN p_subclase VARCHAR(20), IN p_activa BOOLEAN)
BEGIN
    DECLARE v_persona INT;

    IF p_activa THEN
        SELECT OID INTO v_persona FROM Persona WHERE OID = p_OID FOR UPDATE;

        IF (p_subclase <> 'Apadrinado' AND EXISTS (
            SELECT 1 FROM Apadrinado a
            WHERE a.OID = p_OID AND ((a.fechaFinApadrinado IS NULL OR a.fechaFinApadrinado >= CURRENT_DATE)
          AND DATE_ADD((SELECT fechaNacimiento FROM Persona WHERE OID = p_OID), INTERVAL 18 YEAR) > CURRENT_DATE)
            LOCK IN SHARE MODE
        ))
           OR (p_subclase <> 'Estudiante_B' AND EXISTS (
            SELECT 1 FROM Estudiante_B a
            WHERE a.OID = p_OID AND (a.fecha_fin IS NULL OR a.fecha_fin >= CURRENT_DATE)
            LOCK IN SHARE MODE
        ))
           OR (p_subclase <> 'Estudiante_O' AND EXISTS (
            SELECT 1 FROM Estudiante_O a
            WHERE a.OID = p_OID AND (a.fecha_fin IS NULL OR a.fecha_fin >= CURRENT_DATE)
            LOCK IN SHARE MODE
        ))
           OR (p_subclase IN ('Apadrinado', 'Estudiante_B', 'Estudiante_O') AND EXISTS (
            SELECT 1 FROM Trabajador a WHERE a.OID = p_OID LOCK IN SHARE MODE
        ))
           OR (p_subclase IN ('Apadrinado', 'Estudiante_B', 'Estudiante_O') AND EXISTS (
            SELECT 1 FROM Empleado a WHERE a.OID = p_OID LOCK IN SHARE MODE
        ))
           OR (p_subclase IN ('Apadrinado', 'Estudiante_B', 'Estudiante_O') AND EXISTS (
            SELECT 1 FROM Benefactor a WHERE a.OID = p_OID LOCK IN SHARE MODE
        )) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'RN03: Una ayuda activa es incompatible con otra ayuda o rol de la persona.';
        END IF;
    END IF;
END //

DROP TRIGGER IF EXISTS TRG_RN03_Apadrinado_INS //
CREATE TRIGGER TRG_RN03_Apadrinado_INS
BEFORE INSERT ON Apadrinado
FOR EACH ROW
BEGIN
    CALL PROC_Validar_Exclusividad_Ayuda(NEW.OID, 'Apadrinado', (NEW.fechaFinApadrinado IS NULL OR NEW.fechaFinApadrinado >= CURRENT_DATE)
        AND DATE_ADD((SELECT fechaNacimiento FROM Persona WHERE OID = NEW.OID), INTERVAL 18 YEAR) > CURRENT_DATE);
END //

DROP TRIGGER IF EXISTS TRG_RN03_Apadrinado_UPD //
CREATE TRIGGER TRG_RN03_Apadrinado_UPD
BEFORE UPDATE ON Apadrinado
FOR EACH ROW
BEGIN
    CALL PROC_Validar_Exclusividad_Ayuda(NEW.OID, 'Apadrinado', (NEW.fechaFinApadrinado IS NULL OR NEW.fechaFinApadrinado >= CURRENT_DATE)
        AND DATE_ADD((SELECT fechaNacimiento FROM Persona WHERE OID = NEW.OID), INTERVAL 18 YEAR) > CURRENT_DATE);
END //

DROP TRIGGER IF EXISTS TRG_RN03_Estudiante_B_INS //
CREATE TRIGGER TRG_RN03_Estudiante_B_INS
BEFORE INSERT ON Estudiante_B
FOR EACH ROW
BEGIN
    CALL PROC_Validar_Exclusividad_Ayuda(NEW.OID, 'Estudiante_B', (NEW.fecha_fin IS NULL OR NEW.fecha_fin >= CURRENT_DATE));
END //

DROP TRIGGER IF EXISTS TRG_RN03_Estudiante_B_UPD //
CREATE TRIGGER TRG_RN03_Estudiante_B_UPD
BEFORE UPDATE ON Estudiante_B
FOR EACH ROW
BEGIN
    CALL PROC_Validar_Exclusividad_Ayuda(NEW.OID, 'Estudiante_B', (NEW.fecha_fin IS NULL OR NEW.fecha_fin >= CURRENT_DATE));
END //

DROP TRIGGER IF EXISTS TRG_RN03_Estudiante_O_INS //
CREATE TRIGGER TRG_RN03_Estudiante_O_INS
BEFORE INSERT ON Estudiante_O
FOR EACH ROW
BEGIN
    CALL PROC_Validar_Exclusividad_Ayuda(NEW.OID, 'Estudiante_O', (NEW.fecha_fin IS NULL OR NEW.fecha_fin >= CURRENT_DATE));
END //

DROP TRIGGER IF EXISTS TRG_RN03_Estudiante_O_UPD //
CREATE TRIGGER TRG_RN03_Estudiante_O_UPD
BEFORE UPDATE ON Estudiante_O
FOR EACH ROW
BEGIN
    CALL PROC_Validar_Exclusividad_Ayuda(NEW.OID, 'Estudiante_O', (NEW.fecha_fin IS NULL OR NEW.fecha_fin >= CURRENT_DATE));
END //

DROP TRIGGER IF EXISTS TRG_RN03_Trabajador_INS //
CREATE TRIGGER TRG_RN03_Trabajador_INS
BEFORE INSERT ON Trabajador
FOR EACH ROW
BEGIN
    CALL PROC_Validar_Exclusividad_Ayuda(NEW.OID, 'Trabajador', TRUE);
END //

DROP TRIGGER IF EXISTS TRG_RN03_Trabajador_UPD //
CREATE TRIGGER TRG_RN03_Trabajador_UPD
BEFORE UPDATE ON Trabajador
FOR EACH ROW
BEGIN
    IF NEW.OID <> OLD.OID THEN
        CALL PROC_Validar_Exclusividad_Ayuda(NEW.OID, 'Trabajador', TRUE);
    END IF;
END //

DROP TRIGGER IF EXISTS TRG_RN03_Empleado_INS //
CREATE TRIGGER TRG_RN03_Empleado_INS
BEFORE INSERT ON Empleado
FOR EACH ROW
BEGIN
    CALL PROC_Validar_Exclusividad_Ayuda(NEW.OID, 'Empleado', TRUE);
END //

DROP TRIGGER IF EXISTS TRG_RN03_Empleado_UPD //
CREATE TRIGGER TRG_RN03_Empleado_UPD
BEFORE UPDATE ON Empleado
FOR EACH ROW
BEGIN
    IF NEW.OID <> OLD.OID THEN
        CALL PROC_Validar_Exclusividad_Ayuda(NEW.OID, 'Empleado', TRUE);
    END IF;
END //

DROP TRIGGER IF EXISTS TRG_RN03_Benefactor_INS //
CREATE TRIGGER TRG_RN03_Benefactor_INS
BEFORE INSERT ON Benefactor
FOR EACH ROW
BEGIN
    CALL PROC_Validar_Exclusividad_Ayuda(NEW.OID, 'Benefactor', TRUE);
END //

DROP TRIGGER IF EXISTS TRG_RN03_Benefactor_UPD //
CREATE TRIGGER TRG_RN03_Benefactor_UPD
BEFORE UPDATE ON Benefactor
FOR EACH ROW
BEGIN
    IF NEW.OID <> OLD.OID THEN
        CALL PROC_Validar_Exclusividad_Ayuda(NEW.OID, 'Benefactor', TRUE);
    END IF;
END //

-- -------------------------------------------------------------------------
-- Integridad de los importes asignados en cada pago (RC03 y RC07)
-- -------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS PROC_Validar_Importe_Asignado //
CREATE PROCEDURE PROC_Validar_Importe_Asignado(IN p_pago INT, IN p_anterior INT, IN p_importe DECIMAL(10, 2))
BEGIN
    DECLARE v_total DECIMAL(10, 2);
    DECLARE v_asignado DECIMAL(20, 2);

    -- El bloqueo del pago serializa las asignaciones del mismo importe total.
    SELECT cantidad INTO v_total FROM Pago WHERE OID = p_pago FOR UPDATE;
    SELECT COALESCE(SUM(importe), 0) INTO v_asignado
    FROM TienePago WHERE OID_Pa = p_pago AND (p_anterior IS NULL OR OID <> p_anterior)
    LOCK IN SHARE MODE;

    IF v_asignado + p_importe > v_total THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El importe asignado supera el total del pago.';
    END IF;
END //

DROP TRIGGER IF EXISTS TRG_TienePago_Importe_INS //
CREATE TRIGGER TRG_TienePago_Importe_INS
BEFORE INSERT ON TienePago
FOR EACH ROW
BEGIN
    CALL PROC_Validar_Importe_Asignado(NEW.OID_Pa, NULL, NEW.importe);
END //

DROP TRIGGER IF EXISTS TRG_TienePago_Importe_UPD //
CREATE TRIGGER TRG_TienePago_Importe_UPD
BEFORE UPDATE ON TienePago
FOR EACH ROW
BEGIN
    CALL PROC_Validar_Importe_Asignado(NEW.OID_Pa, OLD.OID, NEW.importe);
END //

DROP TRIGGER IF EXISTS TRG_Pago_Cantidad_UPD //
CREATE TRIGGER TRG_Pago_Cantidad_UPD
BEFORE UPDATE ON Pago
FOR EACH ROW
BEGIN
    DECLARE v_asignado DECIMAL(20, 2);

    IF NEW.cantidad < OLD.cantidad THEN
        SELECT COALESCE(SUM(importe), 0) INTO v_asignado
        FROM TienePago WHERE OID_Pa = OLD.OID LOCK IN SHARE MODE;

        IF NEW.cantidad < v_asignado THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La cantidad del pago es inferior al importe ya asignado.';
        END IF;
    END IF;
END //

-- -------------------------------------------------------------------------
-- Integridad de matrículas de la misma Escuela de Oficios (RC05)
-- -------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS PROC_Validar_Escuela_Matricula //
CREATE PROCEDURE PROC_Validar_Escuela_Matricula(IN p_estudiante INT, IN p_curso INT)
BEGIN
    DECLARE v_escuela_estudiante INT;
    DECLARE v_escuela_curso INT;

    SELECT OID_EO INTO v_escuela_estudiante FROM Estudiante_O WHERE OID = p_estudiante FOR UPDATE;
    SELECT escuelaOficio INTO v_escuela_curso FROM Curso WHERE OID = p_curso FOR UPDATE;

    IF v_escuela_estudiante <> v_escuela_curso THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El estudiante y el curso deben pertenecer a la misma Escuela de Oficios.';
    END IF;
END //

DROP TRIGGER IF EXISTS TRG_MatriculaOficios_Escuela_INS //
CREATE TRIGGER TRG_MatriculaOficios_Escuela_INS
BEFORE INSERT ON MatriculaOficios
FOR EACH ROW
BEGIN
    CALL PROC_Validar_Escuela_Matricula(NEW.OID_EO, NEW.OID_C);
END //

DROP TRIGGER IF EXISTS TRG_MatriculaOficios_Escuela_UPD //
CREATE TRIGGER TRG_MatriculaOficios_Escuela_UPD
BEFORE UPDATE ON MatriculaOficios
FOR EACH ROW
BEGIN
    CALL PROC_Validar_Escuela_Matricula(NEW.OID_EO, NEW.OID_C);
END //

DROP TRIGGER IF EXISTS TRG_Estudiante_O_Escuela_UPD //
CREATE TRIGGER TRG_Estudiante_O_Escuela_UPD
BEFORE UPDATE ON Estudiante_O
FOR EACH ROW
BEGIN
    IF NEW.OID_EO <> OLD.OID_EO AND EXISTS (
        SELECT 1 FROM MatriculaOficios m WHERE m.OID_EO = OLD.OID LOCK IN SHARE MODE
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Retira las matrículas de la escuela anterior antes de cambiar al estudiante de escuela.';
    END IF;
END //

DROP TRIGGER IF EXISTS TRG_Curso_Escuela_UPD //
CREATE TRIGGER TRG_Curso_Escuela_UPD
BEFORE UPDATE ON Curso
FOR EACH ROW
BEGIN
    IF NEW.escuelaOficio <> OLD.escuelaOficio AND EXISTS (
        SELECT 1 FROM MatriculaOficios m WHERE m.OID_C = OLD.OID LOCK IN SHARE MODE
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede cambiar de escuela un curso con estudiantes matriculados.';
    END IF;
END //

DELIMITER ;
