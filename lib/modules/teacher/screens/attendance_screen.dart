import 'package:edusync/providers/teacher_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      body: Consumer<TeacherProvider>(
        builder: (context, provider, _) {
          // Implement attendance marking UI
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Select class and section to mark attendance'),
                ElevatedButton(
                  onPressed: () {
                    // Show class/section selection
                  },
                  child: const Text('Select Class'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}