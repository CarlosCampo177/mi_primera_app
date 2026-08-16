import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:gymsaas_movil/core/json.dart';
import 'package:gymsaas_movil/features/entrenamientos/domain/estado_sesion.dart';
import 'package:gymsaas_movil/features/entrenamientos/domain/sesion_entrenamiento.dart';
import 'package:gymsaas_movil/features/entrenamientos/domain/sesiones_repository.dart';

/// Cómo se lee un archivo de texto. Se inyecta para poder probar sin assets.
typedef LectorDeAssets = Future<String> Function(String ruta);

class SesionesLocales implements SesionesRepository {
  /// El lector entra por el constructor. En producción es `rootBundle`; en
  /// las pruebas, una función que devuelve una cadena. Esa costura de dos
  /// líneas es lo que hace que las pruebas no necesiten ni Flutter ni el
  /// bundle.
  SesionesLocales({
    LectorDeAssets? lector,
    this.ruta = 'assets/data/entrenamientos.json',
  }) : _lector = lector ?? rootBundle.loadString;

  final LectorDeAssets _lector;
  final String ruta;

  /// El archivo no cambia mientras la app corre: leerlo y parsearlo en cada
  /// pantalla sería tirar trabajo a la basura.
  List<SesionEntrenamiento>? _cache;

  @override
  Future<List<SesionEntrenamiento>> obtenerTodas() async {
    final guardado = _cache;
    if (guardado != null) return guardado;

    final crudo = await _lector(ruta);
    final decodificado = jsonDecode(crudo);

    if (decodificado is! List) {
      throw const CampoInvalido(
        '(raíz)',
        'el archivo debe contener una lista',
        null,
      );
    }

    return _cache = decodificado
        .map((e) => SesionEntrenamiento.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<SesionEntrenamiento?> obtenerPorId(String id) async {
    // Bucle explícito: devuelve null si no encuentra, y se lee mejor que
    // firstWhere con un orElse forzado.
    for (final sesion in await obtenerTodas()) {
      if (sesion.id == id) return sesion;
    }
    return null;
  }

  @override
  Future<List<SesionEntrenamiento>> obtenerPendientes() async {
    final todas = await obtenerTodas();
    return todas
        .where((s) => s.estado is Planeada || s.estado is EnCurso)
        .toList(growable: false);
  }
}
