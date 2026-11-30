# Cambios en el proyecto Atachiarare

La revisión del 30 de noviembre de 2026 corrigió cómo se registran los pagos compartidos, cómo se determina la vigencia de los contratos y cómo se aplican las tres reglas de negocio. También dejó una propuesta de matrícula para la Escuela de Oficios y amplió las pruebas.

> **Queda por confirmar si un estudiante de Oficios puede cursar varios cursos.** El código actual permite varios mediante `MatriculaOficios`. Si el modelo admite un solo curso por estudiante, se puede representar con una clave foránea en `Estudiante_O`.

## Modelo y datos

### Reparto de pagos entre apadrinados

Un mismo ingreso puede corresponder a varios niños. Antes se registraba el total y los niños asociados, pero faltaba el importe que correspondía a cada uno. Ahora `TienePago` guarda ese importe. `Pago` conserva el total ingresado y `ContratoPadrino` conserva la cuota pactada. Esos tres datos permiten comprobar qué parte de la cuota se ha cubierto.

El escenario RC03 reparte un ingreso de **55 €** entre dos apadrinados.

| Apadrinado | Importe asignado |
| --- | ---: |
| Amara | 30 € |
| Mawuena | 25 € |

El vínculo entre un pago y un apadrinado es único. Los disparadores rechazan un reparto que supere el total ingresado o una reducción del ingreso que lo deje por debajo de lo ya repartido.

### Matrículas en la Escuela de Oficios

La consulta de estudiantes deducía el curso a partir de las asignaturas calificadas. Con `MatriculaOficios`, cada fila vincula un estudiante y un curso. La clave primaria compuesta evita duplicar esa matrícula. Los disparadores comprueban que ambos pertenezcan a la misma escuela.

En RC05, Amina figura matriculada en Carpintería. Con este modelo, el curso también aparecería en su expediente antes de introducir las notas.

### Claves y asociaciones

- Se hicieron obligatorias referencias como la escuela de un curso, el alumno y la asignatura de una nota y el proyecto de una actividad.
- Se añadieron restricciones de unicidad para vínculos como la pareja de asignatura y trabajador. Esto evita que se repita la misma asociación con identificadores de fila distintos.
- Los vínculos que admiten diferentes tipos de misión conservan el `CHECK` que exige elegir exactamente una misión.
- El grupo ya había vinculado cada actividad directamente a su proyecto. La revisión mantuvo esa relación y sincronizó las referencias del modelo y los escenarios.

## Consultas y procedimientos

| Cambio | Qué permite comprobar |
| --- | --- |
| Vigencia de contratos | La fecha de inicio evita mostrar un contrato futuro como vigente. La fecha de fin permite distinguir un contrato cerrado. |
| Cambio de padrino | El contrato anterior se cierra con la fecha indicada para la operación. El nuevo conserva su propia fecha de inicio y los contratos cerrados quedan en el historial. |
| Balances e impagos | Se usa el importe asignado a cada niño. Los impagos se consultan por mes y el gasto de nóminas se muestra por misión concreta. |
| Nóminas | RC10 compara lo abonado con el contrato vigente el día del pago. En la muestra se detectan 30 € de diferencia en la nómina de noviembre. |
| Notas y financiación | Se distingue una media de cero de un expediente sin notas. La media de apadrinamiento usa las notas de ese programa y se amplió la precisión del porcentaje de financiación. |
| Avisos de fin de apadrinamiento | Se puede consultar el cierre previsto a partir de una fecha de referencia y un número de días. El aviso se genera al llamar al procedimiento. |

## Reglas de negocio y permisos

| Regla | Operaciones que comprueba |
| --- | --- |
| **RN01 · Edad de apadrinamiento** | Alta, reactivación y cambios de fecha de nacimiento que puedan dejar activo un apadrinamiento al alcanzar el límite de edad. |
| **RN02 · Contratos solapados** | Altas y cambios de fechas que dejen dos contratos del mismo apadrinado vigentes a la vez. También se comprueban intervalos futuros. |
| **RN03 · Ayudas y roles incompatibles** | Tanto iniciar una ayuda cuando existe un rol incompatible como adquirir ese rol cuando la ayuda ya está activa. |

Se corrigió la activación del rol en MariaDB. La cuenta genérica consulta las vistas públicas. La cuenta identificada accede a sus propios expedientes y pagos. Se limitaron las lecturas de datos bancarios en los perfiles que solo necesitan información de contacto.

## Pruebas y documentación

La revisión se ejecutó en una instancia independiente de **MariaDB 13.0.2**.

| Comprobación | Resultado |
| --- | --- |
| Vistas | **18** consultadas correctamente. |
| Escenarios de conducta | **10** ejecutados dos veces con resultados idénticos. |
| Casos de reglas de negocio | **9** con el resultado esperado. |
| Restricciones de tablas | **3** operaciones válidas y **21** rechazos esperados. |

Las pruebas de negocio comprueban qué regla genera cada rechazo. RC01 reutiliza la vista de misiones y las consultas históricas pasan una fecha de referencia. También se comprobó la reversión de altas incompletas y el acceso con cuentas de prueba de distintos perfiles.

Se actualizaron el [orden de ejecución](sql_implementacion_proyecto/explicacion_como_funciona.txt), el [modelo relacional](modelo_relacional/modelo_relacional.txt), los [modelos conceptuales](modelo_conceptual/) y las [descripciones de los escenarios](escenarios/desc_casos_prueba_P1.txt). El [informe técnico de revisión](REVISION_PROYECTO.md) recoge los archivos afectados y la correspondencia con los temas 9 a 12 y las prácticas de `BD`.

## Decisiones para cerrar en grupo

- **Matrícula de Oficios.** Confirmar cuántos cursos puede cursar un estudiante.
- **Avisos.** Decidir si basta con consultarlos o si deben ejecutarse periódicamente y enviarse por algún canal.
- **Proyectos compartidos.** El balance global cuenta cada aporte y actividad una sola vez. Si un proyecto está vinculado a varias misiones, el balance de cada misión incluye el importe íntegro del proyecto. Si se necesita un desglose que cuadre al sumar las misiones, hay que definir cómo repartir esos importes.
- **Ficha de persona.** El diagrama indica cobertura completa y el SQL permite crear primero `Persona` y añadir su rol o subclase en un paso posterior. Queda por decidir en qué momento debe exigirse esa relación.
