import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../../core/errors/app_exceptions.dart';
import '../models/post_model.dart';

class PostService {
  final Dio _dio = DioClient().dio;

  /// Fetches all posts from the API.
  Future<List<PostModel>> getPosts() async {
    try {
      final response = await _dio.get(ApiConstants.posts);
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => PostModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw extractAppException(e);
    } catch (e) {
      throw UnknownException(details: e.toString());
    }
  }

  /// Fetches a single post by [id].
  Future<PostModel> getPostById(int id) async {
    try {
      final response = await _dio.get(ApiConstants.postById(id));
      return PostModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw extractAppException(e);
    } catch (e) {
      throw UnknownException(details: e.toString());
    }
  }

  /// Fetches all posts authored by a specific user [userId].
  Future<List<PostModel>> getPostsByUserId(int userId) async {
    try {
      final response = await _dio.get(ApiConstants.postsByUserId(userId));
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => PostModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw extractAppException(e);
    } catch (e) {
      throw UnknownException(details: e.toString());
    }
  }
}
