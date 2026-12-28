// lib/examples/api_usage_examples.dart

import '../../core/services/user/user_service_for_json.dart';
import '../../features/auth/data/models/user_for_json_api.dart';

class ApiUsageExamples {
  final _userService = UserService();

  // Example 1: Successful API Response
  Future<void> example1_SuccessfulResponse() async {
    final users = await _userService.fetchUsers(page: 1, perPage: 10);

    if (users != null) {
      print('✅ Success!');
      print('Users count: ${users.length}');
      print('First user: ${users.first.name}');
    }
  }

  // Example 2: Validation Error (422)
  Future<void> example2_ValidationError() async {
    final user = await _userService.createUser(
      name: '',  // Invalid - empty name
      email: 'invalid-email',  // Invalid email format
      password: '123',  // Too short
    );

    if (user == null) {
      // This would be handled in the service, but here's how you'd check
      print('⚠️ Validation errors occurred');
    }
  }

  // Example 3: Unauthorized Error (401)
  Future<void> example3_UnauthorizedError() async {
    // This would be handled by your API client automatically
    print('❌ Error code: 401');
    print('Error message: Unauthorized');
  }

  // Example 4: Generic Error Handler - FIXED
  Future<User?> fetchUserWithErrorHandling(int id) async {
    final users = await _userService.fetchUsers();

    if (users == null) {
      // Handle error
      return null;
    }

    // FIXED: Use firstWhere with orElse returning null, but wrapped in a try-catch
    try {
      return users.firstWhere((u) => u.id == id);
    } catch (e) {
      return null; // User not found
    }
  }

  // Alternative: Using firstWhere with orElse that returns a nullable type
  Future<User?> fetchUserWithErrorHandlingAlternative(int id) async {
    final users = await _userService.fetchUsers();

    if (users == null) {
      return null;
    }

    // This works because we're returning User? (nullable)
    return users.cast<User?>().firstWhere(
          (u) => u!.id == id,
      orElse: () => null,
    );
  }

  // Example 5: Extracting Problem Details
  void example5_ProblemDetails() {
    // This is available in your API client
    print('Problem details can be extracted from error responses');
  }

  // Example 6: Validation Error Handling Pattern
  Future<void> example6_ValidationHandling() async {
    final user = await _userService.createUser(
      name: 'John',
      email: 'invalid',
      password: '123',
    );

    if (user == null) {
      // In a real implementation, you'd have access to the raw response
      // Here's how you'd check for validation errors:
      print('Validation errors occurred');
    }
  }

  // Example 7: Full Unified Handling Pattern
  Future<void> example7_UnifiedHandling() async {
    try {
      final users = await _userService.fetchUsers();

      if (users != null) {
        print('✅ Data received: ${users.length} users');
        return;
      }

      // Validation would be handled in service
      print('⚠️ Validation error occurred');

    } catch (e) {
      print('❌ General error: $e');
    }
  }
}