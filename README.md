# Base de datos de la asociación Atachiarare

Proyecto de la asignatura de Base de Datos del Grado en Ingeniería Informática – Inteligencia Artificial de la Universidad de Sevilla. La base de datos reúne la gestión de las misiones de apadrinamiento, becas y Escuela de Oficios de Atachiarare en Togo.

## Objetivos

- Registrar a las personas que participan en las misiones, sus contratos, matrículas, tutorías y calificaciones.
- Hacer el seguimiento de las cuotas de apadrinamiento, las nóminas, las aportaciones y el coste de las actividades de cada proyecto.
- Consultar expedientes académicos y balances, detectar cuotas pendientes y avisar de los próximos cierres de apadrinamiento.
- Aplicar las reglas de negocio y limitar el acceso a la información según las funciones de cada usuario.

## Integrantes

- Paula Duro Agea
- Daniel Jurado Cruz
- Alberto Portilla Ferrari
- Francisco García Gil
- Andrea Mottaran

## Tecnologías y estructura

La implementación utiliza MariaDB, SQL e InnoDB. Los modelos y diagramas de objetos se mantienen en PlantUML, con sus exportaciones en SVG.

| Ruta | Contenido |
| --- | --- |
| `modelo_conceptual/` | Diagramas de personas, enseñanza y economía y sus exportaciones. |
| `modelo_relacional/modelo_relacional.txt` | Relaciones, claves y restricciones del modelo relacional. |
| `escenarios/` | Descripciones y diagramas de los casos RC01–RC10 y RN01–RN03. |
| `sql_implementacion_proyecto/` | Creación, datos de prueba, rutinas, consultas, permisos y comprobaciones. |
| `lista_tareas_proyecto.txt` | Lista interna de tareas del grupo. |
| `REVISION_PROYECTO.md` | Registro interno de cambios y pruebas de la revisión. |

## Requisitos para ejecutar

- Servidor MariaDB y su cliente de línea de comandos `mariadb`. La revisión se verificó con MariaDB 13.0.2.
- Una instancia de pruebas independiente y acceso administrativo a ella. El script inicial elimina y vuelve a crear `practica`. El script de usuarios recrea las cuentas de prueba y su rol.
- Los scripts están codificados en UTF-8. Las contraseñas de `usuarios.sql` son para las cuentas de la muestra.

## Instalación y orden de ejecución

Desde la raíz del repositorio, abre el cliente contra la instancia de pruebas. Si la instancia usa un puerto distinto del configurado para el cliente, indícalo con `--port` al conectarte.

```text
mariadb --default-character-set=utf8mb4 -u root -p
```

En el cliente, ejecuta estas instrucciones en orden. Comprueba la salida antes de continuar con el siguiente script.

```sql
SOURCE sql_implementacion_proyecto/oficial_crear_tables.sql
SOURCE sql_implementacion_proyecto/oficial_insertar_tables.sql
SOURCE sql_implementacion_proyecto/triggers.sql
SOURCE sql_implementacion_proyecto/funciones_procedimientos.sql
SOURCE sql_implementacion_proyecto/consultas.sql
SOURCE sql_implementacion_proyecto/usuarios.sql
```

| Archivo | Qué instala o ejecuta |
| --- | --- |
| `oficial_crear_tables.sql` | Recrea `practica` con las tablas, claves y restricciones declarativas. |
| `oficial_insertar_tables.sql` | Carga datos de ejemplo e históricos, incluidas las matrículas y las asignaciones de pagos. |
| `triggers.sql` | Instala RN01–RN03 y valida la integridad de matrículas y repartos de pago. Se ejecuta tras la carga del histórico. |
| `funciones_procedimientos.sql` | Instala seis procedimientos y seis funciones para altas, contratos, avisos, calificaciones y finanzas. |
| `consultas.sql` | Crea 14 vistas generales y cuatro vistas privadas para benefactores identificados. C08, C07 y C11 incluyen, respectivamente, C02, C06 y C17. |
| `usuarios.sql` | Configura las cuentas locales, sus privilegios y el rol de benefactor. |
| `escenarios_prueba.sql` | Ejecuta los 10 escenarios de conducta y muestra los veredictos de las reglas de negocio. |
| `comprobacion_crear_tables.sql` | Comprueba claves, restricciones, referencias y disparadores con operaciones válidas e inválidas. |
| `explicacion_como_funciona.txt` | Nota de trabajo con un resumen del orden de ejecución. |

## Comprobación del funcionamiento

En el cliente conectado como administrador, ejecuta los escenarios y revisa los resultados contra la tabla de abajo.

```sql
SOURCE sql_implementacion_proyecto/escenarios_prueba.sql
```

Abre otra sesión del cliente con `--force` para ejecutar la batería que incluye errores deliberados.

```text
mariadb --default-character-set=utf8mb4 --force -u root -p
```

```sql
SOURCE sql_implementacion_proyecto/comprobacion_crear_tables.sql
```

Los casos V01–V03 deben ejecutarse sin errores. Los casos I01–I21 deben producir el código indicado al lado de cada caso. El total de V03 debe ser 55,00 €. La batería revierte las escrituras al final y los casos RN se revierten individualmente.

Para comprobar permisos, abre sendas conexiones con `benefactor_ong` y `30987654L` usando las contraseñas de muestra de `usuarios.sql`. Ambas cuentas pueden consultar `V_C09_Actividades_Por_Proyecto`. La cuenta identificada puede consultar `V_Benefactor_Mis_Apadrinados` y debe ver sus propios expedientes. La cuenta genérica debe recibir un error de acceso a esa vista.

## Resultados de los escenarios

| Escenario | Resultado esperado con los datos incluidos |
| --- | --- |
| RC01 | Balance de Kpalimé +210 €, de Oficios Lomé +150 € y global +360 € en agosto de 2026. |
| RC02 | Aula de Informática lleva recaudados 4.500 € de 6.000 €, con 4.200 € de coste y 300 € de saldo. |
| RC03 | El pago conjunto de 55 € queda repartido en 30 € para Amara y 25 € para Mawuena. Ambos importes coinciden con sus cuotas. |
| RC04 | Bakari Sow tiene dos calificaciones, 8 y 9, con media de 8,50 y los datos de su tutor. |
| RC05 | Amina figura matriculada en Carpintería, con notas de 9 y 8. Para Kofi se muestran los estudios, el destino y el periodo de la beca. |
| RC06 | Salen los contratos vigentes de Paul Yao y Mireille Akakpo con su docencia. |
| RC07 | El cálculo de noviembre detecta 25 € pendientes de Carlos Ruiz y 30 € de impago total de Elena Morales. |
| RC08 | El 29/11/2026, Sena Kpegba está a 16 días de cumplir 18 años. El aviso incluye opciones de transición. |
| RC09 | Las dos llamadas de la muestra están dentro de la franja indicada por cada benefactor. |
| RC10 | Las nóminas de septiembre y octubre coinciden con el contrato. En noviembre se abonaron 30 € menos. |
| RN01 | Amina puede pasar a becas con el apadrinamiento cerrado. Se bloquean el alta de un mayor de edad y la reactivación al alcanzar esa edad. |
| RN02 | El historial de Mamadou incluye un contrato cerrado y otro vigente. Se rechazan los contratos con fechas que se solapan. |
| RN03 | Se permite que Laura sea empleada y benefactora. Se bloquea combinar una ayuda vigente con otra ayuda o con los roles incompatibles. |

Fuera de la muestra, `CALL PROC_Revisar_Impagos_Mes(11, 2026);` calcula los impagos del periodo indicado. `CALL PROC_Avisar_Fin_Apadrinamiento(CURRENT_DATE, 30);` consulta los cierres de los próximos 30 días. Ambos procedimientos devuelven avisos al ejecutarse.
