# Últimos cambios de Atachiarare

Informe para la revisión interna del grupo · 1 de diciembre de 2026

Comparación con la versión del commit `d62a799`.

## 1. Diagramas conceptuales

| Antes | Ahora | Por qué |
| --- | --- | --- |
| El `1..*` junto a Trabajador obligaba a que cada asignatura tuviera al menos un docente. | Oficios y Apadrinamiento admiten `0..*` docentes por asignatura. | RI11 pide registrar la docencia asignada. La base admite asignaturas pendientes de asignación. |
| Contrato laboral y sueldo se vinculaban a la clase general Misión, que incluía Becados. | Cada contrato laboral y sueldo elige exactamente una misión de Oficios o de Apadrinamiento. Los proyectos pueden vincularse a los tres tipos de misión. | RI16 y RI17 limitan las dos asociaciones laborales a esas misiones. |
| Una nota, una aportación o una acción de marketing se representaba como clase de asociación entre una pareja. | Cada nota, aportación y acción se representa como un hecho independiente. `TienePago` sigue representando el reparto único por pareja de pago y apadrinado. | Una misma pareja puede repetir las primeras operaciones. Cada pareja de pago y apadrinado tiene un único importe asignado. |
| La jerarquía de Persona figuraba como completa y las notas de las reglas usaban formulaciones distintas. | El UML admite una ficha Persona sin subclase y aclara el solapamiento de roles. Las notas RN01–RN03 reflejan la edad derivada, el control temporal de contratos y la exclusividad durante una ayuda activa. | La ficha base puede existir antes del alta de un rol. Fuera de una ayuda activa, una persona puede combinar roles como Empleado y Benefactor. |

Se actualizaron los tres PlantUML, sus SVG y el escenario visual RN03. Se retiraron los tipos SQL del diagrama conceptual y se señaló la unicidad del título de curso por escuela. [Diagramas](modelo_conceptual/)

## 2. Modelo relacional y reglas confirmadas

| Antes | Ahora | Por qué |
| --- | --- | --- |
| Cabían dos cursos con el mismo título en una escuela. | `UNIQUE (escuelaOficio, Titulo)` en el SQL, clave alternativa en el relacional y unicidad por escuela en el UML. | Dos escuelas pueden coincidir en el título. Dentro de una escuela ese título identifica un curso. |
| Las FK usaban las acciones referenciales por defecto. | El SQL declara `ON DELETE RESTRICT ON UPDATE RESTRICT` y la memoria explica la decisión. | Conserva los registros dependientes y evita borrar accidentalmente el historial. |
| La justificación de normalización era general y algunas claves o restricciones quedaban poco visibles. | Se describen dependencias concretas, arcos exclusivos, dominios y las claves alternativas del modelo. También se aclara la PK/FK compartida con Persona y la FK separada de misión en `Estudiante_B`. | Permite defender el diseño y entender qué garantiza cada restricción. |
| El destino de beca figuraba como texto y se había planteado crear una entidad. | El destino queda como texto del centro o localidad declarados. | El grupo confirmó que no necesita gestionar esos destinos como entidades independientes. |

**Teléfonos.** La misma persona puede conservar su número en distintos roles. La base verifica unicidad dentro de cada tabla de perfiles. La comprobación entre perfiles y la identificación de tutores compartidos siguen pendientes de acuerdo. [Modelo relacional](modelo_relacional/modelo_relacional.txt) · [Tablas y restricciones](sql_implementacion_proyecto/oficial_crear_tables.sql)

## 3. Escenarios y pruebas

| Antes | Ahora | Por qué |
| --- | --- | --- |
| RN02 comprobaba principalmente altas de contratos. | Se añadió un subcaso que adelanta el inicio del contrato vigente de Mamadou al 31/12/2025. El cambio se rechaza porque esa fecha coincide con el último día del contrato anterior. | Verifica que la regla se aplica también al editar. Sigue siendo el escenario RN02. |
| La batería de tablas tenía tres operaciones válidas y dieciocho rechazos previstos. | V04 admite el mismo título en otra escuela e I19 rechaza repetirlo en la misma. | Se prueban las dos caras de la nueva clave alternativa. |
| La memoria daba resultados resumidos y la relación con los objetivos no era evidente. | La memoria recoge los datos de entrada de RC01–RC10, los diez subcasos RN y una matriz que los relaciona con requisitos, modelo y perfiles. | Facilita repetir las comprobaciones y defender qué se ha verificado. |

### ¿Hay un escenario por cada requisito general?

Hay **10 escenarios de conducta**, uno por cada RC, y **3 escenarios de reglas de negocio**, uno por cada RN. Los requisitos generales son objetivos amplios y su cobertura se demuestra con esos escenarios. Actualmente no existen cinco escenarios adicionales numerados como RG.

| Objetivo | Escenarios que aportan evidencia |
| --- | --- |
| RG01 · Pagos y gastos | RC01, RC03 y RC07 |
| RG02 · Apadrinamientos | RC03, RC07 y RN02 |
| RG03 · Becas y continuidad | RC05, RC08 y RN01 |
| RG04 · Seguimiento académico | RC04 y RC05 |
| RG05 · Crecimiento y gestión de la asociación | RC01, RC02 y RC10 |

Si la rúbrica exige un caso con identificador propio para cada RG, esos cinco casos aún tendrían que prepararse. [Escenarios](escenarios/) · [Batería de tablas](sql_implementacion_proyecto/comprobacion_crear_tables.sql)

## 4. Memoria y comprobación final

**Antes.** La memoria resumía las explicaciones, los datos de prueba y la comprobación de accesos. La raíz incluía varios informes internos y una lista de tareas.

**Ahora.** La memoria en Word y PDF desarrolla las explicaciones del grupo, mantiene las tablas relacionales, incluye requisitos no funcionales comprobables y documenta las cuentas y privilegios del script de usuarios. Este informe reúne en un solo archivo los cambios recientes para el grupo. La memoria y el README presentan la información de entrega.

**Pruebas realizadas.** En MariaDB 13.0.2 se consultaron las **18 vistas**, se reprodujeron los **10 escenarios de conducta**, pasaron los **10 subcasos RN** y se obtuvieron los **19 rechazos previstos** de la batería. Se autenticaron las **8 cuentas de demostración** y pasaron **11 comprobaciones de permisos**. [Memoria en PDF](Memoria_Atachiarare.pdf) · [Memoria editable](Memoria_Atachiarare.docx)
