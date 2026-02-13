import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthController extends ChangeNotifier {
  final ApiService _api = ApiService();
  final _storage = const FlutterSecureStorage();
  SocketService? _socket;

  AuthStatus _status = AuthStatus.unknown;
  Map<String, dynamic>? _user;
  String? _error;
  bool _isLoading = false;

  AuthStatus get status => _status;
  Map<String, dynamic>? get user => _user;
  String? get error => _error;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  String? get userId => _user?['_id'];
  String? get username => _user?['username'];

  AuthController() {
    _checkAuth();
  }

  void _setSocket(SocketService socket) => _socket = socket;

  Future<void> _checkAuth() async {
    final token = await _storage.read(key: 'accessToken');
    if (token == null) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    try {
      final res = await _api.getMe();
      _user = res['user'];
      _status = AuthStatus.authenticated;
    } catch (_) {
      // Try refresh
      final refreshToken = await _storage.read(key: 'refreshToken');
      if (refreshToken != null) {
        try {
          final res = await _api.refreshToken(refreshToken);
          await _storage.write(key: 'accessToken', value: res['accessToken']);
          final me = await _api.getMe();
          _user = me['user'];
          _status = AuthStatus.authenticated;
        } catch (_) {
          await _storage.deleteAll();
          _status = AuthStatus.unauthenticated;
        }
      } else {
        _status = AuthStatus.unauthenticated;
      }
    }
    notifyListeners();
  }

  Future<bool> login(String emailOrUsername, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _api.login(emailOrUsername, password);
      await _saveTokens(res);
      _user = res['user'];
      _status = AuthStatus.authenticated;
      _socket?.connect();
      notifyListeners();
      return true;
    } catch (e) {
      _error = _parseError(e);
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register(String username, String email, String password, String displayName) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _api.register({
        'username': username,
        'email': email,
        'password': password,
        'displayName': displayName,
      });
      await _saveTokens(res);
      _user = res['user'];
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _parseError(e);
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    final refreshToken = await _storage.read(key: 'refreshToken');
    if (refreshToken != null) {
      await _api.logout(refreshToken).catchError((_) {});
    }
    await _storage.deleteAll();
    _socket?.disconnect();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> updateUser(Map<String, dynamic> updates) async {
    _user = {...?_user, ...updates};
    notifyListeners();
  }

  Future<void> refreshUser() async {
    try {
      final res = await _api.getMe();
      _user = res['user'];
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _saveTokens(Map<String, dynamic> res) async {
    await _storage.write(key: 'accessToken', value: res['accessToken']);
    if (res['refreshToken'] != null) {
      await _storage.write(key: 'refreshToken', value: res['refreshToken']);
    }
  }

  String _parseError(dynamic e) {
    if (e is Exception) {
      final msg = e.toString();
      if (msg.contains('message')) {
        final start = msg.indexOf('"message":"') + 11;
        final end = msg.indexOf('"', start);
        if (start > 10 && end > start) return msg.substring(start, end);
      }
      return 'Something went wrong. Please try again.';
    }
    return e.toString();
  }
}
