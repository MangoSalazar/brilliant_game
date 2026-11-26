import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../auth/bloc/auth_bloc.dart';
import '../../../auth/models/usuario.dart';

/// Sección de la página principal que muestra:
/// 1. El apartado con el puesto actual del usuario, su ELO, partidas ganadas y partidas perdidas.
/// 2. El listado completo con el Ranking de todos los jugadores (del lugar más alto hasta arriba).
class EloRankingSection extends StatefulWidget {
  final Usuario usuarioActual;
  final List<Usuario>? initialRanking;

  const EloRankingSection({
    super.key,
    required this.usuarioActual,
    this.initialRanking,
  });

  @override
  State<EloRankingSection> createState() => _EloRankingSectionState();
}

class _EloRankingSectionState extends State<EloRankingSection> {
  List<Usuario> _ranking = const [];
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialRanking != null) {
      _ranking = _ordenarRanking(widget.initialRanking!);
    } else {
      _ranking = [widget.usuarioActual];
      _cargarRanking();
    }
  }

  @override
  void didUpdateWidget(covariant EloRankingSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialRanking != null &&
        widget.initialRanking != oldWidget.initialRanking) {
      _ranking = _ordenarRanking(widget.initialRanking!);
    } else if (oldWidget.usuarioActual != widget.usuarioActual) {
      _cargarRanking();
    }
  }

  List<Usuario> _ordenarRanking(List<Usuario> origen) {
    final copia = List<Usuario>.from(origen);
    final tieneActual = copia.any(
      (u) =>
          u.id == widget.usuarioActual.id ||
          u.username.toLowerCase() ==
              widget.usuarioActual.username.toLowerCase(),
    );
    if (!tieneActual) {
      copia.add(widget.usuarioActual);
    }
    copia.sort((a, b) {
      final cmpElo = b.elo.compareTo(a.elo);
      if (cmpElo != 0) return cmpElo;
      final cmpGanadas = b.partidasGanadas.compareTo(a.partidasGanadas);
      if (cmpGanadas != 0) return cmpGanadas;
      final cmpPerdidas = a.partidasPerdidas.compareTo(b.partidasPerdidas);
      if (cmpPerdidas != 0) return cmpPerdidas;
      return a.username.toLowerCase().compareTo(b.username.toLowerCase());
    });
    return copia;
  }

  Future<void> _cargarRanking() async {
    AuthBloc? authBloc;
    try {
      authBloc = context.read<AuthBloc>();
    } catch (_) {
      authBloc = null;
    }

    if (authBloc == null) {
      if (mounted) {
        setState(() {
          _ranking = _ordenarRanking([widget.usuarioActual]);
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _cargando = true;
      });
    }

    try {
      final lista = await authBloc.authRepository.obtenerRanking();
      if (!mounted) return;
      setState(() {
        _ranking = _ordenarRanking(lista);
        _cargando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _ranking = _ordenarRanking([widget.usuarioActual]);
        _cargando = false;
      });
    }
  }

  bool _esUsuarioActual(Usuario u) {
    return u.id == widget.usuarioActual.id ||
        u.username.trim().toLowerCase() ==
            widget.usuarioActual.username.trim().toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final indiceUsuario = _ranking.indexWhere(_esUsuarioActual);
    final puestoUsuario = indiceUsuario >= 0 ? indiceUsuario + 1 : 1;
    final datosUsuario =
        indiceUsuario >= 0 ? _ranking[indiceUsuario] : widget.usuarioActual;

    return Container(
      key: const Key('elo_ranking_section'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF141728),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF2B3356),
          width: 1.3,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Encabezado general de la sección
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.4),
                  ),
                ),
                child: const FaIcon(
                  FontAwesomeIcons.rankingStar,
                  color: Color(0xFFFBBF24),
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RANKING COMPETITIVO ELO',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.9,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Clasificación general de todos los jugadores (del puesto más alto hacia abajo)',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('elo_ranking_refresh_button'),
                tooltip: 'Actualizar Ranking',
                onPressed: _cargando ? null : _cargarRanking,
                icon: FaIcon(
                  FontAwesomeIcons.arrowsRotate,
                  color: _cargando
                      ? const Color(0xFF475569)
                      : const Color(0xFF38BDF8),
                  size: 14,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 1. Apartado con el Puesto del Usuario, ELO, Partidas Ganadas y Partidas Perdidas
          Container(
            key: const Key('user_elo_standing_card'),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E1B4B), Color(0xFF0F172A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF6366F1),
                width: 1.4,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF59E0B),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'TU PUESTO: #$puestoUsuario',
                            key: const Key('user_current_rank_text'),
                            style: const TextStyle(
                              color: Color(0xFF0C0E1A),
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          datosUsuario.username,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _StatPill(
                          pillKey: const Key('user_elo_points_badge'),
                          icon: FontAwesomeIcons.bolt,
                          color: const Color(0xFFFBBF24),
                          label: '${datosUsuario.elo} ELO',
                        ),
                        _StatPill(
                          pillKey: const Key('user_wins_badge'),
                          icon: FontAwesomeIcons.trophy,
                          color: const Color(0xFF10B981),
                          label: 'Ganadas: ${datosUsuario.partidasGanadas}',
                        ),
                        _StatPill(
                          pillKey: const Key('user_losses_badge'),
                          icon: FontAwesomeIcons.circleXmark,
                          color: const Color(0xFFF43F5E),
                          label: 'Perdidas: ${datosUsuario.partidasPerdidas}',
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  '• 1.er lugar gana ELO por zonas completadas: +3 pts (1.º), +2 pts (2.º) y +1 pt (3.º).\n'
                  '• Si pierdes, restas ELO según la diferencia con el 1.er lugar: <5 pts (-5 ELO), +5 a 10 pts (-10 ELO), >10 pts (-15 ELO).',
                  style: TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 2. Listado del Ranking de todos los jugadores (del lugar más alto hasta arriba)
          const Text(
            'TOP GENERAL DE JUGADORES',
            style: TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),

          Container(
            key: const Key('elo_leaderboard_list'),
            constraints: const BoxConstraints(maxHeight: 280),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: _ranking.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final jugador = _ranking[index];
                final puesto = index + 1;
                final esActual = _esUsuarioActual(jugador);

                final Color medalColor = switch (puesto) {
                  1 => const Color(0xFFFBBF24), // Oro
                  2 => const Color(0xFFCBD5E1), // Plata
                  3 => const Color(0xFFD97706), // Bronce
                  _ => const Color(0xFF64748B),
                };

                return Container(
                  key: Key('elo_ranking_row_${jugador.username}'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: esActual
                        ? const Color(0xFF1E293B)
                        : const Color(0xFF0C0E1A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: esActual
                          ? const Color(0xFF38BDF8)
                          : (puesto == 1
                              ? const Color(0xFFF59E0B).withValues(alpha: 0.45)
                              : const Color(0xFF1E293B)),
                      width: esActual ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      // Posición (#1 arriba del todo)
                      Container(
                        width: 36,
                        height: 30,
                        decoration: BoxDecoration(
                          color: medalColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: medalColor.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '#$puesto',
                            style: TextStyle(
                              color: medalColor,
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Nombre del jugador
                      Expanded(
                        child: Row(
                          children: [
                            if (puesto <= 3) ...[
                              FaIcon(
                                puesto == 1
                                    ? FontAwesomeIcons.crown
                                    : FontAwesomeIcons.medal,
                                color: medalColor,
                                size: 12,
                              ),
                              const SizedBox(width: 6),
                            ],
                            Flexible(
                              child: Text(
                                esActual
                                    ? '${jugador.username} (TÚ)'
                                    : jugador.username,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: esActual
                                      ? const Color(0xFF38BDF8)
                                      : Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Partidas Ganadas y Perdidas
                      Text(
                        '${jugador.partidasGanadas}G / ${jugador.partidasPerdidas}P',
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Puntos de ELO
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141728),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFFF59E0B)
                                .withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          '${jugador.elo} ELO',
                          style: const TextStyle(
                            color: Color(0xFFFBBF24),
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final Key? pillKey;
  final FaIconData icon;
  final Color color;
  final String label;

  const _StatPill({
    this.pillKey,
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: pillKey,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FaIcon(icon, color: color, size: 11),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
