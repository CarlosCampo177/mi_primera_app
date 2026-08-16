# GymSaaS Móvil — Entrenamientos

Los usuarios del gimnasio siguen sus rutinas en papel o notas sueltas y
pierden el registro de qué peso levantaron la última vez y si completaron
la sesión del día.

## El dominio

- `SesionEntrenamiento` — entidad principal. Identidad: `id`.
- `CargaLevantada`      — objeto de valor (ejercicio, peso, repeticiones).
- `EstadoSesion`        — sellada: Planeada · EnCurso · Completada · Saltada.

### Decisión: modelo escrito a mano, no con freezed

Se intentó generar el modelo con freezed (Paso 11). La versión resuelta
automáticamente por `pub add` (`4.0.0-dev.3`) es una versión de desarrollo
inestable que generó solo 1 de 3 archivos, dejando el proyecto sin compilar.
Al fijar una versión estable (`freezed ^3.2.0`), esta entra en conflicto de
dependencias con `json_serializable`, que exige una versión de `source_gen`
incompatible con la serie 3.x de freezed disponible en este entorno.

Se priorizó tener un modelo funcionando y completamente probado (18 pruebas
en verde) sobre seguir depurando conflictos de versiones con el cierre de
entrega encima. La estructura del código (`domain/` sin dependencias de
Flutter, interfaz de repositorio intercambiable) queda igual de válida
escrita a mano, y de hecho conserva mensajes de error más específicos
(`CampoInvalido` con el nombre exacto del campo) que los que ofrece por
defecto el `fromJson` generado.

## Cómo correrlo

    flutter pub get
    flutter test
    flutter run