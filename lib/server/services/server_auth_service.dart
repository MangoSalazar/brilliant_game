import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../../constantes.dart';
import '../../features/auth/models/usuario.dart';
import '../../features/auth/repositories/auth_repository.dart';

/// Resultado de una operación exitosa de autenticación en el servidor.
class ServerAuthResult {
  final Usuario usuario;
  final String token;

  const ServerAuthResult({
    required this.usuario,
    required this.token,
  });

  Map<String, dynamic> toJson() => {
        'token': token,
        'usuario': usuario.toJson(),
      };
}

/// Servicio de autenticación del servidor (SRP: gestión de cuentas, hashes y tokens).
class ServerAuthService {
  static const String _secretSalt = 'brilliant_game_salt_2026';

  /// Almacén de usuarios: username normalizado -> hash de contraseña.
  final Map<String, String> _passwordHashes = {};

  /// Almacén de entidades Usuario por username normalizado.
  final Map<String, Usuario> _usersByNormalizedName = {};

  /// Mapa de tokens activos -> Usuario.
  final Map<String, Usuario> _activeTokens = {};

  /// Conjunto de IDs de usuario que tienen una sesión activa actualmente.
  final Set<String> _activeUserIds = {};

  ServerAuthService() {
    // Precargar cuentas de prueba para facilitar pruebas multijugador inmediatas
    _seedUser('mango', 'mango123');
    _seedUser('mango2', 'mango123');
    _seedUser('jugador1', 'Password123');
    _seedUser('jugador2', 'Password123');
    _seedUser('admin', 'admin123');
  }

  void _seedUser(String username, String password) {
    final normalized = username.toLowerCase();
    _passwordHashes[normalized] = _hashPassword(normalized, password);
    _usersByNormalizedName[normalized] = Usuario(
      id: 'usr_${normalized.hashCode.abs()}',
      username: username,
    );
  }

  String _hashPassword(String normalizedUsername, String password) {
    final bytes = utf8.encode('$normalizedUsername:$password:$_secretSalt');
    return sha256.convert(bytes).toString();
  }

  String _generateToken(Usuario usuario) {
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    final raw = '${usuario.id}:${usuario.username}:$timestamp:$_secretSalt';
    final signature = sha256.convert(utf8.encode(raw)).toString();
    final payload = base64Url.encode(utf8.encode('${usuario.id}:${usuario.username}'));
    return '$payload.$signature';
  }

  /// Registra un nuevo usuario en el servidor validando formato y unicidad.
  ServerAuthResult register({
    required String username,
    required String password,
  }) {
    final cleanUser = username.trim();
    final normalizedUser = cleanUser.toLowerCase();

    if (cleanUser.length < 3 || cleanUser.length > 15) {
      throw const AuthException(
        'El nombre de usuario debe tener entre 3 y 15 caracteres.',
      );
    }

    final validUsernameRegex = RegExp(r'^[a-zA-Z0-9_]+$');
    if (!validUsernameRegex.hasMatch(cleanUser)) {
      throw const AuthException(
        'El usuario solo puede contener letras, números y guión bajo.',
      );
    }

    if (password.length < 6) {
      throw const AuthException(
        'La contraseña debe tener al menos 6 caracteres.',
      );
    }

    if (_passwordHashes.containsKey(normalizedUser)) {
      throw const AuthException(
        'El nombre de usuario ya está registrado. Elige otro.',
      );
    }

    final usuario = Usuario(
      id: 'usr_${normalizedUser.hashCode.abs()}',
      username: cleanUser,
    );

    _passwordHashes[normalizedUser] = _hashPassword(normalizedUser, password);
    _usersByNormalizedName[normalizedUser] = usuario;

    final token = _generateToken(usuario);
    _activeTokens[token] = usuario;
    _activeUserIds.add(usuario.id);

    return ServerAuthResult(usuario: usuario, token: token);
  }

  /// Autentica un usuario existente y genera un token de sesión.
  /// Rechaza el inicio de sesión si la cuenta ya se encuentra activa.
  ServerAuthResult login({
    required String username,
    required String password,
  }) {
    final cleanUser = username.trim();
    final normalizedUser = cleanUser.toLowerCase();

    if (!_passwordHashes.containsKey(normalizedUser)) {
      throw const AuthException(ConstantesJuego.errorCredencialesInvalidas);
    }

    final expectedHash = _passwordHashes[normalizedUser];
    final providedHash = _hashPassword(normalizedUser, password);

    if (expectedHash != providedHash) {
      throw const AuthException(ConstantesJuego.errorCredencialesInvalidas);
    }

    final usuario = _usersByNormalizedName[normalizedUser]!;

    if (_activeUserIds.contains(usuario.id)) {
      throw const AuthException(ConstantesJuego.errorSesionYaActiva);
    }

    final token = _generateToken(usuario);
    _activeTokens[token] = usuario;
    _activeUserIds.add(usuario.id);

    return ServerAuthResult(usuario: usuario, token: token);
  }

  /// Verifica si un usuario ya tiene una sesión activa en el servidor.
  bool isUserActive(String userId) => _activeUserIds.contains(userId);

  /// Cierra la sesión activa de un usuario por token, userId o username,
  /// liberando la cuenta para futuros inicios de sesión.
  void logout({
    String? token,
    String? userId,
    String? username,
  }) {
    if (token != null && token.isNotEmpty) {
      final cleanToken = token.startsWith('Bearer ')
          ? token.substring(7).trim()
          : token.trim();
      final user = _activeTokens.remove(cleanToken);
      if (user != null) {
        _activeUserIds.remove(user.id);
      }
    }

    if (userId != null && userId.isNotEmpty) {
      _activeUserIds.remove(userId);
      _activeTokens.removeWhere((_, u) => u.id == userId);
    }

    if (username != null && username.isNotEmpty) {
      final normalized = username.trim().toLowerCase();
      final user = _usersByNormalizedName[normalized];
      if (user != null) {
        _activeUserIds.remove(user.id);
        _activeTokens.removeWhere((_, u) => u.id == user.id);
      }
    }
  }

  /// Verifica un token de sesión y retorna el [Usuario] asociado, o `null` si es inválido.
  Usuario? verifyToken(String? token) {
    if (token == null || token.isEmpty) return null;
    final cleanToken =
        token.startsWith('Bearer ') ? token.substring(7).trim() : token.trim();
    final tokenUser = _activeTokens[cleanToken];
    if (tokenUser == null) return null;
    final latest =
        _usersByNormalizedName[tokenUser.username.trim().toLowerCase()];
    return latest ?? tokenUser;
  }

  /// Registra el resultado de una partida finalizada para un jugador,
  /// actualizando su puntuación de ELO y su contador de partidas ganadas o perdidas.
  Usuario registrarResultadoPartida({
    required String userId,
    required String username,
    required int deltaElo,
    required bool gano,
  }) {
    String? targetKey;
    for (final entry in _usersByNormalizedName.entries) {
      if (entry.value.id == userId ||
          entry.key == username.trim().toLowerCase()) {
        targetKey = entry.key;
        break;
      }
    }

    final normalizedKey = targetKey ?? username.trim().toLowerCase();
    final actual = _usersByNormalizedName[normalizedKey] ??
        Usuario(
          id: userId,
          username: username.trim().isEmpty ? userId : username.trim(),
        );

    final actualizado = actual.copyWith(
      elo: actual.elo + deltaElo,
      partidasGanadas: actual.partidasGanadas + (gano ? 1 : 0),
      partidasPerdidas: actual.partidasPerdidas + (gano ? 0 : 1),
    );

    _usersByNormalizedName[normalizedKey] = actualizado;

    // Actualizar también cualquier token activo asociado a este usuario
    for (final tokenEntry in _activeTokens.entries.toList()) {
      if (tokenEntry.value.id == actualizado.id ||
          tokenEntry.value.username.toLowerCase() == normalizedKey) {
        _activeTokens[tokenEntry.key] = actualizado;
      }
    }

    return actualizado;
  }

  /// Obtiene el listado completo de jugadores ordenado por Ranking de ELO
  /// (del lugar más alto hasta arriba).
  List<Usuario> obtenerRanking() {
    final lista = List<Usuario>.from(_usersByNormalizedName.values);
    lista.sort((a, b) {
      final cmpElo = b.elo.compareTo(a.elo);
      if (cmpElo != 0) return cmpElo;
      final cmpGanadas = b.partidasGanadas.compareTo(a.partidasGanadas);
      if (cmpGanadas != 0) return cmpGanadas;
      final cmpPerdidas = a.partidasPerdidas.compareTo(b.partidasPerdidas);
      if (cmpPerdidas != 0) return cmpPerdidas;
      return a.username.toLowerCase().compareTo(b.username.toLowerCase());
    });
    return lista;
  }
}
