import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInService {
  static final GoogleSignInService _instance = GoogleSignInService._internal();
  factory GoogleSignInService() => _instance;
  GoogleSignInService._internal();

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'https://www.googleapis.com/auth/userinfo.profile',
    ],
  );

  GoogleSignInAccount? _currentUser;
  GoogleSignInAccount? get currentUser => _currentUser;

  /// Initialize Google Sign-In
  Future<void> initialize() async {
    await _googleSignIn.signInSilently();
    _googleSignIn.onCurrentUserChanged.listen((account) {
      _currentUser = account;
    });
  }

  /// Sign in with Google
  Future<GoogleSignInAccount?> signIn() async {
    try {
      final account = await _googleSignIn.signIn();
      _currentUser = account;
      return account;
    } catch (error) {
      print('Google Sign-In Error: $error');
      return null;
    }
  }

  /// Sign out from Google
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    _currentUser = null;
  }

  /// Get authentication headers
  Future<Map<String, String>> getAuthHeaders() async {
    if (_currentUser == null) return {};

    final authentication = await _currentUser!.authentication;
    return {
      'Authorization': 'Bearer ${authentication.idToken ?? ""}',
      'X-Google-Id': _currentUser!.id,
    };
  }

  /// Convert Google account to user data for API
  Map<String, dynamic> toUserData() {
    if (_currentUser == null) return {};

    return {
      'googleId': _currentUser!.id,
      'email': _currentUser!.email,
      'displayName':
          _currentUser!.displayName ?? _currentUser!.email.split('@')[0],
      'username': _currentUser!.email.split('@')[0],
      'avatar': _currentUser!.photoUrl,
      'provider': 'google',
    };
  }
}
