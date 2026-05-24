import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../../core/errors/app_exceptions.dart';
import '../models/comment_model.dart';

class CommentService {
  final Dio _dio = DioClient().dio;

  /// Fetches all comments for a specific post [postId].
  Future<List<CommentModel>> getCommentsByPostId(int postId) async {
    try {
      final response = await _dio.get(ApiConstants.commentsByPostId(postId));
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => CommentModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw extractAppException(e);
    } catch (e) {
      throw UnknownException(details: e.toString());
    }
  }

  /// Fetches all comments (global list).
  Future<List<CommentModel>> getAllComments() async {
    try {
      final response = await _dio.get(ApiConstants.comments);
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => CommentModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw extractAppException(e);
    } catch (e) {
      throw UnknownException(details: e.toString());
    }
  }
}
