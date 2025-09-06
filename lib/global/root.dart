import 'package:edusync/global/dio_client.dart';
import 'package:edusync/providers/auth_provider.dart';
import 'package:edusync/providers/leave_provider.dart';
import 'package:edusync/providers/message_provider.dart';
import 'package:edusync/providers/student_provider.dart';
import 'package:edusync/providers/teacher_provider.dart';
import 'package:edusync/services/storage_service.dart';
import 'package:edusync/theme/app_theme.dart';
import 'package:edusync/utils/app_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RootApp extends StatefulWidget {
  const RootApp({super.key});

  @override
  _RootAppState createState() => _RootAppState();
}

class _RootAppState extends State<RootApp> {
  late final DioClient _dioClient;
  late final AuthProvider _authProvider;
  late final StorageService _storageService;

  @override
  void initState() {
    super.initState();
    _dioClient = DioClient();
    _storageService = StorageService();
    _authProvider = AuthProvider(_dioClient, _storageService);

    // Kick off async initialization separately
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    await _storageService.init();
    await _authProvider.initializeAuth(); // optional if you want auto-login
    setState(() {}); // rebuild once storage/auth are ready
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authProvider),
        ChangeNotifierProvider(create: (_) => StudentProvider(_dioClient)),
        ChangeNotifierProvider(create: (_) => TeacherProvider(_dioClient)),
        ChangeNotifierProvider(create: (_) => MessageProvider(_dioClient)),
        ChangeNotifierProvider(create: (_) => LeaveProvider(_dioClient)),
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
