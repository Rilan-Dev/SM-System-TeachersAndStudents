import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/teacher_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../models/class_section.dart';

class AssignClassWidget extends StatefulWidget {
  const AssignClassWidget({super.key});

  @override
  State<AssignClassWidget> createState() => _AssignClassWidgetState();
}

class _AssignClassWidgetState extends State<AssignClassWidget> {
  ClassModel? _selectedClass;
  Section? _selectedSection;

  @override
  Widget build(BuildContext context) {
    return Consumer<TeacherProvider>(
      builder: (context, teacherProvider, _) {
        if (teacherProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (teacherProvider.error != null) {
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
                  'Error loading data',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  teacherProvider.error!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondaryColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    teacherProvider.clearError();
                    teacherProvider.loadClasses();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Instructions
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppTheme.primaryColor,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Select a class and section to assign yourself as the class teacher.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Class Selection
              Text(
                'Select Class',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<ClassModel>(
                      isExpanded: true,
                      hint: const Text('Choose a class'),
                      value: _selectedClass,
                      items: teacherProvider.classes.where((c) => c != null).map((classModel) {
                        return DropdownMenuItem<ClassModel>(
                          value: classModel,
                          child: Text(classModel.name ?? ''),
                        );
                      }).toList(),
                      onChanged: (ClassModel? newValue) {
                        setState(() {
                          _selectedClass = newValue;
                          _selectedSection = null; // Reset section selection
                        });
                        
                        if (newValue != null) {
                          teacherProvider.loadSections(newValue.id);
                        }
                      },
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Section Selection
              Text(
                'Select Section',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<Section>(
                      isExpanded: true,
                      hint: const Text('Choose a section'),
                      value: _selectedSection,
                      items: teacherProvider.sections.map((section) {
                        return DropdownMenuItem<Section>(
                          value: section,
                          child: Text(section.name),
                        );
                      }).toList(),
                      onChanged: _selectedClass == null ? null : (Section? newValue) {
                        setState(() {
                          _selectedSection = newValue;
                        });
                      },
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (_selectedClass != null && _selectedSection != null && !teacherProvider.isLoading)
                      ? () => _assignClass(context, teacherProvider)
                      : null,
                  child: teacherProvider.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('Assign Class'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _assignClass(BuildContext context, TeacherProvider teacherProvider) async {
    if (_selectedClass == null || _selectedSection == null) return;

    final success = await teacherProvider.assignClass(
      _selectedClass!.id,
      _selectedSection!.id,
    );

    if (mounted) {
      if (success) {
        // Show success dialog
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: AppTheme.successColor,
                  ),
                  const SizedBox(width: 8),
                  const Text('Success'),
                ],
              ),
              content: Text(
                'Class teacher successfully assigned to ${_selectedClass!.name} - ${_selectedSection!.name}',
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    // Reset selections
                    setState(() {
                      _selectedClass = null;
                      _selectedSection = null;
                    });
                  },
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      } else {
        // Show error snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(teacherProvider.error ?? 'Failed to assign class'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }
}
