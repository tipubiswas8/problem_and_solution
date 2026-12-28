// lib/features/auth/screens/splash_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/services/auth_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final AuthService _authService; // Changed: now late final

  @override
  void initState() {
    super.initState();
    // Initialize AuthService with the provider instance
    _authService = AuthService(
        Provider.of<AuthProvider>(context, listen: false)
    );
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    // Simulate loading delay (optional)
    await Future.delayed(const Duration(seconds: 2));

    final isAuthenticated = await _authService.isAuthenticated();

    if (!mounted) return;

    if (isAuthenticated) {
      // Try to load user data
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // Set loading state
      authProvider.setLoading(true);

      try {
        final user = await _authService.getCurrentUser();

        if (!mounted) return;

        if (user != null) {
          Navigator.pushReplacementNamed(context, '/dashboard');
        } else {
          // Clear auth data if user fetch failed
          authProvider.clearAuth();
          Navigator.pushReplacementNamed(context, '/login');
        }
      } catch (e) {
        print('Error loading user data: $e');
        if (mounted) {
          authProvider.clearAuth();
          Navigator.pushReplacementNamed(context, '/login');
        }
      } finally {
        if (mounted) {
          authProvider.setLoading(false);
        }
      }
    } else {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.lock_outline,
              size: 80,
              color: Colors.blue,
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
            const SizedBox(height: 24),
            Text(
              'Loading...',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}