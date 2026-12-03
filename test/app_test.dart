import 'package:chanchito/main.dart';
import 'package:chanchito/models.dart';
import 'package:chanchito/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ChanchitoStore> _store() async {
  SharedPreferences.setMockInitialValues({});
  final s = ChanchitoStore();
  await s.cargar();
  return s;
}

void main() {
  testWidgets('escribir un gasto lo anota, el chancho reacciona y se puede deshacer', (tester) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final store = await _store();
    await tester.pumpWidget(ChanchitoApp(store: store));
    await tester.pump();

    await tester.enterText(find.byType(TextField), '8 lucas en puchos');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump(const Duration(milliseconds: 500));

    expect(store.movimientos, hasLength(1));
    expect(store.movimientos.first.monto, 8000);
    expect(store.movimientos.first.categoriaId, 'cigarros');
    await tester.scrollUntilVisible(find.text('Puchos'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Puchos'), findsOneWidget);
    expect(find.textContaining('Anotado: −\$8.000'), findsOneWidget);
    expect(store.reaccion.animo, Animo.enojado); // picante 2 + vicio
    expect(find.text(store.reaccion.texto), findsOneWidget);

    await tester.tap(find.text('Deshacer'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(store.movimientos, isEmpty);
  });

  testWidgets('frase sin monto: el chancho pregunta y no anota nada', (tester) async {
    final store = await _store();
    await tester.pumpWidget(ChanchitoApp(store: store));
    await tester.enterText(find.byType(TextField), 'compré unas zapatillas');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump(const Duration(milliseconds: 500));
    expect(store.movimientos, isEmpty);
    expect(store.reaccion.animo, Animo.sudando);
    expect(store.reaccion.texto, contains('?'));
  });

  test('gasto sensible: sin chiste', () async {
    final store = await _store();
    store.setPicante(3);
    store.registrar('300 lucas del funeral de mi tata');
    expect(store.reaccion.animo, isNot(Animo.enojado));
    expect(store.reaccion.texto, anyOf(contains('no se elige'), contains('Ánimo')));
  });

  test('abono por voz encuentra la meta por nombre', () async {
    final store = await _store();
    store.crearMeta('Viaje a Japón', 'avion', 3000000, null);
    store.crearMeta('Auto', 'auto', 5000000, null);
    store.registrar('ahorré 50 lucas para japón');
    expect(store.metas.first.ahorrado, 50000);
    expect(store.metas.last.ahorrado, 0);
    expect(store.reaccion.animo, Animo.celebrando);
  });

  test('el ánimo del mes sigue la proporción gasto / ingreso', () async {
    final store = await _store();
    expect(store.animoDelMes, Animo.choro);
    store.registrar('me llegó el sueldo 1 palo');
    expect(store.animoDelMes, Animo.feliz);
    store.registrar('pagué el arriendo 700 lucas');
    expect(store.animoDelMes, Animo.choro);
    store.registrar('gasté 200 lucas en el super');
    expect(store.animoDelMes, Animo.sudando);
    store.registrar('gasté 200 lucas en ropa');
    expect(store.animoDelMes, Animo.desmayado);
  });
}
