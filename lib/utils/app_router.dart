import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

import '../providers/auth_provider.dart';
import '../modules/auth/screens/login_screen.dart';
import '../modules/student/screens/student_home_screen.dart';
import '../modules/teacher/screens/teacher_dashboard_screen.dart';

class AppRouter {
  static GoRouter router(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/login',
      redirect: (context, state) {
        final isLoggedIn = authProvider.isLoggedIn;
        final isLoading = authProvider.isLoading;
        final userRole = authProvider.userRole;
        
        // Show loading screen while checking auth
        if (isLoading) return null;
        
        // If not logged in, redirect to login
        if (!isLoggedIn) {
          return '/login';
        }
        
        // If logged in but on login page, redirect to appropriate home
        if (state.matchedLocation == '/login') {
          if (userRole == 'student') {
            return '/student';
          } else if (userRole == 'teacher') {
            return '/teacher';
          }
        }
        
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/student',
          builder: (context, state) => const StudentHomeScreen(),
        ),
        GoRoute(
          path: '/teacher',
          builder: (context, state) => const TeacherDashboardScreen(),
        ),
      ],
    );
  }
}
