/// Constantes globales y configuraciones para Brilliant Game.
abstract final class ConstantesJuego {
  // ==========================================
  // Reglas Generales y Condiciones de Victoria
  // ==========================================
  /// Puntuación mínima requerida para ganar en partidas de 2 jugadores (o menos).
  static const int puntosParaGanar2Jugadores = 26;

  /// Puntuación mínima requerida para ganar en partidas de 3 jugadores.
  static const int puntosParaGanar3Jugadores = 24;

  /// Puntuación mínima requerida para ganar en partidas de 4 jugadores.
  static const int puntosParaGanar4Jugadores = 22;

  /// Puntuación mínima requerida para ganar en partidas de 5 o más jugadores.
  static const int puntosParaGanar5OMasJugadores = 20;

  /// Puntuación mínima por defecto (para partidas estándar de 2 jugadores).
  static const int puntosParaGanar = puntosParaGanar2Jugadores;

  /// Devuelve los puntos necesarios para alcanzar la victoria según la [cantidadJugadores]:
  /// - 5 o más personas: 20 puntos
  /// - 4 personas: 22 puntos
  /// - 3 personas: 24 puntos
  /// - 2 personas (o menos): 26 puntos
  static int puntosParaGanarSegunJugadores(int cantidadJugadores) {
    if (cantidadJugadores >= 5) {
      return puntosParaGanar5OMasJugadores;
    }
    if (cantidadJugadores == 4) {
      return puntosParaGanar4Jugadores;
    }
    if (cantidadJugadores == 3) {
      return puntosParaGanar3Jugadores;
    }
    return puntosParaGanar2Jugadores;
  }

  // ==========================================
  // Sistema de ELO y Ranking Competitivo
  // ==========================================
  /// Puntos de ELO iniciales para toda cuenta de usuario.
  static const int eloInicial = 0;

  /// Puntos de ELO sumados al ganador por cada zona completada en 1.er lugar.
  static const int eloZonaPrimerLugar = 3;

  /// Puntos de ELO sumados al ganador por cada zona completada en 2.º lugar.
  static const int eloZonaSegundoLugar = 2;

  /// Puntos de ELO sumados al ganador por cada zona completada en 3.er lugar.
  static const int eloZonaTercerLugar = 1;

  /// Puntos de ELO que pierde un jugador cuando el ganador le saca menos de 5 puntos de diferencia.
  static const int eloPerdidaDiferenciaMenor5 = 5;

  /// Puntos de ELO que pierde un jugador cuando el ganador le saca entre 5 y 10 puntos de diferencia.
  static const int eloPerdidaDiferenciaMas5 = 10;

  /// Puntos de ELO que pierde un jugador cuando el ganador le saca más de 10 puntos de diferencia.
  static const int eloPerdidaDiferenciaMayor10 = 15;

  /// Devuelve los puntos de ELO acumulados por completar una zona en el [lugar] indicado (1, 2 o 3).
  static int eloPorLugarDeZona(int lugar) {
    if (lugar == 1) return eloZonaPrimerLugar;
    if (lugar == 2) return eloZonaSegundoLugar;
    if (lugar == 3) return eloZonaTercerLugar;
    return 0;
  }

  /// Calcula cuántos puntos de ELO pierde un jugador que no ganó la partida,
  /// según la [diferenciaPuntos] respecto al primer lugar (`puntosGanador - puntosJugador`):
  /// - Más de 10 puntos de diferencia (> 10): pierde 15 puntos.
  /// - Diferencia de +5 puntos (entre 5 y 10 inclusive): pierde 10 puntos.
  /// - Menos de 5 puntos de diferencia (< 5): pierde 5 puntos.
  static int calcularPerdidaEloPorDiferencia(int diferenciaPuntos) {
    if (diferenciaPuntos > 10) {
      return eloPerdidaDiferenciaMayor10;
    }
    if (diferenciaPuntos >= 5) {
      return eloPerdidaDiferenciaMas5;
    }
    return eloPerdidaDiferenciaMenor5;
  }

  /// Cantidad de dados lanzados por turno.
  static const int cantidadDados = 2;

  /// Valor mínimo obtenido en un dado.
  static const int valorDadoMinimo = 1;

  /// Valor máximo obtenido en un dado.
  static const int valorDadoMaximo = 6;

  /// Cantidad de números que cada jugador debe ingresar durante la fase de preparación.
  static const int cantidadValoresIniciales = 6;

  /// Total de mapas predefinidos disponibles para jugar.
  static const int totalMapas = 4;

  // ==========================================
  // Parámetros de Salas y Multijugador
  // ==========================================
  /// Cantidad máxima de jugadores permitidos por sala.
  static const int maxJugadoresPorSala = 6;

  /// Longitud exacta en dígitos del código de acceso a la sala.
  static const int longitudCodigoSala = 5;

  /// Puerto por defecto donde escucha el servidor Shelf.
  static const int puertoServidorPorDefecto = 8080;

  /// URL base HTTP por defecto del servidor para autenticación REST.
  static const String urlServidorPorDefecto = 'http://localhost:8080';

  /// URL WebSocket por defecto del servidor para salas y partidas en tiempo real.
  static const String wsServidorPorDefecto = 'ws://localhost:8080/ws';

  // ==========================================
  // Acciones y Eventos del Protocolo WebSocket
  // ==========================================
  static const String wsAccionCrearSala = 'create_room';
  static const String wsAccionUnirseSala = 'join_room';
  static const String wsAccionSeleccionarMapa = 'select_map';
  static const String wsAccionAlternarListo = 'toggle_ready';
  static const String wsAccionExpulsarJugador = 'kick_player';
  static const String wsAccionIniciarPartida = 'start_game';
  static const String wsAccionCompletarSetup = 'setup_completed';
  static const String wsAccionCompletarRegion = 'region_completed';
  static const String wsAccionCompletarTurno = 'turn_completed';
  static const String wsAccionPasarTurno = 'pass_turn';
  static const String wsAccionSalirSala = 'leave_room';
  static const String wsAccionPing = 'ping';

  static const String wsEventoSalaCreada = 'room_created';
  static const String wsEventoSalaActualizada = 'room_updated';
  static const String wsEventoJugadorExpulsado = 'player_kicked';
  static const String wsEventoPartidaIniciada = 'game_started';
  static const String wsEventoDadosLanzados = 'dice_rolled';
  static const String wsEventoPuntuacionesActualizadas = 'scores_updated';
  static const String wsEventoPartidaFinalizada = 'game_over';
  static const String wsEventoError = 'error';
  static const String wsEventoPong = 'pong';

  // ==========================================
  // Dimensiones del Tablero
  // ==========================================
  static const int anchoTableroPorDefecto = 7;
  static const int altoTableroPorDefecto = 7;

  // ==========================================
  // Puntuaciones por Región y Posición (1.º, 2.º y 3.er lugar)
  // ==========================================
  /// Puntuación para Rojo, Amarillo, Morado, Azul y Gris.
  static const Map<int, int> puntuacionesEstandar = {
    1: 8,
    2: 6,
    3: 4,
  };

  /// Puntuación para ambas variantes de la región Naranja (1-3 y 4-6).
  static const Map<int, int> puntuacionesNaranja = {
    1: 6,
    2: 4,
    3: 3,
  };

  /// Puntuación para la región Verde.
  static const Map<int, int> puntuacionesVerde = {
    1: 4,
    2: 3,
    3: 2,
  };

  /// Devuelve el mapa de puntuaciones (1.º, 2.º y 3.er lugar) para un identificador de color.
  static Map<int, int> tablaPuntuacionesPorColorId(String colorId) {
    final normalizado = colorId.trim().toLowerCase();
    if (normalizado == 'verde') {
      return puntuacionesVerde;
    }
    if (normalizado.startsWith('naranja')) {
      return puntuacionesNaranja;
    }
    return puntuacionesEstandar;
  }

  /// Devuelve los puntos otorgados para un [colorId] en el [lugar] indicado (1, 2 o 3).
  static int puntosPorColorYLugar(String colorId, int lugar) {
    return tablaPuntuacionesPorColorId(colorId)[lugar] ?? 0;
  }

  // ==========================================
  // Textos Descriptivos de las Regiones
  // ==========================================
  static const String descRegionRoja = 'Todos los números deben de ser distintos';
  static const String descRegionAmarilla = 'Todos los números deben de ser distintos (casillas dispersas)';
  static const String descRegionMorada = 'Todos los números deben ser idénticos';
  static const String descRegionAzul = 'Máximo dos números diferentes por zona';
  static const String descRegionVerde = 'Se puede colocar cualquier número';
  static const String descRegionGris = 'Todos los números deben ser idénticos';
  static const String descRegionNaranjaAlto = 'Solo se permiten números del 4 al 6';
  static const String descRegionNaranjaBajo = 'Solo se permiten números del 1 al 3';

  // ==========================================
  // Textos de Validación y Mensajes de Error
  // ==========================================
  static const String errorEligeAncla = 'Elige primero un dado como ancla.';
  static String errorCasillaInvalida(int valor) => 'No puedes colocar el $valor en esa casilla.';
  static const String errorRangoDado = 'El valor debe estar entre 1 y 6.';
  static const String errorValoresInicialesDuplicados = 'Los 6 valores iniciales deben ser todos distintos entre sí.';
  static const String errorCasillaNoPertenece = 'La casilla no pertenece a esta región';
  static const String errorReglasRegion = 'Valor no válido para las reglas de esta región';
  static const String errorFormaRegion = 'Las casillas de esta región deben estar conectadas, excepto si es amarilla';
  static const String errorCasillaSuperpuesta = 'La casilla ya pertenece a otra región';
  static const String errorCoordenadasFuera = 'Coordenadas fuera del tablero';
  static const String errorSalaLlena = 'La sala ya alcanzó su capacidad máxima de 6 jugadores.';
  static const String errorSalaNoExiste = 'No se encontró ninguna sala con ese código.';
  static const String errorPartidaYaIniciada = 'No puedes unirte porque la partida ya ha comenzado.';
  static const String errorCodigoInvalido = 'El código de sala debe tener exactamente 5 dígitos.';
  static const String errorJugadoresNoListos = 'No todos los jugadores están listos para iniciar la partida.';
  static const String errorSoloHostInicia = 'Solo el Game Master puede iniciar la partida.';
  static const String errorSoloHostExpulsa = 'Solo el Game Master puede expulsar a otros jugadores.';
  static const String errorCredencialesInvalidas = 'Usuario o contraseña incorrectos.';
  static const String errorSesionYaActiva =
      'Esta cuenta ya tiene una sesión activa en otro dispositivo o ventana.';

  // ==========================================
  // Textos de Estado del Juego
  // ==========================================
  static const String msgPartidaTerminada = '¡Partida terminada! Un jugador ha alcanzado la victoria.';
  static const String msgTurnoPasado = 'Turno pasado.';
  static const String msgJugadorExpulsado = 'Has sido expulsado de la sala.';
  static const String errorConexionPerdida =
      'Se perdió la conexión con el servidor. Has vuelto al menú principal.';

  static String msgJugadorDesconectado(String nombre) =>
      '$nombre perdió la conexión y salió de la sala.';

  static String msgJugadorSalio(String nombre) =>
      '$nombre abandonó la sala.';

  static String msgCambioGameMasterPorSalida(
    String hostAnterior,
    String nuevoHost, {
    bool porDesconexion = false,
  }) =>
      porDesconexion
          ? 'El Game Master $hostAnterior perdió la conexión. $nuevoHost es ahora el nuevo Game Master.'
          : 'El Game Master $hostAnterior abandonó la sala. $nuevoHost es ahora el nuevo Game Master.';
}
