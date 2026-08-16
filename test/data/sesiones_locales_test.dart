import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:gymsaas_movil/core/json.dart';
import 'package:gymsaas_movil/features/entrenamientos/data/sesiones_locales.dart';

const _json = '''
[
  {
    "id": "sesion-001",
    "rutina": "Push Day",
    "fechaPlaneada": "2026-08-10T14:00:00Z",
    "estado": { "tipo": "planeada" }
  }
]
''';

void main() {
  test('lee la lista completa del archivo', () async {
    final repo = SesionesLocales(lector: (_) async => _json);
    expect((await repo.obtenerTodas()).length, 1);
  });

  test('busca por id y devuelve null cuando no está', () async {
    final repo = SesionesLocales(lector: (_) async => _json);

    expect((await repo.obtenerPorId('sesion-001'))?.rutina, 'Push Day');
    expect(await repo.obtenerPorId('no-existe'), isNull);
  });

  test('obtenerPendientes excluye completadas y saltadas', () async {
    const jsonConVarios = '''
    [
      { "id": "s1", "rutina": "A", "fechaPlaneada": "2026-08-10T14:00:00Z",
        "estado": { "tipo": "planeada" } },
      { "id": "s2", "rutina": "B", "fechaPlaneada": "2026-08-10T14:00:00Z",
        "estado": { "tipo": "completada", "finEn": "2026-08-10T15:00:00Z", "duracionMinutos": 60 } }
    ]
    ''';
    final repo = SesionesLocales(lector: (_) async => jsonConVarios);

    final pendientes = await repo.obtenerPendientes();
    expect(pendientes.length, 1);
    expect(pendientes.first.id, 's1');
  });

  test('un archivo que no es una lista se rechaza', () async {
    final repo = SesionesLocales(lector: (_) async => '{"a": 1}');
    expect(repo.obtenerTodas(), throwsA(isA<CampoInvalido>()));
  });

  test(
    'el asset declarado en pubspec existe y el modelo lo entiende',
    () async {
      // Esta SÍ toca el bundle real: es la única que caza "olvidé el pubspec".
      TestWidgetsFlutterBinding.ensureInitialized();

      final repo = SesionesLocales(lector: rootBundle.loadString);
      expect((await repo.obtenerTodas()).length, greaterThanOrEqualTo(3));
    },
  );
}
