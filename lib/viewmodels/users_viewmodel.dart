import 'package:flutter/foundation.dart';
import '../core/errors/app_exceptions.dart';
import '../data/models/user_model.dart';
import '../data/services/user_service.dart';
import 'view_state.dart';

/// ViewModel for the Explore (Users) screen.
class UsersViewModel extends ChangeNotifier {
  final UserService _userService;

  UsersViewModel({UserService? userService})
      : _userService = userService ?? UserService();

  ViewState _state = ViewState.idle;
  ViewState get state => _state;

  List<UserModel> _users = [];
  List<UserModel> get users => _users;

  List<UserModel> _filteredUsers = [];
  List<UserModel> get filteredUsers => _filteredUsers;

  AppException? _error;
  AppException? get error => _error;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  /// Loads all users from the API.
  Future<void> loadUsers() async {
    _setState(ViewState.loading);
    _error = null;

    try {
      _users = await _userService.getUsers();
      _filteredUsers = List.from(_users);
      _setState(ViewState.success);
    } on AppException catch (e) {
      _error = e;
      _setState(ViewState.error);
    }
  }

  /// Filters users by name or username.
  void search(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      _filteredUsers = List.from(_users);
    } else {
      final lower = query.toLowerCase();
      _filteredUsers = _users.where((u) {
        return u.name.toLowerCase().contains(lower) ||
            u.username.toLowerCase().contains(lower) ||
            u.email.toLowerCase().contains(lower);
      }).toList();
    }
    notifyListeners();
  }

  void _setState(ViewState state) {
    _state = state;
    notifyListeners();
  }
}
