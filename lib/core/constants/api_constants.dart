// API Constants for JSONPlaceholder
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  // Posts
  static const String posts = '/posts';
  static String postById(int id) => '/posts/$id';
  static String commentsByPostId(int id) => '/posts/$id/comments';

  // Users
  static const String users = '/users';
  static String userById(int id) => '/users/$id';
  static String postsByUserId(int id) => '/users/$id/posts';

  // Comments
  static const String comments = '/comments';

  // Timeouts
  static const int connectTimeout = 10000; // ms
  static const int receiveTimeout = 10000; // ms
  static const int sendTimeout = 10000; // ms
}
