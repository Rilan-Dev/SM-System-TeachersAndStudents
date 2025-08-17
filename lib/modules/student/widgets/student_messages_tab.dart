import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../providers/student_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../models/message.dart';

class StudentMessagesTab extends StatelessWidget {
  const StudentMessagesTab({super.key});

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
                  'Error loading messages',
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
                    studentProvider.loadMessages();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final messages = studentProvider.messages;
        
        if (messages.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.message_outlined,
                  size: 64,
                  color: AppTheme.textSecondaryColor,
                ),
                const SizedBox(height: 16),
                Text(
                  'No Messages',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'You don\'t have any messages yet.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => studentProvider.loadMessages(),
                  child: const Text('Refresh'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => studentProvider.loadMessages(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final message = messages[index];
              return _buildMessageCard(context, message, studentProvider);
            },
          ),
        );
      },
    );
  }

  Widget _buildMessageCard(BuildContext context, Message message, StudentProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: InkWell(
        onTap: () => _showMessageDetails(context, message, provider),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Message Header
              Row(
                children: [
                  // Priority Indicator
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _getPriorityColor(message.priority),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  
                  // Subject
                  Expanded(
                    child: Text(
                      message.subject,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: message.isRead ? FontWeight.normal : FontWeight.w600,
                        color: message.isRead ? AppTheme.textSecondaryColor : AppTheme.textPrimaryColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  
                  // Unread Indicator
                  if (!message.isRead)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // Message Preview
              Text(
                message.content,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondaryColor,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 12),
              
              // Message Footer
              Row(
                children: [
                  // Sender
                  if (message.senderDetails != null)
                    Text(
                      'From: ${message.senderDetails!.fullName}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondaryColor,
                      ),
                    ),
                  
                  const Spacer(),
                  
                  // Date
                  Text(
                    message.sentAt != null 
                        ? DateFormat('MMM dd, yyyy').format(message.sentAt!)
                        : DateFormat('MMM dd, yyyy').format(message.createdAt),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondaryColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'urgent':
        return AppTheme.errorColor;
      case 'high':
        return Colors.orange;
      case 'medium':
        return AppTheme.warningColor;
      case 'low':
      default:
        return AppTheme.successColor;
    }
  }

  void _showMessageDetails(BuildContext context, Message message, StudentProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            message.subject,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Message Info
                if (message.senderDetails != null) ...[
                  Text(
                    'From: ${message.senderDetails!.fullName}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                
                Text(
                  'Date: ${message.sentAt != null ? DateFormat('MMM dd, yyyy - hh:mm a').format(message.sentAt!) : DateFormat('MMM dd, yyyy - hh:mm a').format(message.createdAt)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondaryColor,
                  ),
                ),
                
                Text(
                  'Priority: ${message.priority.toUpperCase()}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _getPriorityColor(message.priority),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                
                // Message Content
                Text(
                  message.content,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    ).then((_) {
      // Mark message as read when dialog is closed
      if (!message.isRead) {
        provider.markMessageAsRead(message.id);
      }
    });
  }
}
