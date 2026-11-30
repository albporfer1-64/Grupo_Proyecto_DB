-- Ejecutar únicamente en una instancia de pruebas: recrea la base practica.
DROP DATABASE IF EXISTS practica;
CREATE DATABASE practica CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE practica;

-- =========================================================================
-- CREACIÓN DE TABLAS Y RESTRICCIONES DECLARATIVAS
-- =========================================================================

-- NIVEL 0
CREATE TABLE Persona (
    OID INT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellidos VARCHAR(150) NOT NULL,
    fechaNacimiento DATE 
) ENGINE=InnoDB;

-- NIVEL 1: Jerarquía disjunta
CREATE TABLE Escuela_Oficios (
    OID INT PRIMARY KEY,
    Titulo VARCHAR(150) UNIQUE NOT NULL,
    Localidad VARCHAR(100) NOT NULL,
    Descripcion TEXT NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Becados (
    OID INT PRIMARY KEY,
    Titulo VARCHAR(150) UNIQUE NOT NULL,
    Localidad VARCHAR(100) NOT NULL,
    Descripcion TEXT NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Apadrinamiento (
    OID INT PRIMARY KEY,
    Titulo VARCHAR(150) UNIQUE NOT NULL,
    Localidad VARCHAR(100) NOT NULL,
    Descripcion TEXT NOT NULL
) ENGINE=InnoDB;

-- NIVEL 2
CREATE TABLE Curso (
    OID INT PRIMARY KEY,
    Titulo VARCHAR(150) NOT NULL,
    escuelaOficio INT NOT NULL,
    FOREIGN KEY (escuelaOficio) REFERENCES Escuela_Oficios(OID)
) ENGINE=InnoDB;

CREATE TABLE Estudiante_B (
    OID INT PRIMARY KEY,
    Correo VARCHAR(150) UNIQUE NOT NULL, 
    Telefono VARCHAR(20) UNIQUE NOT NULL,
    QueEstudia VARCHAR(150) NOT NULL,
    Destino VARCHAR(150) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE,
    becado INT NOT NULL,
    FOREIGN KEY (OID) REFERENCES Persona(OID),
    FOREIGN KEY (becado) REFERENCES Becados(OID)
) ENGINE=InnoDB;

CREATE TABLE Apadrinado (
    OID INT PRIMARY KEY,
    fechaFinApadrinado DATE,
    localidad VARCHAR(100) NOT NULL,
    nombreTutor VARCHAR(150) NOT NULL,
    telefonoTutor VARCHAR(20) NOT NULL,
    emailTutor VARCHAR(150) NOT NULL,
    OID_AM INT NOT NULL,
    FOREIGN KEY (OID) REFERENCES Persona(OID),
    FOREIGN KEY (OID_AM) REFERENCES Apadrinamiento(OID)
) ENGINE=InnoDB;

-- NIVEL 3
CREATE TABLE AsignaturaOficios (
    OID INT PRIMARY KEY,
    titulo VARCHAR(150) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE ContieneAAsignatura (
    OID_CA INT PRIMARY KEY,
    OID_C INT NOT NULL,
    OID_AO INT NOT NULL,
    UNIQUE (OID_C, OID_AO),
    FOREIGN KEY (OID_C) REFERENCES Curso(OID),
    FOREIGN KEY (OID_AO) REFERENCES AsignaturaOficios(OID)
) ENGINE=InnoDB;

CREATE TABLE Estudiante_O (
    OID INT PRIMARY KEY,
    correo VARCHAR(150) UNIQUE NOT NULL,
    telefono VARCHAR(20) UNIQUE NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE,
    OID_EO INT NOT NULL,
    FOREIGN KEY (OID) REFERENCES Persona(OID),
    FOREIGN KEY (OID_EO) REFERENCES Escuela_Oficios(OID)
) ENGINE=InnoDB;

CREATE TABLE MatriculaOficios (
    OID_EO INT NOT NULL,
    OID_C INT NOT NULL,
    PRIMARY KEY (OID_EO, OID_C),
    FOREIGN KEY (OID_EO) REFERENCES Estudiante_O(OID),
    FOREIGN KEY (OID_C) REFERENCES Curso(OID)
) ENGINE=InnoDB;

CREATE TABLE NotaOficios (
    OID INT PRIMARY KEY,
    nota DECIMAL(4, 2) NOT NULL CHECK (nota >= 0 AND nota <= 10),
    OID_AO INT NOT NULL,
    OID_EO INT NOT NULL,
    FOREIGN KEY (OID_AO) REFERENCES AsignaturaOficios(OID),
    FOREIGN KEY (OID_EO) REFERENCES Estudiante_O(OID)
) ENGINE=InnoDB;

CREATE TABLE Trabajador (
    OID INT PRIMARY KEY,
    NIF VARCHAR(20) UNIQUE NOT NULL,
    correo VARCHAR(150) UNIQUE NOT NULL,
    telefono VARCHAR(20) UNIQUE NOT NULL,
    rol VARCHAR(100),
    FOREIGN KEY (OID) REFERENCES Persona(OID)
) ENGINE=InnoDB;

CREATE TABLE TrabajaEnOficios (
    OID INT PRIMARY KEY,
    OID_AO INT NOT NULL,
    OID_T INT NOT NULL,
    FOREIGN KEY (OID_AO) REFERENCES AsignaturaOficios(OID),
    FOREIGN KEY (OID_T) REFERENCES Trabajador(OID),
    UNIQUE (OID_AO, OID_T)
) ENGINE=InnoDB;

CREATE TABLE AsignaturaApadrinado (
    OID INT PRIMARY KEY,
    titulo VARCHAR(150) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE TrabajaEnApadrinado (
    OID INT PRIMARY KEY,
    OID_AP INT NOT NULL,
    OID_T INT NOT NULL,
    FOREIGN KEY (OID_AP) REFERENCES AsignaturaApadrinado(OID),
    FOREIGN KEY (OID_T) REFERENCES Trabajador(OID),
    UNIQUE (OID_AP, OID_T)
) ENGINE=InnoDB;

CREATE TABLE NotaApadrinado (
    OID INT PRIMARY KEY,
    nota DECIMAL(4, 2) NOT NULL CHECK (nota >= 0 AND nota <= 10),
    OID_A INT NOT NULL,
    OID_AP INT NOT NULL,
    FOREIGN KEY (OID_A) REFERENCES Apadrinado(OID),
    FOREIGN KEY (OID_AP) REFERENCES AsignaturaApadrinado(OID)
) ENGINE=InnoDB;

-- NIVEL 4
CREATE TABLE Benefactor (
    OID INT PRIMARY KEY,
    NIF VARCHAR(20) UNIQUE NOT NULL,
    telefono VARCHAR(20) UNIQUE NOT NULL,
    horasPosiblesLlamadas VARCHAR(100),
    correo VARCHAR(150) UNIQUE NOT NULL,
    individuo BOOLEAN,
    cuenta_bancaria VARCHAR(34) UNIQUE NOT NULL,
    FOREIGN KEY (OID) REFERENCES Persona(OID)
) ENGINE=InnoDB;

CREATE TABLE Empleado (
    OID INT PRIMARY KEY,
    NIF VARCHAR(20) UNIQUE NOT NULL,
    correo VARCHAR(150) UNIQUE NOT NULL,
    telefono VARCHAR(20) UNIQUE NOT NULL,
    rol VARCHAR(100),
    FOREIGN KEY (OID) REFERENCES Persona(OID)
) ENGINE=InnoDB;

-- NIVEL 5 (Con arcos exclusivos usando CHECK nativo)
CREATE TABLE ContratoTrabajador (
    OID INT PRIMARY KEY,
    sueldo DECIMAL(10, 2) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE,
    OID_T INT NOT NULL,
    OID_EO INT,
    OID_AM INT,
    FOREIGN KEY (OID_T) REFERENCES Trabajador(OID),
    FOREIGN KEY (OID_EO) REFERENCES Escuela_Oficios(OID),
    FOREIGN KEY (OID_AM) REFERENCES Apadrinamiento(OID),
    CHECK (
        (OID_EO IS NOT NULL AND OID_AM IS NULL) OR 
        (OID_EO IS NULL AND OID_AM IS NOT NULL)
    )
) ENGINE=InnoDB;

CREATE TABLE SueldoPagado (
    OID INT PRIMARY KEY,
    cantidad DECIMAL(10, 2) NOT NULL,
    fecha DATE NOT NULL,
    OID_T INT NOT NULL,
    OID_EO INT,
    OID_AM INT,
    FOREIGN KEY (OID_T) REFERENCES Trabajador(OID),
    FOREIGN KEY (OID_EO) REFERENCES Escuela_Oficios(OID),
    FOREIGN KEY (OID_AM) REFERENCES Apadrinamiento(OID),
    CHECK (
        (OID_EO IS NOT NULL AND OID_AM IS NULL) OR 
        (OID_EO IS NULL AND OID_AM IS NOT NULL)
    )
) ENGINE=InnoDB;

CREATE TABLE Proyecto (
    OID INT PRIMARY KEY,
    titulo VARCHAR(150) UNIQUE NOT NULL,
    contenido TEXT,
    capitalEstimado DECIMAL(12, 2),
    fecha_inicio DATE,
    fecha_fin DATE
) ENGINE=InnoDB;

CREATE TABLE ContieneAProyecto (
    OID INT PRIMARY KEY,
    OID_P INT NOT NULL,
    OID_EO INT,
    OID_B INT,
    OID_AM INT,
    FOREIGN KEY (OID_P) REFERENCES Proyecto(OID),
    FOREIGN KEY (OID_EO) REFERENCES Escuela_Oficios(OID),
    FOREIGN KEY (OID_B) REFERENCES Becados(OID),
    FOREIGN KEY (OID_AM) REFERENCES Apadrinamiento(OID),
    CHECK (
        (OID_EO IS NOT NULL AND OID_B IS NULL AND OID_AM IS NULL) OR
        (OID_EO IS NULL AND OID_B IS NOT NULL AND OID_AM IS NULL) OR
        (OID_EO IS NULL AND OID_B IS NULL AND OID_AM IS NOT NULL)
    ),
    UNIQUE (OID_P, OID_EO),
    UNIQUE (OID_P, OID_B),
    UNIQUE (OID_P, OID_AM)
) ENGINE=InnoDB;

CREATE TABLE ActividadProyecto (
    OID INT PRIMARY KEY,
    titulo VARCHAR(150) UNIQUE NOT NULL,
    descripcion TEXT,
    coste DECIMAL(10, 2),
    fecha_inicio DATE,
    fecha_fin DATE,
    OID_P INT NOT NULL,
    FOREIGN KEY (OID_P) REFERENCES Proyecto(OID)
) ENGINE=InnoDB;


CREATE TABLE Aportacion_B (
    OID INT PRIMARY KEY,
    cantidad DECIMAL(10, 2) NOT NULL,
    fecha DATE NOT NULL,
    OID_P INT NOT NULL,
    OID_Be INT NOT NULL,
    FOREIGN KEY (OID_P) REFERENCES Proyecto(OID),
    FOREIGN KEY (OID_Be) REFERENCES Benefactor(OID)
) ENGINE=InnoDB;

CREATE TABLE Pago (
    OID INT PRIMARY KEY,
    cantidad DECIMAL(10, 2) NOT NULL,
    fecha DATE NOT NULL,
    OID_Be INT NOT NULL,
    FOREIGN KEY (OID_Be) REFERENCES Benefactor(OID)
) ENGINE=InnoDB;

CREATE TABLE TienePago (
    OID INT PRIMARY KEY,
    OID_Pa INT NOT NULL,
    OID_A INT NOT NULL,
    importe DECIMAL(10, 2) NOT NULL CHECK (importe > 0),
    FOREIGN KEY (OID_Pa) REFERENCES Pago(OID),
    FOREIGN KEY (OID_A) REFERENCES Apadrinado(OID),
    UNIQUE (OID_Pa, OID_A)
) ENGINE=InnoDB;

CREATE TABLE ContratoPadrino (
    OID INT PRIMARY KEY,
    aportacion DECIMAL(10, 2) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE,
    OID_Be INT NOT NULL,
    OID_A INT NOT NULL,
    FOREIGN KEY (OID_Be) REFERENCES Benefactor(OID),
    FOREIGN KEY (OID_A) REFERENCES Apadrinado(OID),
    CHECK (fecha_fin IS NULL OR fecha_inicio <= fecha_fin)
) ENGINE=InnoDB;

CREATE TABLE AccionesMarketing (
    OID INT PRIMARY KEY,
    hora TIME NOT NULL,
    fecha DATE NOT NULL,
    contenido TEXT,
    metodoComunicacion VARCHAR(100) NOT NULL,
    valoracion_E ENUM('MUY_MAL', 'MAL', 'NORMAL', 'BIEN', 'MUY_BIEN') NOT NULL,
    OID_E INT NOT NULL,
    OID_Be INT NOT NULL,
    FOREIGN KEY (OID_E) REFERENCES Empleado(OID),
    FOREIGN KEY (OID_Be) REFERENCES Benefactor(OID)
) ENGINE=InnoDB;

