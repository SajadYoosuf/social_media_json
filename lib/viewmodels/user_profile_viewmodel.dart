import 'package:flutter/foundation.dart';
import '../core/errors/app_exceptions.dart';
import '../data/models/user_model.dart';
import '../data/models/post_model.dart';
import '../data/services/user_service.dart';
import '../data/services/post_service.dart';
import 'view_state.dart';

/// ViewModel for the User Profile screen.
class UserProfileViewModel extends ChangeNotifier {
  final UserService _userService;
  final PostService _postService;

  UserProfileViewModel({UserService? userService, PostService? postService})
      : _userService = userService ?? UserService(),
        _postService = postService ?? PostService();

  ViewState _state = ViewState.idle;
  ViewState get state => _state;

  UserModel? _user;
  UserModel? get user => _user;

  List<PostModel> _posts = [];
  List<PostModel> get posts => _posts;

  AppException? _error;
  AppException? get error => _error;

  /// Loads user info and their posts. If [cachedUser] is provided, skips
  /// the user network call.
  Future<void> load(int userId, {UserModel? cachedUser}) async {
    _setState(ViewState.loading);
    _error = null;

    try {
      if (cachedUser != null) {
        _user = cachedUser;
        _posts = await _postService.getPostsByUserId(userId);
      } else {
        final results = await Future.wait([
          _userService.getUserById(userId),
          _postService.getPostsByUserId(userId),
        ]);
        _user = results[0] as UserModel;
        _posts = results[1] as List<PostModel>;
      }
      _setState(ViewState.success);
    } on AppException catch (e) {
      _error = e;
      _setState(ViewState.error);
    }
  }

  void _setState(ViewState state) {
    _state = state;
    notifyListeners();
  }
}
