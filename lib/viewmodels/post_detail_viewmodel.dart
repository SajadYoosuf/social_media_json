import 'package:flutter/foundation.dart';
import '../core/errors/app_exceptions.dart';
import '../data/models/post_model.dart';
import '../data/models/user_model.dart';
import '../data/models/comment_model.dart';
import '../data/services/post_service.dart';
import '../data/services/user_service.dart';
import '../data/services/comment_service.dart';
import 'view_state.dart';

/// ViewModel for the Post Detail screen.
/// Loads the post, its author, and its comments.
class PostDetailViewModel extends ChangeNotifier {
  final PostService _postService;
  final UserService _userService;
  final CommentService _commentService;

  PostDetailViewModel({
    PostService? postService,
    UserService? userService,
    CommentService? commentService,
  })  : _postService = postService ?? PostService(),
        _userService = userService ?? UserService(),
        _commentService = commentService ?? CommentService();

  ViewState _state = ViewState.idle;
  ViewState get state => _state;

  PostModel? _post;
  PostModel? get post => _post;

  UserModel? _author;
  UserModel? get author => _author;

  List<CommentModel> _comments = [];
  List<CommentModel> get comments => _comments;

  AppException? _error;
  AppException? get error => _error;

  bool _isLiked = false;
  bool get isLiked => _isLiked;

  /// Loads a post, its author, and its comments by [postId].
  /// If [cachedPost] and [cachedUser] are provided (from the feed), we skip
  /// their individual network calls.
  Future<void> load(
    int postId, {
    PostModel? cachedPost,
    UserModel? cachedUser,
  }) async {
    _setState(ViewState.loading);
    _error = null;

    try {
      if (cachedPost != null && cachedUser != null) {
        _post = cachedPost;
        _author = cachedUser;
        _comments = await _commentService.getCommentsByPostId(postId);
      } else {
        final results = await Future.wait([
          _postService.getPostById(postId),
          _commentService.getCommentsByPostId(postId),
        ]);

        _post = results[0] as PostModel;
        _comments = results[1] as List<CommentModel>;
        _author = await _userService.getUserById(_post!.userId);
      }

      _setState(ViewState.success);
    } on AppException catch (e) {
      _error = e;
      _setState(ViewState.error);
    }
  }

  /// Toggles the local like state (UI feedback only — no write API).
  void toggleLike() {
    _isLiked = !_isLiked;
    notifyListeners();
  }

  void _setState(ViewState state) {
    _state = state;
    notifyListeners();
  }
}
