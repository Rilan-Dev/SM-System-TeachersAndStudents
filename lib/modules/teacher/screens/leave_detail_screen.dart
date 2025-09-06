import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:edusync/providers/leave_provider.dart';
import 'package:edusync/theme/app_theme.dart';
import 'package:intl/intl.dart';

class LeaveDetailScreen extends StatefulWidget {
  final int leaveId;
  final Map<String, dynamic>? initialData;

  const LeaveDetailScreen({
    super.key,
    required this.leaveId,
    this.initialData,
  });

  @override
  State<LeaveDetailScreen> createState() => _LeaveDetailScreenState();
}

class _LeaveDetailScreenState extends State<LeaveDetailScreen> {
  late Map<String, dynamic> _leaveData;
  bool _isLoading = false;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _leaveData = widget.initialData ?? {};
    if (_leaveData.isEmpty) {
      _fetchLeaveDetails();
    }
  }

  Future<void> _fetchLeaveDetails() async {
    setState(() => _isLoading = true);
    try {
      final leaveProvider = Provider.of<LeaveProvider>(context, listen: false);
      final leave = leaveProvider.leaveRequests.firstWhere(
            (l) => l['id'] == widget.leaveId,
        orElse: () => {},
      );
      setState(() => _leaveData = leave);
    } catch (e) {
      _showErrorSnackbar('Failed to load leave details: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteLeave() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: const Text('Are you sure you want to delete this leave request? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete',
                style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isDeleting = true);
      try {
        await Provider.of<LeaveProvider>(context, listen: false)
            .deleteLeaveRequest(widget.leaveId);
        if (mounted) Navigator.pop(context);
      } catch (e) {
        _showErrorSnackbar('Failed to delete leave: $e');
      } finally {
        setState(() => _isDeleting = false);
      }
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_leaveData.isEmpty) {
      return Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: AppTheme.textPrimary),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: AppTheme.textSecondary),
              const SizedBox(height: 16),
              Text(
                'Leave details not found',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchLeaveDetails,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final status = _leaveData['status']?.toString().toLowerCase() ?? 'pending';
    final isPending = status == 'pending';

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Leave Details',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          if (isPending)
            IconButton(
              icon: _isDeleting
                  ? const CircularProgressIndicator()
                  : const Icon(Icons.delete_outline),
              onPressed: _isDeleting ? null : _deleteLeave,
              tooltip: 'Delete Leave',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            // Status Card
            _buildStatusCard(context, status),
            const SizedBox(height: 24),

            // Leave Summary Card
            _buildSummaryCard(context),
            const SizedBox(height: 24),

            // Reason Card
            _buildReasonCard(context),
            const SizedBox(height: 24),

            // Timeline Card
            _buildTimelineCard(context),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, String status) {
    final statusConfig = _getStatusConfig(status);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: statusConfig.color.withOpacity(0.2),
          width: 1,
        ),
      ),
      color: statusConfig.color.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: statusConfig.color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                statusConfig.icon,
                color: statusConfig.color,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Leave Status',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    statusConfig.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: statusConfig.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_leaveData['review_comments'] != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Comments: ${_leaveData['review_comments']}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: AppTheme.dividerColor,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Leave Summary',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              context,
              icon: Icons.work_outline,
              label: 'Type',
              value: _leaveData['leave_type']?.toString().toUpperCase() ?? 'N/A',
            ),
            _buildDetailRow(
              context,
              icon: Icons.timelapse_outlined,
              label: 'Duration',
              value: _leaveData['duration']?.toString().replaceAll('_', ' ').toUpperCase() ?? 'N/A',
            ),
            _buildDetailRow(
              context,
              icon: Icons.calendar_today_outlined,
              label: 'Start Date',
              value: _formatDate(_leaveData['start_date']),
            ),
            _buildDetailRow(
              context,
              icon: Icons.calendar_today_outlined,
              label: 'End Date',
              value: _formatDate(_leaveData['end_date']),
            ),
            _buildDetailRow(
              context,
              icon: Icons.calculate_outlined,
              label: 'Total Days',
              value: '${_leaveData['total_days'] ?? 0}',
            ),
            if (_leaveData['is_emergency'] == true)
              _buildDetailRow(
                context,
                icon: Icons.warning_amber_outlined,
                label: 'Emergency',
                value: 'Yes',
                valueColor: AppTheme.errorColor,
              ),
            if (_leaveData['substitute_teacher_details'] != null)
              _buildDetailRow(
                context,
                icon: Icons.person_outline,
                label: 'Substitute Teacher',
                value: _leaveData['substitute_teacher_details']['full_name'] ?? 'N/A',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildReasonCard(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: AppTheme.dividerColor,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reason for Leave',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _leaveData['reason']?.toString() ?? 'No reason provided',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineCard(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: AppTheme.dividerColor,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Timeline',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildTimelineItem(
              context,
              icon: Icons.timer_outlined,
              title: 'Applied On',
              subtitle: _formatDateTime(_leaveData['applied_date']),
              isFirst: true,
            ),
            if (_leaveData['reviewed_date'] != null)
              _buildTimelineItem(
                context,
                icon: Icons.verified_outlined,
                title: 'Reviewed On',
                subtitle: _formatDateTime(_leaveData['reviewed_date']),
                isLast: true,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
      BuildContext context, {
        required IconData icon,
        required String label,
        required String value,
        Color? valueColor,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppTheme.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: valueColor ?? AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        bool isFirst = false,
        bool isLast = false,
      }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            if (!isFirst) Container(
              width: 2,
              height: 16,
              color: AppTheme.dividerColor,
            ),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 16,
                color: AppTheme.primaryColor,
              ),
            ),
            if (!isLast) Container(
              width: 2,
              height: 16,
              color: AppTheme.dividerColor,
            ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(String? date) {
    if (date == null) return 'N/A';
    return DateFormat('MMM dd, yyyy').format(DateTime.parse(date));
  }

  String _formatDateTime(String? dateTime) {
    if (dateTime == null) return 'N/A';
    return DateFormat('MMM dd, yyyy - hh:mm a').format(DateTime.parse(dateTime));
  }

  _StatusConfig _getStatusConfig(String status) {
    switch (status) {
      case 'approved':
        return _StatusConfig(
          title: 'Approved',
          icon: Icons.check_circle_outline,
          color: AppTheme.successColor,
        );
      case 'rejected':
        return _StatusConfig(
          title: 'Rejected',
          icon: Icons.cancel_outlined,
          color: AppTheme.errorColor,
        );
      case 'cancelled':
        return _StatusConfig(
          title: 'Cancelled',
          icon: Icons.block_outlined,
          color: Colors.grey,
        );
      default:
        return _StatusConfig(
          title: 'Pending',
          icon: Icons.access_time_outlined,
          color: AppTheme.warningColor,
        );
    }
  }
}

class _StatusConfig {
  final String title;
  final IconData icon;
  final Color color;

  _StatusConfig({
    required this.title,
    required this.icon,
    required this.color,
  });
}