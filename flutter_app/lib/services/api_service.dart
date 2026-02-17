import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  static const String _baseUrl = 'https://linkupv3-backend.onrender.com/api';
  // static const String _baseUrl = 'http://localhost:5000/api'; // iOS simulator
  // static const String _baseUrl = 'https://api.linkup.app/api'; // Production

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;
  final _storage = const FlutterSecureStorage();

  void init() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(minutes: 5),
      headers: {'Content-Type': 'application/json'},
    ));

    _dio.interceptors.addAll([
      _AuthInterceptor(_dio, _storage),
      LogInterceptor(
        requestBody: false,
        responseBody: false,
        logPrint: (o) {},
      ),
    ]);
  }

  // ─── Auth ──────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> register(Map<String, dynamic> data) =>
      _post('/auth/register', data);

  Future<Map<String, dynamic>> login(String emailOrUsername, String password) =>
      _post('/auth/login',
          {'emailOrUsername': emailOrUsername, 'password': password});

  Future<Map<String, dynamic>> googleAuth(String idToken) =>
      _post('/auth/google', {'idToken': idToken});

  Future<Map<String, dynamic>> refreshToken(String token) =>
      _post('/auth/refresh', {'refreshToken': token});

  Future<void> logout(String refreshToken) =>
      _post('/auth/logout', {'refreshToken': refreshToken});

  Future<Map<String, dynamic>> getMe() => _get('/auth/me');

  Future<Map<String, dynamic>> updateProfile(FormData data) =>
      _putFormData('/auth/profile', data);

  Future<Map<String, dynamic>> forgotPassword(String email) =>
      _post('/auth/forgot-password', {'email': email});

  Future<Map<String, dynamic>> sendOTP(String email) =>
      _post('/auth/send-otp', {'email': email});

  Future<Map<String, dynamic>> verifyOTP(String email, String otp) =>
      _post('/auth/verify-otp', {'email': email, 'otp': otp});

  Future<Map<String, dynamic>> resetPasswordWithOTP(
          String email, String otp, String newPassword) =>
      _post('/auth/reset-password-otp', {
        'email': email,
        'otp': otp,
        'newPassword': newPassword,
      });

  // ─── Posts ──────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getFeed({int page = 1}) =>
      _get('/posts/feed', {'page': page});

  Future<Map<String, dynamic>> getExplore({int page = 1, String? category}) =>
      _get('/posts/explore',
          {'page': page, if (category != null) 'category': category});

  Future<Map<String, dynamic>> getPostReels({int page = 1}) =>
      _get('/posts/reels', {'page': page});

  Future<Map<String, dynamic>> getStories() => _get('/posts/stories');

  Future<Map<String, dynamic>> createPost(FormData formData) =>
      _postFormData('/posts', formData);

  Future<Map<String, dynamic>> getPost(String id) => _get('/posts/$id');

  Future<Map<String, dynamic>> toggleLike(String id) =>
      _post('/posts/$id/like', {});

  Future<Map<String, dynamic>> toggleSave(String id) =>
      _post('/posts/$id/save', {});

  Future<Map<String, dynamic>> getComments(String id, {int page = 1}) =>
      _get('/posts/$id/comments', {'page': page});

  Future<Map<String, dynamic>> addComment(String id, String text,
          {String? parentId}) =>
      _post('/posts/$id/comments',
          {'text': text, if (parentId != null) 'parentCommentId': parentId});

  Future<Map<String, dynamic>> getAICaption(String postId) =>
      _post('/posts/$postId/ai-caption', {});

  Future<Map<String, dynamic>> getAIHashtags(String caption,
          {String? imageUrl}) =>
      _post('/posts/ai-hashtags', {
        'caption': caption,
        if (imageUrl != null) 'imageUrl': imageUrl,
      });

  Future<Map<String, dynamic>> getTrending() => _get('/posts/trending');

  // ─── Users ──────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getProfile(String username) =>
      _get('/users/$username');

  Future<Map<String, dynamic>> getUserPosts(String username,
          {int page = 1, String type = 'post'}) =>
      _get('/users/$username/posts', {'page': page, 'type': type});

  Future<Map<String, dynamic>> toggleFollow(String userId) =>
      _post('/users/$userId/follow', {});

  Future<Map<String, dynamic>> searchUsers(String q) =>
      _get('/users/search', {'q': q});

  Future<Map<String, dynamic>> getSuggestions() => _get('/users/suggestions');

  Future<Map<String, dynamic>> getFollowers(String username, {int page = 1}) =>
      _get('/users/$username/followers', {'page': page});

  Future<Map<String, dynamic>> getFollowing(String username, {int page = 1}) =>
      _get('/users/$username/following', {'page': page});

  Future<Map<String, dynamic>> blockUser(String userId) =>
      _post('/users/$userId/block', {});

  // ─── Messages ───────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getConversations() => _get('/conversations');

  Future<Map<String, dynamic>> getOrCreateConversation(String participantId) =>
      _post('/conversations', {'participantId': participantId});

  Future<Map<String, dynamic>> getMessages(String convId, {int page = 1}) =>
      _get('/conversations/$convId/messages', {'page': page});

  Future<Map<String, dynamic>> sendMessage(
          String convId, Map<String, dynamic> data) =>
      _post('/conversations/$convId/messages', data);

  Future<Map<String, dynamic>> getAISuggestions(String convId) =>
      _get('/conversations/$convId/ai-suggestions');

  Future<void> deleteMessage(String id, {String deleteFor = 'me'}) =>
      _delete('/messages/$id', {'deleteFor': deleteFor});

  // ─── Notifications ───────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getNotifications({int page = 1}) =>
      _get('/notifications', {'page': page});

  Future<Map<String, dynamic>> getUnreadCount() => _get('/notifications/count');

  Future<void> markAllNotificationsRead() =>
      _put('/notifications/mark-read', {});

  // ─── Search ─────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> search(String q, {String type = 'all'}) =>
      _get('/search', {'q': q, 'type': type});

  Future<Map<String, dynamic>> getTrendingHashtags() =>
      _get('/search/trending');

  Future<Map<String, dynamic>> getHashtagPosts(String tag, {int page = 1}) =>
      _get('/search/hashtag/$tag', {'page': page});

  // ─── Reels ───────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> createReel(FormData formData) =>
      _postFormData('/reels', formData);

  Future<Map<String, dynamic>> getReels({int page = 1}) =>
      _get('/reels', {'page': page});

  Future<Map<String, dynamic>> getReel(String id) => _get('/reels/$id');

  Future<Map<String, dynamic>> toggleReelLike(String id) =>
      _post('/reels/$id/like', {});

  // ─── Stories ─────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> createStory(FormData formData) =>
      _postFormData('/stories', formData);

  Future<Map<String, dynamic>> getAllStories() => _get('/stories');

  Future<Map<String, dynamic>> getUserStories(String username) =>
      _get('/stories/user/$username');

  Future<Map<String, dynamic>> viewStory(String id) =>
      _post('/stories/$id/view', {});

  // ─── Live Streams ─────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> startLiveStream(Map<String, dynamic> data) =>
      _post('/live/start', data);

  Future<Map<String, dynamic>> endLiveStream(String streamId) =>
      _post('/live/end', {'streamId': streamId});

  Future<Map<String, dynamic>> getLiveStreams() => _get('/live');

  Future<Map<String, dynamic>> joinLiveStream(String streamId) =>
      _post('/live/join', {'streamId': streamId});

  // ─── HTTP helpers ──────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> _get(String path,
      [Map<String, dynamic>? params]) async {
    final res = await _dio.get(path, queryParameters: params);
    return res.data;
  }

  Future<Map<String, dynamic>> _post(
      String path, Map<String, dynamic> data) async {
    final res = await _dio.post(path, data: data);
    return res.data;
  }

  Future<Map<String, dynamic>> _postFormData(String path, FormData data) async {
    debugPrint('FormData to $path');
    debugPrint('FormData fields: ${data.fields}');
    debugPrint(
        'FormData files: ${data.files.map((f) => f.key + ':' + f.value.filename!)}');
    final res = await _dio.post(path, data: data);
    return res.data;
  }

  Future<Map<String, dynamic>> _put(
      String path, Map<String, dynamic> data) async {
    final res = await _dio.put(path, data: data);
    return res.data;
  }

  Future<Map<String, dynamic>> _putFormData(String path, FormData data) async {
    final res = await _dio.put(path, data: data);
    return res.data;
  }

  Future<void> _delete(String path, [Map<String, dynamic>? params]) async {
    await _dio.delete(path, queryParameters: params);
  }
}

// ─── Auth Interceptor ─────────────────────────────────────────────────────────
class _AuthInterceptor extends Interceptor {
  final Dio _dio;
  final FlutterSecureStorage _storage;
  bool _isRefreshing = false;

  _AuthInterceptor(this._dio, this._storage);

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.read(key: 'accessToken');
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 &&
        err.response?.data?['code'] == 'TOKEN_EXPIRED' &&
        !_isRefreshing) {
      _isRefreshing = true;
      try {
        final refreshToken = await _storage.read(key: 'refreshToken');
        if (refreshToken == null) throw Exception('No refresh token');

        final res = await _dio
            .post('/auth/refresh', data: {'refreshToken': refreshToken});
        final newToken = res.data['accessToken'];
        await _storage.write(key: 'accessToken', value: newToken);

        // Retry original request
        err.requestOptions.headers['Authorization'] = 'Bearer $newToken';
        final retryRes = await _dio.fetch(err.requestOptions);
        handler.resolve(retryRes);
      } catch (e) {
        await _storage.deleteAll();
        handler.reject(err);
      } finally {
        _isRefreshing = false;
      }
    } else {
      handler.next(err);
    }
  }
}
