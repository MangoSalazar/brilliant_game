import 'package:equatable/equatable.dart';

/// Modelo de entidad que representa a un usuario autenticado en el sistema,
/// incluyendo sus estadísticas competitivas de ELO, victorias y derrotas.
class Usuario extends Equatable {
  final String id;
  final String username;
  final int elo;
  final int partidasGanadas;
  final int partidasPerdidas;

  const Usuario({
    required this.id,
    required this.username,
    this.elo = 0,
    this.partidasGanadas = 0,
    this.partidasPerdidas = 0,
  });

  Usuario copyWith({
    String? id,
    String? username,
    int? elo,
    int? partidasGanadas,
    int? partidasPerdidas,
  }) {
    return Usuario(
      id: id ?? this.id,
      username: username ?? this.username,
      elo: elo ?? this.elo,
      partidasGanadas: partidasGanadas ?? this.partidasGanadas,
      partidasPerdidas: partidasPerdidas ?? this.partidasPerdidas,
    );
  }

  @override
  List<Object?> get props => [
        id,
        username,
        elo,
        partidasGanadas,
        partidasPerdidas,
      ];

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'elo': elo,
        'partidasGanadas': partidasGanadas,
        'partidasPerdidas': partidasPerdidas,
      };

  factory Usuario.fromJson(Map<String, dynamic> json) => Usuario(
        id: json['id'] as String,
        username: json['username'] as String,
        elo: (json['elo'] as num?)?.toInt() ?? 0,
        partidasGanadas: (json['partidasGanadas'] as num?)?.toInt() ?? 0,
        partidasPerdidas: (json['partidasPerdidas'] as num?)?.toInt() ?? 0,
      );
}
