# Revisión del proyecto Atachiarare

Revisión del 30 de noviembre de 2026 sobre la rama `main` del repositorio del grupo. La base para los cambios fue `7607f3e`, que ya vinculaba cada actividad directamente a su proyecto. La revisión usa el catálogo confirmado de tres reglas de negocio, RN01–RN03.

## Archivos y referencias revisados

- Los ocho scripts de `sql_implementacion_proyecto/` y la nota de ejecución de esa carpeta.
- Los tres diagramas de clases, el modelo relacional, las descripciones RC y RN y los diagramas de objetos.
- El historial de Git, el README previo, las memorias disponibles en `BD/Proyecto` y los materiales de clase sobre transformación al modelo relacional, normalización, SQL, programación y transacciones.
- El Google Docs localizable en Drive corresponde a un borrador anterior que llega a RC07. La comparación de los diez requisitos se realizó con la memoria local `BD-DuroGarcíaJuradoMottaranPortilla(Nuevo_no_term).pdf` y con los escenarios del repositorio.

## Archivos modificados y motivo

| Archivo | Hallazgo y corrección |
| --- | --- |
| `oficial_crear_tables.sql` | Las referencias obligatorias de varias asociaciones admitían `NULL` y algunas asociaciones permitían repetir la misma pareja. Se hicieron obligatorias esas referencias, se añadieron claves alternativas para parejas que identifican un vínculo y se conservó la nulabilidad en los arcos exclusivos. Se explicitó InnoDB y UTF-8. |
| `oficial_insertar_tables.sql` | Se completaron los importes de la muestra y se registraron matrículas de acuerdo con los expedientes de prueba. Se conservó la asociación directa entre actividades y proyectos aportada por el grupo. |
| `consultas.sql` | Los filtros de contratos vigentes solo miraban la fecha de fin. Ahora consideran la fecha de inicio. C04 consulta las matrículas, C16 agrupa por misión individual y la media de apadrinamiento se calcula con las notas de ese programa. |
| `funciones_procedimientos.sql` | El cambio de padrino cerraba contratos por su estado en la fecha del servidor. Ahora usa las fechas de la operación. Los impagos se calculan para el mes solicitado usando el importe asignado a cada niño. Se diferenció una media de cero de la ausencia de notas y se amplió la precisión del porcentaje de financiación. El aviso de fin del apadrinamiento admite fecha de revisión y plazo. |
| `triggers.sql` | RN01 bloqueaba altas de mayores, pero podía eludirse al cambiar fechas. RN02 ahora detecta intervalos solapados, incluso futuros. RN03 se validaba de forma asimétrica y omitía algunos cambios de claves. Se añadieron controles en ambos sentidos y validaciones del reparto de pagos y de la escuela de cada matrícula. |
| `usuarios.sql` | En MariaDB la activación del rol usa `SET DEFAULT ROLE … FOR`. La cuenta de demostración se vinculó al NIF de un benefactor de la muestra. La cuenta genérica quedó limitada a las vistas públicas. Se redujo el acceso a datos bancarios y se eliminó la delegación de privilegios del administrador del proyecto. |
| `escenarios_prueba.sql` | Los casos RN podían dar `OK` ante errores de otra causa. Capturan los errores de negocio con `SQLSTATE 45000` y comprueban el prefijo de la regla. Las consultas históricas pasan una fecha de referencia y RC01 reutiliza la vista de misiones. RC10 busca el contrato vigente al abonar cada nómina. |
| `comprobacion_crear_tables.sql` | La versión inicial solo contenía siete operaciones inválidas y documentaba códigos de otro gestor. Ahora incluye casos válidos, errores esperados de MariaDB y reversión de la transacción. |
| `README.md`, `explicacion_como_funciona.txt` | Se sustituyeron nombres de scripts obsoletos y se documentaron el despliegue, las pruebas y los resultados esperados. |
| `modelo_relacional/modelo_relacional.txt` y los tres `.puml` y `.svg` de `modelo_conceptual/` | Se reflejaron la composición proyecto–actividad, la asociación de pagos con importe, la matrícula provisional de Oficios y la identificación de RN03. |
| `escenarios/desc_casos_prueba_P1.txt`, `escenario_3.puml`, `escenario_5.puml` y sus SVG | Se sincronizaron el desglose de RC03, la matrícula y las fechas de RC05 y las referencias a proyectos y nóminas. |

## Modelo conceptual, modelo relacional y normalización

- La jerarquía de personas conserva una tabla base y una tabla por subclase, con PK compartida. Los roles de personal pueden coexistir. RN03 añade una restricción temporal cuando hay ayuda activa.
- Las misiones se materializan en tres tablas de subtipos. Los arcos exclusivos obligan a elegir exactamente una misión por vínculo. En el caso de las actividades, un proyecto puede tener muchas actividades y cada actividad tiene un proyecto.
- `TienePago` mantiene una fila por pareja de pago y apadrinado. El importe asignado depende de la pareja completa. El total del pago reside en `Pago` y la cuota pactada en `ContratoPadrino`, por lo que un único pago conjunto puede contener asignaciones distintas sin replicar esos valores.
- `MatriculaOficios` materializa una asociación de muchos a muchos entre estudiantes y cursos mediante una PK compuesta. Las dos FKs son obligatorias y la escuela se obtiene a partir del alumno y el curso. Los disparadores comprueban que coincidan.
- La revisión contrastó la transformación de asociaciones y jerarquías con los temas 4–6. Para 1FN se comprobaron atributos de valor único y vínculos en filas separadas. Para 2FN se revisó que los atributos de las asociaciones dependan de su clave completa. Para 3FN se comprobó que las nuevas relaciones no almacenen datos que dependan de otra entidad, como el título del curso, los datos del benefactor o el total del pago.

## Correspondencia con el temario

- Tema 9 y práctica de tablas para PK, FK, `CHECK` y `UNIQUE`. Tema 10 y práctica de consultas para uniones, agregaciones y vistas. Tema 11 y práctica de programación para disparadores, `SIGNAL`, manejadores y cursores.
- El tema 12 cubre el aislamiento, los bloqueos compartidos y exclusivos y muestra la cláusula `FOR UPDATE`. El script usa también `LOCK IN SHARE MODE`, la sintaxis de MariaDB para hacer una lectura con bloqueo compartido.
- Las pruebas de consultas con fechas pasan su propia fecha de referencia. Los disparadores se prueban con la fecha del servidor y datos que se mantienen válidos para cada caso.

## Pruebas ejecutadas

- MariaDB 13.0.2 en una instancia independiente, con directorio de datos nuevo, sin red y conectada por una tubería local. Creación, carga, triggers, rutinas, vistas y cuentas se ejecutaron sin errores.
- Se consultaron las 18 vistas. Los diez escenarios RC se ejecutaron dos veces con resultados idénticos. Los nueve subcasos RN dieron `OK` y las comprobaciones de recuentos y repartos detectaron el mismo estado tras ambas ejecuciones.
- Se verificaron tres casos válidos y 21 rechazos esperados de la batería de tablas, los extremos 0 y 10 de las notas, el total de 55 € de la prueba de reparto, el cambio de padrino, el alta segura y su reversión ante un error y el registro de un nuevo contrato laboral.
- Con conexiones autenticadas se comprobaron lecturas y escrituras de los perfiles, el rechazo de una lectura privada desde la cuenta genérica, el filtrado por benefactor identificado y la denegación de datos bancarios a Marketing y Secretaría.
- Se regeneraron cinco SVG con PlantUML, se comprobó su XML y se verificó la presencia de las clases y enlaces modificados.

## Límites y decisiones pendientes

- La asociación `MatriculaOficios` queda en los cambios locales para que el grupo confirme si un estudiante puede cursar varios cursos. Si la cardinalidad final limita al estudiante a un curso, puede representarse con una FK en `Estudiante_O`. Las matrículas existentes en el script son datos de ejemplo.
- RC07 y RC08 generan los avisos al llamar a los procedimientos. El proyecto carece de una programación periódica y de un canal de notificación. Confirmar con el grupo si la entrega debe incluirlos.
- El modelo permite que un mismo proyecto se vincule a varias misiones. El balance global cuenta cada aporte y actividad una vez. El balance de cada misión incluye el importe íntegro del proyecto compartido, por lo que la suma de esos balances puede diferir del global. Un reparto por misión requeriría decidir cómo asignar los fondos y costes compartidos.
- `Persona` puede existir sin una subclase intermedia en el SQL, lo que permite dar altas por pasos y preparar la muestra. El diagrama indica cobertura completa. La decisión sobre cuándo exigirla afecta al flujo de altas y queda para el grupo.
- El historial inicial se carga antes de los disparadores. Las validaciones en vivo se comprobaron con operaciones posteriores. No se preparó una migración para una base previa con datos reales.
- Los cambios del documento de Google y la declaración de uso de IA quedan a cargo del grupo, según la indicación recibida durante la revisión.

## Aportaciones durante esta revisión

Codex preparó la revisión técnica, las correcciones SQL, la documentación local y las comprobaciones reproducibles. Las aportaciones se contrastaron con el catálogo confirmado, la estructura del repositorio y las ejecuciones en la instancia independiente. El grupo conserva la validación final de la memoria y del diseño.
