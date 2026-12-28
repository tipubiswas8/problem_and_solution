// lib/features/dashboard/screens/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/utils/permission_utils.dart';
import '../../../core/services/auth_service.dart';
import '../../../router/app_router.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final AuthService _authService; // Changed: now late final
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    // Initialize AuthService with the provider instance
    _authService = AuthService(Provider.of<AuthProvider>(context, listen: false));
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (!authProvider.isAuthenticated) {
      // Set loading to true
      authProvider.setLoading(true);

      try {
        final user = await _authService.getCurrentUser();
        if (user == null && mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      } catch (e) {
        print('Error loading user data: $e');
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      } finally {
        // Set loading to false
        authProvider.setLoading(false);
        if (mounted) {
          setState(() {
            _isInitializing = false;
          });
        }
      }
    } else {
      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Logout')),
        ],
      ),
    );

    if (confirm == true) {
      await _authService.logout();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, child) {
        // Show loading indicator while initializing
        if (_isInitializing || auth.isLoading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Dashboard'),
            actions: [IconButton(icon: const Icon(Icons.logout), onPressed: _logout)],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User info
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome, ${auth.user?.name ?? 'User'}!', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 8),
                        Text('Email: ${auth.user?.email ?? ''}'),
                        if (auth.user?.organizationId != null) Text('Organization ID: ${auth.user?.organizationId}'),
                        if (auth.user?.employeeId != null) Text('Employee ID: ${auth.user?.employeeId}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Permission-based UI elements
                const Text('Available Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),

                // Button with permission check
                PermissionUtils.conditionalWidgetWithAny(
                  context: context,
                  permissions: ['add-new-user', 'user-create'],
                  builder: () => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add New User')));
                      },
                      icon: const Icon(Icons.person_add),
                      label: const Text('Add New User'),
                      style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                    ),
                  ),
                  fallback: const SizedBox.shrink(),
                ),

                // Role-based button
                if (auth.hasRole('admin'))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Admin Panel')));
                      },
                      icon: const Icon(Icons.admin_panel_settings),
                      label: const Text('Admin Panel'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                    ),
                  ),

                // // Multiple permission check example
                // if (auth.hasAnyPermission(['user-list', 'user-view']))
                //   Padding(
                //     padding: const EdgeInsets.symmetric(vertical: 8.0),
                //     child: TextButton.icon(
                //       onPressed: () {
                //         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('View Users')));
                //       },
                //       icon: const Icon(Icons.list),
                //       label: const Text('View Users'),
                //       style: TextButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                //     ),
                //   ),
                if (auth.hasPermission('user-list'))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, AppRouter.users);
                      },
                      icon: const Icon(Icons.people),
                      label: const Text('View All Users'),
                      style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
