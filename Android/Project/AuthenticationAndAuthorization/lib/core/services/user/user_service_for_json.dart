
import '../../../features/auth/data/models/user_for_json_api.dart';
import '../../utils/json_utils/api_utils.dart';
import '../json_api/service_locator.dart';

class UserService {
  final _apiClient = locator.apiClient;

  /// ✅ 1. GET – Fetch user list
  Future<List<User>?> fetchUsers({int page = 1, int perPage = 10}) async {
    final response = await _apiClient.get<List<User>>(
      '/sa/users',
      queryParameters: {'page': page, 'per_page': perPage},
      fromJsonT: (data) => (data as List).map((e) => User.fromJson(e)).toList(),
    );

    if (ApiUtils.isSuccess(response)) {
      final users = ApiUtils.getData(response);
      print('✅ Fetched users: ${users?.length}');
      return users;
    } else {
      print('❌ Failed to fetch users: ${ApiUtils.getErrorMessage(response)}');
      return null;
    }
  }

  /// ✅ 2. POST – Create new user
  Future<User?> createUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final data = {
      'name': name,
      'email': email,
      'password': password,
    };

    final response = await _apiClient.post<User>(
      '/sa/users',
      data: data,
      fromJsonT: (data) => User.fromJson(data),
    );

    if (ApiUtils.isSuccess(response)) {
      final user = ApiUtils.getData(response);
      print('✅ User created: ${user?.name}');
      return user;
    } else {
      print('❌ Create failed: ${ApiUtils.getErrorMessage(response)}');
      return null;
    }
  }

  /// ✅ 3. PUT – Full update
  Future<User?> updateUser(
      int userId, {
        required String name,
        required String email,
      }) async {
    final data = {
      'name': name,
      'email': email,
    };

    final response = await _apiClient.put<User>(
      '/sa/users/$userId',
      data: data,
      fromJsonT: (data) => User.fromJson(data),
    );

    if (ApiUtils.isSuccess(response)) {
      final user = ApiUtils.getData(response);
      print('✅ User updated: ${user?.name}');
      return user;
    } else {
      print('❌ Update failed: ${ApiUtils.getErrorMessage(response)}');
      return null;
    }
  }

  /// ✅ 4. PATCH – Partial update
  Future<User?> updateUserEmail(int userId, String email) async {
    final data = {'email': email};

    final response = await _apiClient.patch<User>(
      '/sa/users/$userId',
      data: data,
      fromJsonT: (data) => User.fromJson(data),
    );

    if (ApiUtils.isSuccess(response)) {
      final user = ApiUtils.getData(response);
      print('✅ Email updated: ${user?.email}');
      return user;
    } else {
      print('❌ Patch failed: ${ApiUtils.getErrorMessage(response)}');
      return null;
    }
  }

  /// ✅ 5. DELETE – Remove record
  Future<bool> deleteUser(int userId) async {
    final response = await _apiClient.delete<Map<String, dynamic>>(
      '/sa/users/$userId',
      fromJsonT: (data) => data as Map<String, dynamic>,
    );

    if (ApiUtils.isSuccess(response)) {
      print('✅ User deleted successfully');
      return true;
    } else {
      print('❌ Delete failed: ${ApiUtils.getErrorMessage(response)}');
      return false;
    }
  }
}