import 'package:gymsaas_movil/features/entrenamientos/domain/sesion_entrenamiento.dart';

/// Lo que la aplicación necesita saber de las sesiones de entrenamiento.
///
/// `abstract interface class` = solo contrato: nadie puede heredar de aquí,
/// solo implementarlo. Es la declaración de intenciones más explícita que
/// hay.
abstract interface class SesionesRepository {
  Future<List<SesionEntrenamiento>> obtenerTodas();

  Future<SesionEntrenamiento?> obtenerPorId(String id);

  /// Propio de este dominio: todas las sesiones que aún no se cerraron
  /// (planeadas o en curso), útil para mostrar "lo pendiente" en la pantalla
  /// principal sin que la lógica de filtrado viva en el widget.
  Future<List<SesionEntrenamiento>> obtenerPendientes();
}
