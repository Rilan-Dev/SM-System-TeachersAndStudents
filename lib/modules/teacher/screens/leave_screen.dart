import 'package:edusync/modules/teacher/screens/leave_detail_screen.dart';
import 'package:edusync/modules/teacher/widgets/create_leave_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:edusync/providers/leave_provider.dart';
import 'package:edusync/theme/app_theme.dart';

class LeaveListScreen extends StatefulWidget {
  const LeaveListScreen({super.key});

  @override
  State<LeaveListScreen> createState() => _LeaveListScreenState();
}

class _LeaveListScreenState extends State<LeaveListScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch data when the screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LeaveProvider>().fetchLeaveData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Leave Requests'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<LeaveProvider>().fetchLeaveData(),
          ),
        ],
      ),
      body: Consumer<LeaveProvider>(
        builder: (context, provider, _) {
          debugPrint('Leave requests: ${provider.leaveRequests}');
          debugPrint('Loading: ${provider.isLoading}');
          debugPrint('Error: ${provider.error}');
          if (provider.isLoading && provider.leaveRequests.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${provider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: provider.fetchLeaveData,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (provider.leaveRequests.isEmpty) {
            return const Center(child: Text('No leave requests found'));
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchLeaveData(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.leaveRequests.length,
              itemBuilder: (context, index) {
                final leave = provider.leaveRequests[index];
                return _buildLeaveCard(context, leave);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateLeaveScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildLeaveCard(BuildContext context, dynamic leave) {
    final status = leave['status']?.toString().toLowerCase() ?? 'pending';
    Color statusColor;
    IconData statusIcon;

    switch (status) {
      case 'approved':
        statusColor = AppTheme.successColor;
        statusIcon = Icons.check_circle_outline;
      case 'rejected':
        statusColor = AppTheme.errorColor;
        statusIcon = Icons.cancel_outlined;
      case 'cancelled':
        statusColor = Colors.grey;
        statusIcon = Icons.block_outlined;
      default:
        statusColor = AppTheme.warningColor;
        statusIcon = Icons.access_time_outlined;
    }

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LeaveDetailScreen(leaveId: leave['id'] ?? ''),
        ),
      ),
      child: Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    leave['leave_type']?.toString().toUpperCase() ?? 'LEAVE',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textSecondary,
                        ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: statusColor.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 16, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          status.toUpperCase(),
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                leave['reason']?.toString() ?? 'No reason provided',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildDateChip(
                    context,
                    Icons.calendar_today_outlined,
                    'Start',
                    leave['start_date'],
                  ),
                  const SizedBox(width: 8),
                  _buildDateChip(
                    context,
                    Icons.calendar_today_outlined,
                    'End',
                    leave['end_date'],
                  ),
                  const Spacer(),
                  Text(
                    '${leave['total_days'] ?? 0} ${leave['total_days'] == 1 ? 'day' : 'days'}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              if (leave['is_emergency'] == true) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.warning_amber_outlined, size: 16, color: AppTheme.errorColor),
                    const SizedBox(width: 4),
                    Text(
                      'EMERGENCY LEAVE',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppTheme.errorColor,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateChip(BuildContext context, IconData icon, String label, String? date) {
    if (date == null) return const SizedBox();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.textSecondary),
          const SizedBox(width: 4),
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          Text(
            date.split('T').first,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}

class _LeaveBalanceCard extends StatelessWidget {
  final Map<String, dynamic> balance;

  const _LeaveBalanceCard({required this.balance});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Leave Balance',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _LeaveBalanceItem(
                  type: 'Sick',
                  remaining: balance['sick_leave_remaining']?.toString() ?? '0',
                  total: balance['sick_leave_total']?.toString() ?? '0',
                  color: AppTheme.warningColor,
                ),
                _LeaveBalanceItem(
                  type: 'Casual',
                  remaining: balance['casual_leave_remaining']?.toString() ?? '0',
                  total: balance['casual_leave_total']?.toString() ?? '0',
                  color: AppTheme.accentColor,
                ),
                _LeaveBalanceItem(
                  type: 'Vacation',
                  remaining: balance['vacation_leave_remaining']?.toString() ?? '0',
                  total: balance['vacation_leave_total']?.toString() ?? '0',
                  color: AppTheme.primaryColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LeaveBalanceItem extends StatelessWidget {
  final String type;
  final String remaining;
  final String total;
  final Color color;

  const _LeaveBalanceItem({
    required this.type,
    required this.remaining,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            remaining,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          type,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Text(
          'of $total',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _LeaveRequestCard extends StatelessWidget {
  final dynamic leave;
  final VoidCallback onTap;

  const _LeaveRequestCard({
    required this.leave,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final status = leave['status']?.toString().toLowerCase() ?? 'pending';
    Color statusColor;
    IconData statusIcon;

    switch (status) {
      case 'approved':
        statusColor = AppTheme.successColor;
        statusIcon = Icons.check_circle_outline;
      case 'rejected':
        statusColor = AppTheme.errorColor;
        statusIcon = Icons.cancel_outlined;
      case 'cancelled':
        statusColor = Colors.grey;
        statusIcon = Icons.block_outlined;
      default:
        statusColor = AppTheme.warningColor;
        statusIcon = Icons.access_time_outlined;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    leave['leave_type']?.toString().toUpperCase() ?? 'LEAVE',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textSecondary,
                        ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: statusColor.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          statusIcon,
                          size: 16,
                          color: statusColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          status.toUpperCase(),
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                leave['reason']?.toString() ?? 'No reason provided',
                style: Theme.of(context).textTheme.bodyLarge,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _DateChip(
                    icon: Icons.calendar_today_outlined,
                    label: 'Start',
                    date: leave['start_date'],
                  ),
                  const SizedBox(width: 8),
                  _DateChip(
                    icon: Icons.calendar_today_outlined,
                    label: 'End',
                    date: leave['end_date'],
                  ),
                  const Spacer(),
                  Text(
                    '${leave['total_days'] ?? 0} ${leave['total_days'] == 1 ? 'day' : 'days'}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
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
}

class _DateChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? date;

  const _DateChip({
    required this.icon,
    required this.label,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    if (date == null) return const SizedBox();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: AppTheme.textSecondary,
          ),
          const SizedBox(width: 4),
          Text(
            '$label: ',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          Text(
            date!.split('T').first,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}
