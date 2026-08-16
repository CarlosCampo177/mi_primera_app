import 'package:flutter/material.dart';
import 'package:gymsaas_movil/features/entrenamientos/data/sesiones_locales.dart';
import 'package:gymsaas_movil/features/entrenamientos/domain/sesion_entrenamiento.dart';

void main() => runApp(const MiApp());

class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'GymSaaS · Entrenamientos',
    theme: ThemeData(colorSchemeSeed: Colors.deepOrange),
    home: const PantallaSesiones(),
  );
}

class PantallaSesiones extends StatefulWidget {
  const PantallaSesiones({super.key});

  @override
  State<PantallaSesiones> createState() => _PantallaSesionesState();
}

class _PantallaSesionesState extends State<PantallaSesiones> {
  // `late final` en el campo: el Future se crea UNA vez.
  // Crearlo dentro de build() lo relanza en cada reconstrucción — la causa
  // más común de un FutureBuilder que parpadea sin parar.
  late final Future<List<SesionEntrenamiento>> _sesiones = SesionesLocales()
      .obtenerTodas();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mis sesiones')),
    body: FutureBuilder<List<SesionEntrenamiento>>(
      future: _sesiones,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          // El mensaje de CampoInvalido dice el campo. Aquí se ve por
          // qué valió la pena escribirlo.
          return Center(child: Text('No se pudo leer:\n${snapshot.error}'));
        }

        final sesiones = snapshot.data ?? const <SesionEntrenamiento>[];
        return ListView.separated(
          itemCount: sesiones.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final sesion = sesiones[i];
            return ListTile(
              title: Text(sesion.rutina),
              subtitle: Text(
                '${sesion.estado.etiqueta} · ${sesion.totalRepeticiones} reps',
              ),
              trailing: sesion.tieneCargasRegistradas
                  ? const Icon(Icons.fitness_center)
                  : null,
            );
          },
        );
      },
    ),
  );
}
