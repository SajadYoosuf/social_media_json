import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../../core/errors/app_exceptions.dart';
import '../models/user_model.dart';

class UserService {
  final Dio _dio = DioClient().dio;

  /// Fetches all users from the API.
  Future<List<UserModel>> getUsers() async {
    try {
      final response = await _dio.get(ApiConstants.users);
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => UserModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw extractAppException(e);
    } catch (e) {
      throw UnknownException(details: e.toString());
    }
  }

  /// Fetches a single user by [id].
  Future<UserModel> getUserById(int id) async {
    try {
      final response = await _dio.get(ApiConstants.userById(id));
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw extractAppException(e);
    } catch (e) {
      throw UnknownException(details: e.toString());
    }
  }
}
