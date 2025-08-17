import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/student_provider.dart';
import '../../../theme/app_theme.dart';

class StudentProfileTab extends StatelessWidget {
  const StudentProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<StudentProvider>(
      builder: (context, studentProvider, _) {
        if (studentProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (studentProvider.error != null) {
          print('Error studentProvider : ${studentProvider.error}');
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: AppTheme.errorColor,
                ),
                const SizedBox(height: 16),
                Text(
                  'Error loading profile',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  studentProvider.error!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondaryColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    studentProvider.clearError();
                    studentProvider.loadProfile();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final profile = studentProvider.profile;
        if (profile == null) {
          return const Center(
            child: Text('No profile data available'),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Header
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: AppTheme.primaryColor,
                        child: Text(
                          profile.fullName.isNotEmpty 
                              ? profile.fullName[0].toUpperCase()
                              : 'S',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.fullName,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Roll No: ${profile.rollNumber}',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.textSecondaryColor,
                              ),
                            ),
                            Text(
                              'Class: ${profile.className ?? 'N/A'} - ${profile.sectionName ?? 'N/A'}',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.textSecondaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Personal Information
              _buildInfoSection(
                context,
                'Personal Information',
                [
                  _buildInfoRow('Full Name', profile.fullName),
                  _buildInfoRow('Roll Number', profile.rollNumber),
                  _buildInfoRow('Phone Number', profile.phoneNumber ?? 'Not provided'),
                  _buildInfoRow('Username', profile.userDetails.username),
                  _buildInfoRow('Email', profile.userDetails.email.isEmpty ? 'Not provided' : profile.userDetails.email),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Academic Information
              _buildInfoSection(
                context,
                'Academic Information',
                [
                  _buildInfoRow('Class', profile.className ?? 'N/A'),
                  _buildInfoRow('Section', profile.sectionName ?? 'N/A'),
                  _buildInfoRow('Academic Year', '2024-25'), // This could be dynamic
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Parent Information
              _buildInfoSection(
                context,
                'Parent Information',
                [
                  _buildInfoRow('Father\'s Name', profile.fatherName),
                  _buildInfoRow('Father\'s Phone', profile.fatherPhone),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Contact Admin Notice
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.orange.shade700,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Contact school admin for any updates to your profile information.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.orange.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoSection(BuildContext context, String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondaryColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textPrimaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
