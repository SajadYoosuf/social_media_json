import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';
import '../errors/app_exceptions.dart';

/// Singleton Dio client with interceptors pre-configured.
class DioClient {
  DioClient._();
  static final DioClient _instance = DioClient._();
  factory DioClient() => _instance;

  late final Dio _dio = _buildDio();

  Dio get dio => _dio;

  Dio _buildDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(milliseconds: ApiConstants.connectTimeout),
        receiveTimeout: const Duration(milliseconds: ApiConstants.receiveTimeout),
        sendTimeout: const Duration(milliseconds: ApiConstants.sendTimeout),
        responseType: ResponseType.json,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([
      _LoggingInterceptor(),
      _ErrorInterceptor(),
    ]);

    return dio;
  }
}

/// Pretty-prints request/response to console.
class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugPrint('→ [${options.method}] ${options.uri}');
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugPrint('← [${response.statusCode}] ${response.requestOptions.uri}');
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint('✗ [ERROR] ${err.requestOptions.uri} — ${err.message}');
    super.onError(err, handler);
  }
}

/// Converts DioException into typed AppException.
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppException appException;

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        appException = const RequestTimeoutException();
        break;
      case DioExceptionType.connectionError:
        appException = const NetworkException();
        break;
      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        if (statusCode == 404) {
          appException = NotFoundException(details: err.message);
        } else if (statusCode != null && statusCode >= 500) {
          appException = ServerException(statusCode: statusCode, details: err.message);
        } else {
          appException = UnknownException(details: err.message);
        }
        break;
      case DioExceptionType.cancel:
        appException = UnknownException(message: 'Request cancelled.', details: err.message);
        break;
      default:
        appException = UnknownException(details: err.message);
    }

    // Attach our typed exception so callers can cast it
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        error: appException,
        type: err.type,
        response: err.response,
        message: appException.message,
      ),
    );
  }
}

/// Helper to extract typed AppException from DioException.error.
AppException extractAppException(Object e) {
  if (e is DioException && e.error is AppException) {
    return e.error as AppException;
  }
  if (e is AppException) return e;
  return const UnknownException();
}
