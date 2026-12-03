import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'chancho.dart';
import 'pantallas/inicio.dart';
import 'pantallas/metas.dart';
import 'pantallas/resumen.dart';
import 'store.dart';
import 'ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final store = ChanchitoStore();
  await store.cargar();
  runApp(ChanchitoApp(store: store));
}

class ChanchitoApp extends StatelessWidget {
  final ChanchitoStore store;
  const ChanchitoApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: rosa, surface: crema),
      scaffoldBackgroundColor: crema,
    );
    return StoreScope(
      store: store,
      child: MaterialApp(
        title: 'Chanchito',
        debugShowCheckedModeBanner: false,
        theme: base.copyWith(
          textTheme: base.textTheme.apply(bodyColor: tinta, displayColor: tinta),
          inputDecorationTheme: const InputDecorationTheme(
            labelStyle: TextStyle(fontWeight: FontWeight.w700),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: tinta, width: 2.5)),
          ),
        ),
        home: const _Casa(),
      ),
    );
  }
}

class _Casa extends StatefulWidget {
  const _Casa();

  @override
  State<_Casa> createState() => _CasaState();
}

class _CasaState extends State<_Casa> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        // Tocar fuera del campo de texto esconde el teclado
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        behavior: HitTestBehavior.translucent,
        child: SafeArea(
          bottom: false,
          child: IndexedStack(index: _tab, children: const [InicioPantalla(), ResumenPantalla(), MetasPantalla()]),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: tinta, width: 2.5)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                for (final (i, icono, label) in [
                  (0, Icons.savings_rounded, 'Inicio'),
                  (1, Icons.pie_chart_rounded, 'Resumen'),
                  (2, Icons.flag_rounded, 'Metas'),
                ])
                  Expanded(
                    child: Semantics(
                      selected: _tab == i,
                      button: true,
                      label: label,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _tab = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 14),
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: _tab == i ? amarillo : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: _tab == i ? tinta : Colors.transparent, width: 2),
                          ),
                          child: ExcludeSemantics(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedScale(
                                  scale: _tab == i ? 1.2 : 1,
                                  duration: const Duration(milliseconds: 250),
                                  curve: Curves.elasticOut,
                                  child: Icon(icono, color: tinta, size: 24),
                                ),
                                Text(label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
