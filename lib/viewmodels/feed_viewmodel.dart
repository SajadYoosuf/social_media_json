import 'package:flutter/foundation.dart';
import '../core/errors/app_exceptions.dart';
import '../data/models/post_model.dart';
import '../data/models/user_model.dart';
import '../data/services/post_service.dart';
import '../data/services/user_service.dart';
import 'view_state.dart';

export 'view_state.dart';

/// ViewModel for the Feed screen.
/// Loads posts and their associated users, then zips them together.
class FeedViewModel extends ChangeNotifier {
  final PostService _postService;
  final UserService _userService;

  FeedViewModel({PostService? postService, UserService? userService})
      : _postService = postService ?? PostService(),
        _userService = userService ?? UserService();

  ViewState _state = ViewState.idle;
  ViewState get state => _state;

  List<PostModel> _posts = [];
  List<PostModel> get posts => _posts;

  Map<int, UserModel> _usersById = {};
  Map<int, UserModel> get usersById => _usersById;

  AppException? _error;
  AppException? get error => _error;

  bool _isRefreshing = false;
  bool get isRefreshing => _isRefreshing;

  /// Returns the user for a given [userId], or null if not loaded.
  UserModel? userForPost(int userId) => _usersById[userId];

  /// Loads posts and users. If [isRefresh] is true, shows pull-to-refresh UI.
  Future<void> loadFeed({bool isRefresh = false}) async {
    if (isRefresh) {
      _isRefreshing = true;
      notifyListeners();
    } else {
      _setState(ViewState.loading);
    }

    _error = null;

    try {
      // Fetch posts and users in parallel
      final results = await Future.wait([
        _postService.getPosts(),
        _userService.getUsers(),
      ]);

      _posts = results[0] as List<PostModel>;
      final users = results[1] as List<UserModel>;
      _usersById = {for (final u in users) u.id: u};

      _setState(ViewState.success);
    } on AppException catch (e) {
      _error = e;
      _setState(ViewState.error);
    } finally {
      _isRefreshing = false;
    }
  }

  void _setState(ViewState state) {
    _state = state;
    notifyListeners();
  }
}
