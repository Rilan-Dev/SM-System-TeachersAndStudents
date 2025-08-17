import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/teacher_provider.dart';
import '../../../theme/app_theme.dart';

class SendMessageWidget extends StatefulWidget {
  const SendMessageWidget({super.key});

  @override
  State<SendMessageWidget> createState() => _SendMessageWidgetState();
}

class _SendMessageWidgetState extends State<SendMessageWidget> {
  final _messageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TeacherProvider>(
      builder: (context, teacherProvider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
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
                            'Send a message to all students in your assigned class.',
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
                
                // Message Input
                Text(
                  'Message',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: TextFormField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        hintText: 'Type your message here...',
                        border: InputBorder.none,
                      ),
                      maxLines: 8,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a message';
                        }
                        if (value.trim().length < 10) {
                          return 'Message must be at least 10 characters long';
                        }
                        return null;
                      },
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: teacherProvider.isLoading ? null : () {
                          _messageController.clear();
                        },
                        child: const Text('Clear'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: teacherProvider.isLoading ? null : () => _sendMessage(context, teacherProvider),
                        child: teacherProvider.isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Text('Send Message'),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Message Templates (Optional)
                Text(
                  'Quick Templates',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                
                _buildTemplateCard(
                  'Homework Reminder',
                  'Dear students, please remember to complete your homework assignments and submit them by the due date.',
                ),
                
                _buildTemplateCard(
                  'Class Schedule Update',
                  'There has been a change in our class schedule. Please check the updated timetable for details.',
                ),
                
                _buildTemplateCard(
                  'Exam Preparation',
                  'The upcoming exam is scheduled for next week. Please review all the topics covered in class and prepare accordingly.',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTemplateCard(String title, String content) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          content,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppTheme.textSecondaryColor,
            fontSize: 12,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          _messageController.text = content;
        },
      ),
    );
  }

  Future<void> _sendMessage(BuildContext context, TeacherProvider teacherProvider) async {
    if (!_formKey.currentState!.validate()) return;

    // For demo purposes, we'll send to a mock list of student IDs
    // In a real app, this would be fetched from the assigned class
    final List<int> studentIds = [1, 2, 3, 4, 5]; // Mock student IDs
    
    final success = await teacherProvider.sendMessage(
      studentIds,
      _messageController.text.trim(),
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
              content: const Text('Message sent successfully to all students in your class.'),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _messageController.clear();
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
            content: Text(teacherProvider.error ?? 'Failed to send message'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }
}
