import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gymsaas_movil/core/json.dart';
import 'package:gymsaas_movil/features/entrenamientos/domain/carga_levantada.dart';
import 'package:gymsaas_movil/features/entrenamientos/domain/estado_sesion.dart';
import 'package:gymsaas_movil/features/entrenamientos/domain/sesion_entrenamiento.dart';

SesionEntrenamiento ejemplo({
  EstadoSesion? estado,
  List<CargaLevantada>? cargas,
}) => SesionEntrenamiento(
  id: 'sesion-001',
  rutina: 'Push Day',
  fechaPlaneada: DateTime.utc(2026, 8, 10, 14, 0),
  estado: estado ?? const Planeada(),
  cargas: cargas ?? const <CargaLevantada>[],
);

void main() {
  group('serialización', () {
    test('una sesión sobrevive la ida y vuelta a JSON sin perder nada', () {
      final original = ejemplo(
        estado: Completada(DateTime.utc(2026, 8, 10, 15, 10), 70),
        cargas: const [
          CargaLevantada(
            ejercicio: 'Press banca',
            pesoKg: 60.0,
            repeticiones: 8,
          ),
        ],
      );

      // Pasa por TEXTO, no solo por Map: así también se prueba que las
      // fechas y las listas anidadas sobreviven a jsonEncode.
      final texto = jsonEncode(original.toJson());
      final vuelta = SesionEntrenamiento.fromJson(
        jsonDecode(texto) as Map<String, dynamic>,
      );

      expect(vuelta, equals(original));
    });

    test('una sesión sin la clave cargas se lee con la lista vacía', () {
      final json = ejemplo().toJson()..remove('cargas');
      expect(SesionEntrenamiento.fromJson(json).cargas, isEmpty);
    });

    test('una sesión sin rutina dice QUÉ campo falló, no solo que falló', () {
      final json = ejemplo().toJson()..remove('rutina');

      expect(
        () => SesionEntrenamiento.fromJson(json),
        throwsA(isA<CampoInvalido>().having((e) => e.campo, 'campo', 'rutina')),
      );
    });

    test('una fecha que no es ISO 8601 se rechaza', () {
      final json = ejemplo().toJson()..['fechaPlaneada'] = '10 de agosto';
      expect(
        () => SesionEntrenamiento.fromJson(json),
        throwsA(isA<CampoInvalido>()),
      );
    });

    test('la hora se conserva en UTC y no se corre cinco horas', () {
      final json = ejemplo().toJson();
      expect(json['fechaPlaneada'], '2026-08-10T14:00:00.000Z');
    });
  });

  group('igualdad', () {
    test('dos sesiones con los mismos datos son iguales', () {
      expect(ejemplo(), equals(ejemplo()));
    });

    test('dos sesiones con los mismos datos comparten hashCode', () {
      // Sin esto, meterlas en un Set daría dos elementos donde debería
      // haber uno.
      expect(ejemplo().hashCode, equals(ejemplo().hashCode));
      expect({ejemplo(), ejemplo()}.length, 1);
    });

    test('dos sesiones con cargas distintas NO son iguales', () {
      const cargaA = CargaLevantada(
        ejercicio: 'Sentadilla',
        pesoKg: 80,
        repeticiones: 5,
      );
      const cargaB = CargaLevantada(
        ejercicio: 'Sentadilla',
        pesoKg: 90,
        repeticiones: 5,
      );

      expect(
        ejemplo(cargas: const [cargaA]),
        isNot(equals(ejemplo(cargas: const [cargaB]))),
      );
    });

    test('copyWith cambia solo lo que se le pasa', () {
      final original = ejemplo();
      final copia = original.copyWith(rutina: 'Pull Day');

      expect(copia.rutina, 'Pull Day');
      expect(copia.id, original.id);
      expect(copia.fechaPlaneada, original.fechaPlaneada);
    });
  });

  group('reglas de negocio', () {
    test('una sesión completada no se puede editar', () {
      final completada = ejemplo(
        estado: Completada(DateTime.utc(2026, 8, 10, 15), 60),
      );
      expect(completada.sePuedeEditar, isFalse);
    });

    test('una sesión saltada sí se puede editar: se reprograma', () {
      const saltada = Saltada('Dolor en la rodilla');
      expect(ejemplo(estado: saltada).sePuedeEditar, isTrue);
    });

    test('una sesión planeada con fecha pasada está atrasada', () {
      final ahora = DateTime.utc(
        2026,
        8,
        15,
      ); // días después de la fecha planeada
      expect(ejemplo().estaAtrasada(ahora), isTrue);
    });

    test('el total de repeticiones suma todas las cargas registradas', () {
      final sesion = ejemplo(
        cargas: const [
          CargaLevantada(ejercicio: 'Press banca', pesoKg: 60, repeticiones: 8),
          CargaLevantada(
            ejercicio: 'Press militar',
            pesoKg: 35,
            repeticiones: 10,
          ),
        ],
      );
      expect(sesion.totalRepeticiones, 18);
    });
  });
}
