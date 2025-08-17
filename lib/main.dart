import 'package:edusync/providers/message_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'services/auth_service.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';
import 'providers/auth_provider.dart';
import 'providers/student_provider.dart';
import 'providers/teacher_provider.dart';
import 'theme/app_theme.dart';
import 'utils/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  final storageService = StorageService();
  await storageService.init();

  final apiService = ApiService();
  final authService = AuthService(apiService, storageService);

  runApp(EduSyncApp(
    authService: authService,
    apiService: apiService,
    storageService: storageService,
  ));
}

class EduSyncApp extends StatelessWidget {
  final AuthService authService;
  final ApiService apiService;
  final StorageService storageService;

  const EduSyncApp({
    super.key,
    required this.authService,
    required this.apiService,
    required this.storageService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authService),
        ),
        ChangeNotifierProvider(
          create: (_) => StudentProvider(apiService),
        ),
        ChangeNotifierProvider(
          create: (_) => TeacherProvider(apiService),
        ),
        ChangeNotifierProvider(create: (_) => MessageProvider(apiService)),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return MaterialApp.router(
            title: 'EduSync',
            theme: AppTheme.lightTheme,
            routerConfig: AppRouter.router(authProvider),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
