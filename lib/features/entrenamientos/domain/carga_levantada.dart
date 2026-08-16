import 'package:gymsaas_movil/core/json.dart';

/// Cuánto peso se levantó en un ejercicio de la sesión.
///
/// Es un **objeto de valor**: dos cargas con el mismo ejercicio, peso y
/// repeticiones son la misma carga, así que no lleva `id` y se compara por
/// contenido — no importa quién la registró ni en qué sesión apareció.
class CargaLevantada {
  const CargaLevantada({
    required this.ejercicio,
    required this.pesoKg,
    required this.repeticiones,
  }) : assert(pesoKg >= 0, 'el peso no puede ser negativo'),
       assert(repeticiones > 0, 'las repeticiones deben ser al menos 1');

  factory CargaLevantada.fromJson(Map<String, dynamic> json) => CargaLevantada(
    ejercicio: leerTexto(json, 'ejercicio'),
    pesoKg: leerDecimal(json, 'pesoKg'),
    repeticiones: leerEntero(json, 'repeticiones'),
  );

  final String ejercicio;
  final double pesoKg;
  final int repeticiones;

  Map<String, dynamic> toJson() => {
    'ejercicio': ejercicio,
    'pesoKg': pesoKg,
    'repeticiones': repeticiones,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CargaLevantada &&
          other.ejercicio == ejercicio &&
          other.pesoKg == pesoKg &&
          other.repeticiones == repeticiones;

  @override
  int get hashCode => Object.hash(ejercicio, pesoKg, repeticiones);

  @override
  String toString() =>
      'CargaLevantada($ejercicio, ${pesoKg}kg × $repeticiones)';
}
