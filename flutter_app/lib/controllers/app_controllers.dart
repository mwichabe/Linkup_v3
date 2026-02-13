import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

// ─── Feed Controller ──────────────────────────────────────────────────────────
class FeedController extends ChangeNotifier {
  final _api = ApiService();

  List<Map<String, dynamic>> _posts = [];
  List<Map<String, dynamic>> _stories = [];
  bool _isLoading = false;
  bool _isRefreshing = false;
  bool _hasMore = true;
  int _page = 1;
  String? _error;

  List<Map<String, dynamic>> get posts => _posts;
  List<Map<String, dynamic>> get stories => _stories;
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  bool get hasMore => _hasMore;
  String? get error => _error;

  FeedController() {
    loadFeed();
    loadStories();
  }

  Future<void> loadFeed() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _api.getFeed(page: 1);
      final newPosts = List<Map<String, dynamic>>.from(res['posts'] ?? []);
      _posts = newPosts;
      _page = 1;
      _hasMore = newPosts.length == 12;
    } catch (e) {
      _error = 'Failed to load feed. Pull to refresh.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (!_hasMore || _isLoading) return;
    _page++;

    try {
      final res = await _api.getFeed(page: _page);
      final newPosts = List<Map<String, dynamic>>.from(res['posts'] ?? []);
      _posts.addAll(newPosts);
      _hasMore = newPosts.length == 12;
    } catch (_) {
      _page--;
    }
    notifyListeners();
  }

  Future<void> refresh() async {
    _isRefreshing = true;
    notifyListeners();
    await loadFeed();
    await loadStories();
    _isRefreshing = false;
    notifyListeners();
  }

  Future<void> loadStories() async {
    try {
      final res = await _api.getStories();
      _stories = List<Map<String, dynamic>>.from(res['stories'] ?? []);
      notifyListeners();
    } catch (_) {}
  }

  void toggleLike(String postId) {
    final idx = _posts.indexWhere((p) => p['_id'] == postId);
    if (idx == -1) return;
    final post = Map<String, dynamic>.from(_posts[idx]);
    final wasLiked = post['isLiked'] == true;
    post['isLiked'] = !wasLiked;
    post['likesCount'] = (post['likesCount'] ?? 0) + (wasLiked ? -1 : 1);
    _posts[idx] = post;
    notifyListeners();

    _api.toggleLike(postId).catchError((_) {
      // Revert on error
      post['isLiked'] = wasLiked;
      post['likesCount'] = (post['likesCount'] ?? 0) + (wasLiked ? 1 : -1);
      _posts[idx] = post;
      notifyListeners();
    });
  }

  void toggleSave(String postId) {
    final idx = _posts.indexWhere((p) => p['_id'] == postId);
    if (idx == -1) return;
    final post = Map<String, dynamic>.from(_posts[idx]);
    post['isSaved'] = !(post['isSaved'] == true);
    _posts[idx] = post;
    notifyListeners();

    _api.toggleSave(postId).catchError((_) {
      post['isSaved'] = !post['isSaved'];
      _posts[idx] = post;
      notifyListeners();
    });
  }
}

// ─── Reels Controller ─────────────────────────────────────────────────────────
class ReelsController extends ChangeNotifier {
  final _api = ApiService();

  List<Map<String, dynamic>> _reels = [];
  int _currentIndex = 0;
  bool _isLoading = false;
  int _page = 1;
  bool _hasMore = true;

  List<Map<String, dynamic>> get reels => _reels;
  int get currentIndex => _currentIndex;
  bool get isLoading => _isLoading;

  ReelsController() {
    _load();
  }

  Future<void> _load() async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await _api.getReels(page: 1);
      _reels = List<Map<String, dynamic>>.from(res['reels'] ?? []);
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (!_hasMore) return;
    _page++;
    try {
      final res = await _api.getReels(page: _page);
      final newReels = List<Map<String, dynamic>>.from(res['reels'] ?? []);
      _reels.addAll(newReels);
      _hasMore = newReels.length == 10;
    } catch (_) { _page--; }
    notifyListeners();
  }

  void setCurrentIndex(int idx) {
    _currentIndex = idx;
    notifyListeners();
    if (idx >= _reels.length - 2) loadMore();
  }

  void toggleLike(String id) {
    final idx = _reels.indexWhere((r) => r['_id'] == id);
    if (idx == -1) return;
    final reel = Map<String, dynamic>.from(_reels[idx]);
    final wasLiked = reel['isLiked'] == true;
    reel['isLiked'] = !wasLiked;
    reel['likesCount'] = (reel['likesCount'] ?? 0) + (wasLiked ? -1 : 1);
    _reels[idx] = reel;
    notifyListeners();
    _api.toggleLike(id).catchError((_) {});
  }

  void toggleSave(String id) {
    final idx = _reels.indexWhere((r) => r['_id'] == id);
    if (idx == -1) return;
    final reel = Map<String, dynamic>.from(_reels[idx]);
    reel['isSaved'] = !(reel['isSaved'] == true);
    _reels[idx] = reel;
    notifyListeners();
    _api.toggleSave(id).catchError((_) {});
  }
}

// ─── Notifications Controller ─────────────────────────────────────────────────
class NotificationsController extends ChangeNotifier {
  final _api = ApiService();

  List<Map<String, dynamic>> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;

  List<Map<String, dynamic>> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;

  NotificationsController() {
    _load();
  }

  Future<void> _load() async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await _api.getNotifications();
      _notifications = List<Map<String, dynamic>>.from(res['notifications'] ?? []);
      _unreadCount = res['unreadCount'] ?? 0;
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<void> refresh() => _load();

  Future<void> markAllRead() async {
    await _api.markAllNotificationsRead().catchError((_) {});
    for (var n in _notifications) n['isRead'] = true;
    _unreadCount = 0;
    notifyListeners();
  }

  void decrementUnread() {
    if (_unreadCount > 0) _unreadCount--;
    notifyListeners();
  }
}

// ─── Profile Controller ────────────────────────────────────────────────────────
class ProfileController extends ChangeNotifier {
  final _api = ApiService();

  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _posts = [];
  bool _isLoading = false;
  int _selectedTab = 0;
  String? _username;

  Map<String, dynamic>? get profile => _profile;
  List<Map<String, dynamic>> get posts => _posts;
  bool get isLoading => _isLoading;
  int get selectedTab => _selectedTab;

  Future<void> loadProfile(String username) async {
    if (_username == username && _profile != null) return;
    _username = username;
    _isLoading = true;
    notifyListeners();

    try {
      final res = await _api.getProfile(username);
      _profile = res['user'];
      await _loadPosts('post');
    } catch (_) {}

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadPosts(String type) async {
    if (_username == null) return;
    final res = await _api.getUserPosts(_username!, type: type);
    _posts = List<Map<String, dynamic>>.from(res['posts'] ?? []);
    notifyListeners();
  }

  Future<void> setTab(int tab) async {
    _selectedTab = tab;
    notifyListeners();
    final types = ['post', 'reel', 'post'];
    await _loadPosts(types[tab]);
  }

  Future<void> toggleFollow() async {
    if (_profile == null) return;
    final wasFollowing = _profile!['isFollowing'] == true;
    _profile = {..._profile!, 'isFollowing': !wasFollowing};
    notifyListeners();

    try {
      await _api.toggleFollow(_profile!['_id']);
      await loadProfile(_username!);
    } catch (_) {
      _profile = {..._profile!, 'isFollowing': wasFollowing};
      notifyListeners();
    }
  }
}

// ─── Messages Controller ──────────────────────────────────────────────────────
class MessagesController extends ChangeNotifier {
  final _api = ApiService();

  List<Map<String, dynamic>> _conversations = [];
  Map<String, List<Map<String, dynamic>>> _messages = {};
  bool _isLoading = false;
  Map<String, bool> _typing = {};

  List<Map<String, dynamic>> get conversations => _conversations;
  bool get isLoading => _isLoading;
  Map<String, bool> get typing => _typing;
  int get totalUnread => _conversations.fold(0, (sum, c) => sum + ((c['myUnreadCount'] ?? 0) as int));

  MessagesController() {
    loadConversations();
  }

  Future<void> loadConversations() async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await _api.getConversations();
      _conversations = List<Map<String, dynamic>>.from(res['conversations'] ?? []);
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  List<Map<String, dynamic>> getMessages(String convId) => _messages[convId] ?? [];

  Future<void> loadMessages(String convId) async {
    try {
      final res = await _api.getMessages(convId);
      _messages[convId] = List<Map<String, dynamic>>.from(res['messages'] ?? []);
      notifyListeners();
    } catch (_) {}
  }

  Future<Map<String, dynamic>?> sendMessage(String convId, String text) async {
    try {
      final res = await _api.sendMessage(convId, {'text': text, 'type': 'text'});
      final msg = res['message'];
      _messages[convId] ??= [];
      _messages[convId]!.add(msg);
      notifyListeners();
      return msg;
    } catch (_) {
      return null;
    }
  }

  void addIncomingMessage(String convId, Map<String, dynamic> msg) {
    _messages[convId] ??= [];
    _messages[convId]!.add(msg);

    final idx = _conversations.indexWhere((c) => c['_id'] == convId);
    if (idx != -1) {
      _conversations[idx] = {
        ..._conversations[idx],
        'lastMessage': msg,
        'myUnreadCount': (_conversations[idx]['myUnreadCount'] ?? 0) + 1,
      };
    }
    notifyListeners();
  }

  void setTyping(String convId, bool isTyping) {
    _typing[convId] = isTyping;
    notifyListeners();
  }
}

// ─── Explore Controller ────────────────────────────────────────────────────────
class ExploreController extends ChangeNotifier {
  final _api = ApiService();

  List<Map<String, dynamic>> _grid = [];
  List<Map<String, dynamic>> _searchResults = [];
  List<Map<String, dynamic>> _suggestions = [];
  List<Map<String, dynamic>> _trendingHashtags = [];
  String _query = '';
  bool _isLoading = false;
  bool _isSearching = false;

  List<Map<String, dynamic>> get grid => _grid;
  List<Map<String, dynamic>> get searchResults => _searchResults;
  List<Map<String, dynamic>> get suggestions => _suggestions;
  List<Map<String, dynamic>> get trendingHashtags => _trendingHashtags;
  String get query => _query;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;

  ExploreController() {
    _loadGrid();
    _loadSuggestions();
    _loadTrending();
  }

  Future<void> _loadGrid() async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await _api.getExplore();
      _grid = List<Map<String, dynamic>>.from(res['posts'] ?? []);
    } catch (_) {}
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadSuggestions() async {
    try {
      final res = await _api.getSuggestions();
      _suggestions = List<Map<String, dynamic>>.from(res['suggestions'] ?? []);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> _loadTrending() async {
    try {
      final res = await _api.getTrendingHashtags();
      _trendingHashtags = List<Map<String, dynamic>>.from(res['hashtags'] ?? []);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> search(String q) async {
    _query = q;
    _isSearching = q.isNotEmpty;
    notifyListeners();

    if (q.isEmpty) return;

    try {
      final res = await _api.search(q);
      final results = res['results'] as Map<String, dynamic>? ?? {};
      _searchResults = [
        ...List<Map<String, dynamic>>.from(results['users'] ?? []).map((u) => {...u, '_type': 'user'}),
        ...List<Map<String, dynamic>>.from(results['hashtags'] ?? []).map((h) => {...h, '_type': 'hashtag'}),
        ...List<Map<String, dynamic>>.from(results['posts'] ?? []).map((p) => {...p, '_type': 'post'}),
      ];
    } catch (_) {
      _searchResults = [];
    }
    notifyListeners();
  }

  void clearSearch() {
    _query = '';
    _isSearching = false;
    _searchResults = [];
    notifyListeners();
  }
}

// ─── Navigation Controller ────────────────────────────────────────────────────
class NavigationController extends ChangeNotifier {
  int _index = 0;
  int get index => _index;

  void setIndex(int i) {
    if (_index == i) return;
    _index = i;
    notifyListeners();
  }
}
