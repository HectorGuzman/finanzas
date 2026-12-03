import 'package:flutter/material.dart';

enum TipoMov { gasto, ingreso }

/// Ánimos del chancho. Los "base" salen del estado del mes; los demás son
/// reacciones momentáneas a lo que acabas de registrar.
enum Animo { choro, feliz, sudando, desmayado, enojado, celebrando }

class Categoria {
  final String id;
  final String nombre;
  final IconData icono;
  final Color color;
  final TipoMov tipo;

  /// Si es un "vicio", el chancho se enoja cuando el picante está alto.
  final bool vicio;

  /// Palabras (ya normalizadas: minúsculas y sin tildes) que la identifican.
  final List<String> claves;

  const Categoria({
    required this.id,
    required this.nombre,
    required this.icono,
    required this.color,
    this.tipo = TipoMov.gasto,
    this.vicio = false,
    this.claves = const [],
  });
}

const categorias = <Categoria>[
  Categoria(
    id: 'cigarros',
    nombre: 'Cigarros',
    icono: Icons.smoking_rooms_rounded,
    color: Color(0xFF8D8D8D),
    vicio: true,
    claves: ['cigarro', 'cigarros', 'pucho', 'puchos', 'cajetilla', 'cajetillas', 'tabaco', 'vape', 'vaper', 'pod'],
  ),
  Categoria(
    id: 'copete',
    nombre: 'Copete',
    icono: Icons.sports_bar_rounded,
    color: Color(0xFFFFB627),
    vicio: true,
    claves: [
      'copete',
      'copetes',
      'cerveza',
      'cervezas',
      'chela',
      'chelas',
      'piscola',
      'piscolas',
      'pisco',
      'vino',
      'bar',
      'carrete',
      'ron',
      'whisky',
      'vodka',
      'terremoto',
      'schop',
      'botilleria',
    ],
  ),
  Categoria(
    id: 'apuestas',
    nombre: 'Apuestas',
    icono: Icons.casino_rounded,
    color: Color(0xFF9B5DE5),
    vicio: true,
    claves: ['apuesta', 'apuestas', 'aposte', 'casino', 'loto', 'kino', 'raspe', 'betano', 'jugada', 'tragamonedas'],
  ),
  Categoria(
    id: 'delivery',
    nombre: 'Delivery',
    icono: Icons.delivery_dining_rounded,
    color: Color(0xFFFF6B6B),
    vicio: true,
    claves: [
      'delivery',
      'rappi',
      'pedidosya',
      'uber eats',
      'ubereats',
      'pizza',
      'sushi',
      'completo',
      'completos',
      'hamburguesa',
      'mcdonalds',
      'burger king',
      'kfc',
      'shawarma',
    ],
  ),
  Categoria(
    id: 'bencina',
    nombre: 'Bencina',
    icono: Icons.local_gas_station_rounded,
    color: Color(0xFF00A6A6),
    claves: [
      'bencina',
      'benzina',
      'nafta',
      'combustible',
      'copec',
      'shell',
      'petrobras',
      'aramco',
      'diesel',
      'petroleo',
    ],
  ),
  Categoria(
    id: 'transporte',
    nombre: 'Transporte',
    icono: Icons.local_taxi_rounded,
    color: Color(0xFF4EA8DE),
    claves: [
      'uber',
      'didi',
      'cabify',
      'taxi',
      'colectivo',
      'metro',
      'micro',
      'bip',
      'peaje',
      'tag',
      'estacionamiento',
      'pasaje',
    ],
  ),
  Categoria(
    id: 'comida',
    nombre: 'Súper y comida',
    icono: Icons.shopping_cart_rounded,
    color: Color(0xFF52B788),
    claves: [
      'supermercado',
      'super',
      'lider',
      'jumbo',
      'unimarc',
      'tottus',
      'santa isabel',
      'almuerzo',
      'pan',
      'feria',
      'comida',
      'verduras',
      'carniceria',
    ],
  ),
  Categoria(
    id: 'cafe',
    nombre: 'Café',
    icono: Icons.coffee_rounded,
    color: Color(0xFFA0522D),
    vicio: true,
    claves: ['cafe', 'cafecito', 'starbucks', 'juan valdez', 'cortado', 'latte', 'capuchino'],
  ),
  Categoria(
    id: 'ropa',
    nombre: 'Ropa y pinta',
    icono: Icons.checkroom_rounded,
    color: Color(0xFFF15BB5),
    vicio: true,
    claves: [
      'ropa',
      'zapatillas',
      'zapatos',
      'polera',
      'poleras',
      'pantalon',
      'jeans',
      'chaqueta',
      'falabella',
      'paris',
      'ripley',
      'shein',
      'mall',
      'zara',
      'h&m',
    ],
  ),
  Categoria(
    id: 'cuentas',
    nombre: 'Cuentas y casa',
    icono: Icons.home_rounded,
    color: Color(0xFF577590),
    claves: [
      'arriendo',
      'luz',
      'agua',
      'gas',
      'internet',
      'celular',
      'plan',
      'dividendo',
      'gastos comunes',
      'cuenta',
      'cuentas',
      'contribuciones',
      'seguro',
    ],
  ),
  Categoria(
    id: 'salud',
    nombre: 'Salud',
    icono: Icons.medication_rounded,
    color: Color(0xFF43AA8B),
    claves: [
      'farmacia',
      'remedio',
      'remedios',
      'medico',
      'doctor',
      'dentista',
      'isapre',
      'fonasa',
      'examen',
      'examenes',
      'consulta',
      'clinica',
      'hospital',
      'kine',
      'psicologo',
    ],
  ),
  Categoria(
    id: 'entretencion',
    nombre: 'Entretención',
    icono: Icons.sports_esports_rounded,
    color: Color(0xFF7B2CBF),
    claves: [
      'netflix',
      'spotify',
      'disney',
      'hbo',
      'max',
      'cine',
      'juego',
      'juegos',
      'steam',
      'play',
      'playstation',
      'xbox',
      'nintendo',
      'concierto',
      'entrada',
      'entradas',
      'estadio',
    ],
  ),
  Categoria(
    id: 'mascotas',
    nombre: 'Mascotas',
    icono: Icons.pets_rounded,
    color: Color(0xFFE09F3E),
    claves: ['perro', 'gato', 'veterinario', 'vete', 'mascota', 'alimento de perro', 'arena'],
  ),
  Categoria(
    id: 'educacion',
    nombre: 'Educación',
    icono: Icons.school_rounded,
    color: Color(0xFF3A86FF),
    claves: ['colegio', 'universidad', 'u', 'curso', 'libro', 'libros', 'matricula', 'mensualidad', 'jardin'],
  ),
  Categoria(id: 'otros', nombre: 'Otros', icono: Icons.savings_rounded, color: Color(0xFFBDB2A7)),
  Categoria(
    id: 'sueldo',
    nombre: 'Sueldo',
    icono: Icons.payments_rounded,
    color: Color(0xFF2EC4B6),
    tipo: TipoMov.ingreso,
    claves: ['sueldo', 'salario', 'remuneracion', 'liquidacion'],
  ),
  Categoria(
    id: 'extra',
    nombre: 'Plata extra',
    icono: Icons.attach_money_rounded,
    color: Color(0xFF06D6A0),
    tipo: TipoMov.ingreso,
    claves: [
      'bono',
      'aguinaldo',
      'freelance',
      'pololo',
      'pololito',
      'vendi',
      'venta',
      'honorarios',
      'boleta',
      'reembolso',
      'devolucion',
      'regalo',
      'premio',
    ],
  ),
];

Categoria categoriaPorId(String id) =>
    categorias.firstWhere((c) => c.id == id, orElse: () => categorias.firstWhere((c) => c.id == 'otros'));

class Movimiento {
  final String id;
  final int monto;
  final TipoMov tipo;
  final String categoriaId;
  final String titulo;
  final String nota;
  final DateTime fecha;

  const Movimiento({
    required this.id,
    required this.monto,
    required this.tipo,
    required this.categoriaId,
    required this.titulo,
    required this.nota,
    required this.fecha,
  });

  Categoria get categoria => categoriaPorId(categoriaId);

  Movimiento copyWith({int? monto, TipoMov? tipo, String? categoriaId, String? titulo}) => Movimiento(
    id: id,
    monto: monto ?? this.monto,
    tipo: tipo ?? this.tipo,
    categoriaId: categoriaId ?? this.categoriaId,
    titulo: titulo ?? this.titulo,
    nota: nota,
    fecha: fecha,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'monto': monto,
    'tipo': tipo.name,
    'categoriaId': categoriaId,
    'titulo': titulo,
    'nota': nota,
    'fecha': fecha.toIso8601String(),
  };

  factory Movimiento.fromJson(Map<String, dynamic> j) => Movimiento(
    id: j['id'] as String,
    monto: j['monto'] as int,
    tipo: TipoMov.values.byName(j['tipo'] as String),
    categoriaId: j['categoriaId'] as String,
    titulo: j['titulo'] as String,
    nota: j['nota'] as String? ?? '',
    fecha: DateTime.parse(j['fecha'] as String),
  );
}

const iconosMeta = <String, IconData>{
  'avion': Icons.flight_rounded,
  'auto': Icons.directions_car_rounded,
  'casa': Icons.home_rounded,
  'playa': Icons.beach_access_rounded,
  'salvavidas': Icons.health_and_safety_rounded,
  'estudios': Icons.school_rounded,
  'anillo': Icons.diamond_rounded,
  'musica': Icons.music_note_rounded,
  'celu': Icons.phone_iphone_rounded,
  'chancho': Icons.savings_rounded,
};

IconData iconoMeta(String clave) => iconosMeta[clave] ?? Icons.savings_rounded;

class Meta {
  final String id;
  final String nombre;

  /// Clave de [iconosMeta].
  final String icono;
  final int objetivo;
  final int ahorrado;
  final DateTime? fechaLimite;

  const Meta({
    required this.id,
    required this.nombre,
    required this.icono,
    required this.objetivo,
    this.ahorrado = 0,
    this.fechaLimite,
  });

  double get progreso => objetivo <= 0 ? 0 : (ahorrado / objetivo).clamp(0, 1).toDouble();
  bool get cumplida => ahorrado >= objetivo;

  /// Cuánto habría que ahorrar por semana para llegar a la fecha límite.
  int? get porSemana {
    if (fechaLimite == null || cumplida) return null;
    final dias = fechaLimite!.difference(DateTime.now()).inDays;
    final semanas = (dias / 7).ceil();
    if (semanas <= 0) return objetivo - ahorrado;
    return ((objetivo - ahorrado) / semanas).ceil();
  }

  Meta copyWith({int? ahorrado}) => Meta(
    id: id,
    nombre: nombre,
    icono: icono,
    objetivo: objetivo,
    ahorrado: ahorrado ?? this.ahorrado,
    fechaLimite: fechaLimite,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'nombre': nombre,
    'icono': icono,
    'objetivo': objetivo,
    'ahorrado': ahorrado,
    'fechaLimite': fechaLimite?.toIso8601String(),
  };

  factory Meta.fromJson(Map<String, dynamic> j) => Meta(
    id: j['id'] as String,
    nombre: j['nombre'] as String,
    icono: j['icono'] as String? ?? 'chancho',
    objetivo: j['objetivo'] as int,
    ahorrado: j['ahorrado'] as int? ?? 0,
    fechaLimite: j['fechaLimite'] == null ? null : DateTime.parse(j['fechaLimite'] as String),
  );
}

/// "$1.234.567" al estilo chileno.
String plata(int monto) {
  final neg = monto < 0;
  final s = monto.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return '${neg ? '-' : ''}\$$buf';
}

/// Versión corta y chilena: 30 lucas, 4,2 palos.
String plataCorta(int monto) {
  final a = monto.abs();
  if (a >= 1000000) {
    final v = a / 1000000;
    final txt = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1).replaceAll('.', ',');
    return '$txt ${v == 1 ? 'palo' : 'palos'}';
  }
  if (a >= 1000) {
    final v = (a / 1000).round();
    return '$v ${v == 1 ? 'luca' : 'lucas'}';
  }
  return plata(a);
}

const _meses = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

String nombreMes(DateTime d) => _meses[d.month - 1];

String fechaCorta(DateTime d) {
  final hoy = DateTime.now();
  final a = DateTime(hoy.year, hoy.month, hoy.day);
  final b = DateTime(d.year, d.month, d.day);
  final diff = a.difference(b).inDays;
  if (diff == 0) return 'Hoy';
  if (diff == 1) return 'Ayer';
  return '${d.day} de ${_meses[d.month - 1]}';
}
