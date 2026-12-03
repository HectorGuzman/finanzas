import 'package:chanchito/models.dart';
import 'package:chanchito/parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final casos = <String, int?>{
    'gasté 30 lucas en bencina': 30000,
    'Gasté 30.000 en benzina': 30000,
    r'pagué $30,000 en la copec': 30000,
    'me llegó mi sueldo de 4 millones 200 mil': 4200000,
    'me llegó el sueldo, 4 palos 200': 4200000,
    'me pagaron 4,2 palos': 4200000,
    'me pagaron 4.2M': 4200000,
    'medio palo en el arriendo': 500000,
    'palo y medio de bono': 1500000,
    'una luca en pan': 1000,
    'compré una polera en 15 lucas': 15000,
    'gasté treinta y cinco lucas en el super': 35000,
    'mil pesos en el metro': 1000,
    'una gamba de chicle': 100,
    'me tomé 3 chelas por 6 lucas': 6000,
    'compré 2 cajetillas por 6000': 6000,
    'gasté 15k en sushi': 15000,
    'compre unas zapatillas': null,
  };
  for (final e in casos.entries) {
    test('monto: ${e.key}', () => expect(interpretar(e.key).monto, e.value));
  }

  test('categorías y tipo', () {
    expect(interpretar('gasté 30 lucas en bencina').categoria.id, 'bencina');
    expect(interpretar('me llegó el sueldo, 4 palos').tipo, TipoMov.ingreso);
    expect(interpretar('me llegó el sueldo, 4 palos').categoria.id, 'sueldo');
    expect(interpretar('8 lucas en puchos').categoria.id, 'cigarros');
    expect(interpretar('15 lucas en uber eats').categoria.id, 'delivery');
    expect(interpretar('5 lucas en uber').categoria.id, 'transporte');
    expect(interpretar('pagué el sueldo de la nana 500 lucas').tipo, TipoMov.gasto);
    expect(interpretar('bono de 200 lucas').tipo, TipoMov.ingreso);
    expect(interpretar('300 lucas del funeral de mi tata').sensible, true);
    expect(interpretar('ayer gasté 3 lucas en pan').fecha.day, DateTime.now().subtract(const Duration(days: 1)).day);
    final a = interpretar('ahorré 50 lucas para el viaje a japón');
    expect(a.esAbono, true);
    expect(a.monto, 50000);
    expect(a.metaBuscada, 'viaje a japon');
  });
}
