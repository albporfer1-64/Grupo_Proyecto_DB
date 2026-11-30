# Base de datos de Atachiarare

Proyecto de la asignatura de **Base de Datos** del Grado en Ingeniería Informática – Inteligencia Artificial de la Universidad de Sevilla. La base de datos reúne la gestión de las misiones de **apadrinamiento, becas y Escuela de Oficios** de la asociación Atachiarare en Togo.

[Modelo de datos](#modelo-de-datos) · [Puesta en marcha](#puesta-en-marcha) · [Pruebas](#pruebas) · [Usuarios](#usuarios) · [Repositorio](#repositorio)

## Alcance del proyecto

- **Personas y formación.** Registra a los apadrinados, sus tutores, los estudiantes de Oficios, los becados y las calificaciones.
- **Personal y contratos.** Registra trabajadores, asignaciones docentes, contratos laborales y contratos de apadrinamiento.
- **Seguimiento económico.** Registra cuotas, aportaciones y nóminas. Permite consultar el coste de las actividades, el balance de las misiones y la financiación pendiente de cada proyecto.
- **Reglas y permisos.** Aplica las tres reglas de negocio y distingue los datos públicos, los expedientes de cada benefactor y las funciones de los perfiles de trabajo.

## Modelo de datos

| Parte del modelo | Cómo se representa |
| --- | --- |
| Personas y misiones | `Persona` reúne los datos comunes. Apadrinados, estudiantes y personal se enlazan con su ficha. Las misiones se distinguen en `Apadrinamiento`, `Becados` y `Escuela_Oficios`. |
| Matrícula de Oficios | `MatriculaOficios` vincula un estudiante con un curso de su escuela. La matrícula se puede consultar desde el momento del alta, incluso con el expediente de notas vacío. |
| Pagos compartidos | `Pago` guarda el total recibido, `TienePago` el importe asignado a cada apadrinado y `ContratoPadrino` la cuota pactada. |
| Proyectos y actividades | `ContieneAProyecto` vincula proyectos y misiones. Cada `ActividadProyecto` pertenece a un proyecto. |

**Decisión pendiente del grupo.** El modelo actual admite varios cursos por estudiante de Oficios. La cardinalidad de esa relación sigue pendiente de confirmación.

![Diagrama conceptual de personas y roles](modelo_conceptual/images/persona/persona.svg)

[Modelo relacional](modelo_relacional/modelo_relacional.txt) · [Diagrama de enseñanza](modelo_conceptual/images/enseñanza/enseñanza.svg) · [Diagrama económico](modelo_conceptual/images/económico/economico.svg)

## Puesta en marcha

### Requisitos

- Servidor MariaDB con InnoDB y cliente de línea de comandos `mariadb`. Los scripts se verificaron con **MariaDB 13.0.2**.
- Una **instancia de pruebas independiente** y una cuenta con permisos para crear bases, rutinas y usuarios. Los scripts usan UTF-8.

> **Antes de instalar.** `oficial_crear_tables.sql` elimina y vuelve a crear la base `practica`. `usuarios.sql` recrea las cuentas de prueba y su rol. Ejecuta ambos en la instancia de pruebas.

### Conexión

Abre la terminal en la raíz del repositorio. Usa el puerto de tu instancia de pruebas. El ejemplo usa el puerto `3307` y la cuenta `root` de esa instancia.

```powershell
mariadb --host=127.0.0.1 --port=3307 --default-character-set=utf8mb4 --user=root --password
```

En Windows, si PowerShell no encuentra `mariadb`, invoca `mariadb.exe` desde el directorio `bin` de tu instalación mediante su ruta completa. Conserva la raíz del repositorio como directorio de trabajo para que funcionen las rutas relativas.

### Orden de instalación

Dentro del cliente MariaDB, ejecuta cada línea en orden y revisa su salida antes de continuar.

```sql
SOURCE sql_implementacion_proyecto/oficial_crear_tables.sql
SOURCE sql_implementacion_proyecto/oficial_insertar_tables.sql
SOURCE sql_implementacion_proyecto/triggers.sql
SOURCE sql_implementacion_proyecto/funciones_procedimientos.sql
SOURCE sql_implementacion_proyecto/consultas.sql
SOURCE sql_implementacion_proyecto/usuarios.sql
```

| Script | Qué instala |
| --- | --- |
| [Creación de tablas](sql_implementacion_proyecto/oficial_crear_tables.sql) | Esquema `practica`, claves, referencias y restricciones. |
| [Carga de datos](sql_implementacion_proyecto/oficial_insertar_tables.sql) | Datos de ejemplo y registros históricos. El histórico se carga antes de activar los disparadores. |
| [Triggers](sql_implementacion_proyecto/triggers.sql) | Reglas RN01–RN03 y controles de integridad para repartos de pago y matrículas. |
| [Funciones y procedimientos](sql_implementacion_proyecto/funciones_procedimientos.sql) | Seis procedimientos y seis funciones para altas, contratos, avisos, notas y finanzas. |
| [Consultas](sql_implementacion_proyecto/consultas.sql) | 14 vistas generales y cuatro vistas privadas para benefactores identificados. C08, C07 y C11 incluyen, respectivamente, C02, C06 y C17. |
| [Usuarios](sql_implementacion_proyecto/usuarios.sql) | Cuentas de muestra, privilegios y rol de benefactor. |

## Pruebas

### Comprobación rápida

Completa primero los seis scripts de instalación. En esa misma conexión, comprueba los datos con estas consultas.

```sql
USE practica;
SELECT * FROM V_C12_Misiones_Por_Localidad;
SELECT FUNC_Balance_Global_Misiones('BALANCE', 2026, 8) AS Balance_Agosto;
```

La primera consulta muestra las misiones por localidad. Con los datos incluidos, la segunda devuelve **360,00 €**.

### Escenarios y reglas de negocio

Ejecuta el script de escenarios desde el cliente conectado como administrador. Devuelve los resultados de RC01–RC10 y los veredictos de nueve operaciones que comprueban RN01–RN03. Los casos de reglas de negocio revierten sus operaciones de prueba.

```sql
SOURCE sql_implementacion_proyecto/escenarios_prueba.sql
```

| Requisito | Resultado esperado con los datos de ejemplo |
| --- | --- |
| **RC01 · Balance** | En agosto de 2026, Kpalimé obtiene +210 € y Oficios Lomé +150 €. El balance global es +360 €. |
| **RC02 · Financiación** | Aula de Informática registra 4.500 € recaudados sobre 6.000 € previstos, con 4.200 € de coste y 300 € de saldo. |
| **RC03 · Pagos compartidos** | El pago de 55 € se reparte en 30 € para Amara y 25 € para Mawuena. Ambos importes coinciden con sus cuotas. |
| **RC04 · Expediente de apadrinamiento** | Bakari Sow tiene dos calificaciones, 8 y 9, con media de 8,50. También aparecen los datos de su tutor. |
| **RC05 · Expediente de formación** | Amina figura matriculada en Carpintería, con notas de 9 y 8. Para Kofi aparecen los estudios, el destino y el periodo de la beca. |
| **RC06 · Docencia** | Se muestran los contratos vigentes de Paul Yao y Mireille Akakpo con su docencia. |
| **RC07 · Impagos** | En noviembre de 2026 aparecen 25 € pendientes de Carlos Ruiz y un impago total de 30 € de Elena Morales. |
| **RC08 · Aviso de cierre** | El 29 de noviembre de 2026, a Sena Kpegba le quedan 16 días para cumplir 18 años. El aviso incluye opciones de transición. |
| **RC09 · Contacto con benefactores** | Las dos llamadas de la muestra están dentro de la franja indicada por cada benefactor. |
| **RC10 · Nóminas** | Los abonos de septiembre y octubre coinciden con el contrato. En noviembre se abonaron 30 € menos. |
| **RN01 · Edad** | Amina puede pasar a becas con el apadrinamiento cerrado. Se bloquean el alta de un mayor de edad y la reactivación al alcanzar el límite. |
| **RN02 · Contratos solapados** | El historial de Mamadou conserva un contrato cerrado y otro vigente. Los contratos con fechas solapadas se rechazan. |
| **RN03 · Roles incompatibles** | Laura puede ser empleada y benefactora. Se bloquea combinar una ayuda vigente con una ayuda o un rol incompatible. |

### Restricciones y errores esperados

Abre una **nueva conexión** del cliente con `--force`. Esta opción permite que la batería continúe después de cada error deliberado. Sustituye el puerto del ejemplo por el de tu instancia.

```powershell
mariadb --host=127.0.0.1 --port=3307 --default-character-set=utf8mb4 --user=root --password --force
```

```sql
SOURCE sql_implementacion_proyecto/comprobacion_crear_tables.sql
```

Las operaciones **V01–V03** deben ejecutarse correctamente y V03 debe mostrar un reparto de **55,00 €**. Las operaciones **I01–I21** deben devolver los códigos indicados en el script. Al final se revierten los datos de prueba de esa sesión.

### Consultas de avisos

RC07 calcula los impagos del mes indicado. RC08 devuelve los cierres de apadrinamiento previstos dentro de un plazo. Ambos generan resultados al ejecutar el procedimiento.

```sql
USE practica;
CALL PROC_Revisar_Impagos_Mes(11, 2026);
CALL PROC_Avisar_Fin_Apadrinamiento(CURRENT_DATE, 30);
```

## Usuarios

Las cuentas de `usuarios.sql` son locales y están pensadas para la instancia de demostración.

| Perfil | Cuenta |
| --- | --- |
| Administración | `admin_ong` |
| Contabilidad | `contable_ong` |
| Gestión de misiones | `gestor_misiones` |
| Marketing | `marketing_ong` |
| Profesorado de Togo | `profesor_ong` |
| Coordinación de Togo | `coordinador_togo` |
| Benefactor genérico | `benefactor_ong` |
| Benefactor identificado de ejemplo | `30987654L` |

Para comprobar la separación de datos, abre una conexión con cada cuenta de benefactor. Ambas pueden consultar `V_C09_Actividades_Por_Proyecto`. La cuenta identificada puede consultar sus expedientes en `V_Benefactor_Mis_Apadrinados`. La cuenta genérica debe recibir un error de acceso a esa vista.

## Repositorio

| Ruta | Contenido |
| --- | --- |
| [Modelo conceptual](modelo_conceptual/) | Diagramas PlantUML de personas, enseñanza y economía y sus versiones SVG. |
| [Modelo relacional](modelo_relacional/modelo_relacional.txt) | Relaciones, claves y restricciones. |
| [Escenarios](escenarios/) | Descripciones y diagramas de los casos RC01–RC10 y RN01–RN03. |
| [Implementación SQL](sql_implementacion_proyecto/) | Instalación, datos de prueba, rutinas, vistas, cuentas y comprobaciones. |
| [Cambios para el grupo](CAMBIOS_PARA_EL_GRUPO.md) | Cambios explicados con ejemplos y decisiones pendientes. |
| [Informe técnico](REVISION_PROYECTO.md) | Revisión por archivo, pruebas ejecutadas y relación con el temario. |

## Integrantes

- Paula Duro Agea
- Daniel Jurado Cruz
- Alberto Portilla Ferrari
- Francisco García Gil
- Andrea Mottaran
