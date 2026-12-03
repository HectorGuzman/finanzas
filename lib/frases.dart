import 'dart:math';

import 'models.dart';

/// Picante: 1 = suave, 2 = directo, 3 = sin filtro.
/// Placeholders: {monto} {total} {veces}
const _reacciones = <String, Map<int, List<String>>>{
  'cigarros': {
    1: [
      'Otra cajetilla… tus pulmones mandaron saludos. Y una queja formal.',
      'Puchos de nuevo, compare. ¿Y si probamos con chicle?',
    ],
    2: [
      'Llevas {total} en puchos este mes. Eso no es un vicio, es una suscripción premium al médico.',
      '{veces} veces fumando plata este mes. El humo se va y las lucas también.',
    ],
    3: [
      'Con lo que fumai te vai a ganar un cáncer de regalo. Y ni siquiera viene envuelto.',
      '{total} en cigarros. Estai pagando en cuotas tu propia tos de abuelo, hermano.',
      'Sigue fumando nomás… los del cementerio también tienen metas de venta.',
    ],
  },
  'copete': {
    1: ['Salud… pero con moderación, campeón.', 'Una heladita no le hace mal a nadie. Diez sí.'],
    2: [
      '{total} en copete este mes. El hígado ya está pidiendo licencia médica.',
      '{veces} carretes este mes. ¿Tu chancho es alcancía o barril?',
    ],
    3: [
      'Con {total} en chelas, tu guata ya tiene RUT propio.',
      'Hermano, a este ritmo tu hígado va a renunciar y te va a demandar por despido injustificado.',
    ],
  },
  'apuestas': {
    1: ['La casa siempre gana, compare. Y tú no eres la casa.'],
    2: ['{total} en apuestas. Si querís perder plata, dámela a mí que yo al menos la guardo.'],
    3: [
      'El único que se está haciendo millonario aquí es el casino. Suelta el celular, hermano.',
      '{veces} apuestas este mes. Tu meta de ahorro ahora se llama "pagar deudas".',
    ],
  },
  'delivery': {
    1: ['Otra vez delivery… ¿la cocina es de adorno?', 'Rico, rico. ¿Pero cocinar cuándo?'],
    2: [
      '{veces} deliverys este mes. El repartidor ya te saluda por tu nombre.',
      '{total} en delivery. Te estai comiendo tus metas, literal.',
    ],
    3: [
      '{total} en delivery. Con eso te comprabai una olla y aprendiai a cocinar, flojo.',
      'Sigue pidiendo así y el repartidor va a salir en tu testamento.',
    ],
  },
  'cafe': {
    1: ['Cafecito pa\' la vida.', 'Un cafecito no se le niega a nadie.'],
    2: ['{veces} cafés este mes. El barista ya tiene tu foto en la pared.'],
    3: ['{total} en café. Con eso te comprabai una cafetera y te sobraba pa\' las galletas.'],
  },
  'ropa': {
    1: ['Pinta nueva, actitud nueva. Pero tranqui con la tarjeta.'],
    2: ['{total} en ropa este mes. ¿Vai a desfilar en Milán o qué?'],
    3: ['Tenís más poleras que días tiene el año y igual te vestís igual. Suelta la tarjeta.'],
  },
  'bencina': {
    1: ['Bencina cargada, ruedas felices.', 'Estanque lleno, billetera un poquito más vacía.'],
    2: ['{total} en bencina este mes. ¿Estai haciendo Uber sin cobrar?'],
    3: ['Con lo que gastai en bencina, los jeques árabes te mandan saludos para Navidad.'],
  },
  'transporte': {
    1: ['Moviéndote por la ciudad como jefe.'],
    2: ['{veces} viajes este mes. Las piernas también vienen de fábrica, ¿cachai?'],
    3: ['{total} en Uber. Hermano, el metro existe y no te cobra tarifa dinámica.'],
  },
  'comida': {
    1: ['Comprar en el súper: decisión de adulto responsable. Te felicito.'],
    2: ['Ojo con ir al súper con hambre, que después llegai con puras papas fritas.'],
    3: ['{total} en súper. O comís como regimiento o te estai llevando las galletas caras.'],
  },
  'cuentas': {
    1: ['Cuentas al día: aburrido, pero de campeón.'],
    2: ['Pagar cuentas no es divertido, pero dormir tranquilo sí.'],
    3: ['Cuentas pagadas. Mírate, casi pareces adulto funcional.'],
  },
  'entretencion': {
    1: ['Hay que pasarlo bien también.'],
    2: ['{veces} gastos en entretención este mes. ¿Usai todas esas suscripciones o las coleccionai?'],
    3: ['{total} en entretención. Salir a caminar es gratis y no tiene publicidad, hermano.'],
  },
  'mascotas': {
    1: ['Todo por el regalón. Ese sí que te quiere sin juzgar tus gastos.'],
  },
  'educacion': {
    1: ['Invertir en la cabeza nunca es mala idea. Aplausos, compare.'],
  },
  'salud': {
    1: ['La salud primero, siempre. Anotado, y que te mejorí.'],
  },
  'otros': {
    1: ['Anotado. No cacho bien qué es, pero lo anoté igual.', 'Listo, al libro. ¿Seguimos?'],
  },
  'sueldo': {
    1: [
      '¡Llegó la plata! Ahora no te la gastís toda el primer fin de semana.',
      '¡Sueldo en la cuenta! Antes de ir al mall, ¿cuánto va pa\' tus metas?',
    ],
    2: ['Llegaron las lucas. Tranqui, que el 15 andai pato de nuevo si no me hací caso.'],
    3: ['Sueldo adentro. Ya, ahora hazte el rico por tres días como siempre.'],
  },
  'extra': {
    1: ['¡Platita extra! Eso va directo al chancho, ¿o no?'],
    2: ['Lucas extra… no me digai que ya estai pensando en zapatillas.'],
  },
};

const _sensible = [
  'Uf, eso no se elige. Ya lo anoté; tú preocúpate de lo importante.',
  'Anotado. Ánimo, compare. Aquí estoy pa\' ordenar las lucas, tú ocúpate de los tuyos.',
];

const _sinMonto = [
  '¿Y cuánto fue, compare? Dime el monto, tipo "30 lucas".',
  'Me faltó la plata en la frase. ¿Cuánto fue?',
];

const saludos = [
  'Wena, compare. Cuéntame en qué se te fue la plata hoy.',
  '¿Qué hubo? Dime "gasté 5 lucas en pan" y yo me encargo.',
  'Aquí estoy, cuidando tus lucas como si fueran mías.',
];

const _consejos = <String, String>{
  'cigarros':
      'Una cajetilla al día son más de 150 lucas al mes. Dejarlo es el mejor negocio que vas a hacer en tu vida.',
  'copete': 'Alterna cada chela con un vaso de agua: gastai la mitad y al otro día no te morís.',
  'apuestas': 'Si sientes que no puedes parar de apostar, pedir ayuda es de valientes. En serio.',
  'delivery': 'Cocina el domingo para tres días. Ahorrai plata y el repartidor descansa.',
  'cafe': 'Un café de cafetería al día son como 60 lucas al mes. Uno en la casa y uno afuera, y ganai igual.',
  'ropa': 'Regla de las 48 horas: si todavía lo querís dos días después, cómpralo.',
  'bencina': 'Revisa la presión de los neumáticos: con la presión correcta gastai menos bencina.',
  'transporte': 'Si el viaje es de menos de 2 km, camina. Tu billetera y tus piernas te lo agradecen.',
  'entretencion': 'Revisa tus suscripciones: la que no usaste este mes, chao.',
  'comida': 'Haz la lista antes de ir al súper y no vayas con hambre. Clásico, pero funciona.',
  'cuentas':
      'Revisa si tu plan de celular o internet tiene una versión más barata. Llamar amenazando con irte funciona.',
};

const consejoGeneral = 'Págate a ti primero: apenas llegue el sueldo, mueve un porcentaje a tus metas antes de gastar.';

String consejoPara(String? categoriaId) => _consejos[categoriaId] ?? consejoGeneral;

class Frases {
  final _rnd = Random();
  final _recientes = <String>[];

  String _elegir(List<String> opciones) {
    final frescas = opciones.where((o) => !_recientes.contains(o)).toList();
    final f = (frescas.isEmpty ? opciones : frescas)[_rnd.nextInt((frescas.isEmpty ? opciones : frescas).length)];
    _recientes.add(f);
    if (_recientes.length > 8) _recientes.removeAt(0);
    return f;
  }

  String saludo() => _elegir(saludos);
  String sinMonto() => _elegir(_sinMonto);
  String sensible() => _elegir(_sensible);

  /// Elige la reacción del nivel de picante pedido (o el más alto disponible por debajo).
  String reaccion(Categoria c, int picante, {required int monto, required int total, required int veces}) {
    final porNivel = _reacciones[c.id] ?? _reacciones['otros']!;
    var nivel = picante;
    while (nivel > 1 && !porNivel.containsKey(nivel)) {
      nivel--;
    }
    var opciones = porNivel[nivel] ?? porNivel.values.first;
    // Los textos con {veces}/{total} solo tienen gracia si ya hay historia
    if (veces < 2) {
      final simples = opciones.where((o) => !o.contains('{veces}') && !o.contains('{total}')).toList();
      if (simples.isNotEmpty) {
        opciones = simples;
      } else if (porNivel[1] != null) {
        opciones = porNivel[1]!;
      }
    }
    return _elegir(
      opciones,
    ).replaceAll('{monto}', plata(monto)).replaceAll('{total}', plata(total)).replaceAll('{veces}', '$veces');
  }
}
