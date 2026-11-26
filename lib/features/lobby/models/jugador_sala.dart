import 'package:equatable/equatable.dart';

/// Representa a un participante dentro de una sala de espera (Lobby) o partida.
class JugadorSala extends Equatable {
  final String id;
  final String nombre;
  final bool esListo;
  final bool esHost;
  final bool abandono;
  final bool setupListo;
  final bool turnoListo;
  final int puntos;

  /// Puntos de ELO acumulados por zonas completadas durante la partida
  /// (+3 por 1.er lugar, +2 por 2.º lugar, +1 por 3.er lugar).
  final int puntosEloZonas;

  /// Variación de ELO adjudicada al finalizar la partida (positiva al ganar, negativa al perder).
  final int cambioEloPartida;

  const JugadorSala({
    required this.id,
    required this.nombre,
    this.esListo = false,
    this.esHost = false,
    this.abandono = false,
    this.setupListo = false,
    this.turnoListo = false,
    this.puntos = 0,
    this.puntosEloZonas = 0,
    this.cambioEloPartida = 0,
  });

  JugadorSala copyWith({
    String? id,
    String? nombre,
    bool? esListo,
    bool? esHost,
    bool? abandono,
    bool? setupListo,
    bool? turnoListo,
    int? puntos,
    int? puntosEloZonas,
    int? cambioEloPartida,
  }) {
    return JugadorSala(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      esListo: esListo ?? this.esListo,
      esHost: esHost ?? this.esHost,
      abandono: abandono ?? this.abandono,
      setupListo: setupListo ?? this.setupListo,
      turnoListo: turnoListo ?? this.turnoListo,
      puntos: puntos ?? this.puntos,
      puntosEloZonas: puntosEloZonas ?? this.puntosEloZonas,
      cambioEloPartida: cambioEloPartida ?? this.cambioEloPartida,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'esListo': esListo,
        'esHost': esHost,
        'abandono': abandono,
        'setupListo': setupListo,
        'turnoListo': turnoListo,
        'puntos': puntos,
        'puntosEloZonas': puntosEloZonas,
        'cambioEloPartida': cambioEloPartida,
      };

  factory JugadorSala.fromJson(Map<String, dynamic> json) {
    return JugadorSala(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      esListo: json['esListo'] as bool? ?? false,
      esHost: json['esHost'] as bool? ?? false,
      abandono: json['abandono'] as bool? ?? false,
      setupListo: json['setupListo'] as bool? ?? false,
      turnoListo: json['turnoListo'] as bool? ?? false,
      puntos: json['puntos'] as int? ?? 0,
      puntosEloZonas: (json['puntosEloZonas'] as num?)?.toInt() ?? 0,
      cambioEloPartida: (json['cambioEloPartida'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        id,
        nombre,
        esListo,
        esHost,
        abandono,
        setupListo,
        turnoListo,
        puntos,
        puntosEloZonas,
        cambioEloPartida,
      ];
}
