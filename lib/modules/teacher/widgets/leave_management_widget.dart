import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../providers/teacher_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../models/leave_request.dart';

class LeaveManagementWidget extends StatefulWidget {
  const LeaveManagementWidget({super.key});

  @override
  State<LeaveManagementWidget> createState() => _LeaveManagementWidgetState();
}

class _LeaveManagementWidgetState extends State<LeaveManagementWidget>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TeacherProvider>(
      builder: (context, teacherProvider, _) {
        return Column(
          children: [
            // Tab Bar
            Container(
              color: Colors.white,
              child: TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(
                    icon: Icon(Icons.info_outline),
                    text: 'Leave Info',
                  ),
                  Tab(
                    icon: Icon(Icons.add),
                    text: 'Apply Leave',
                  ),
                ],
              ),
            ),
            
            // Tab Views
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildLeaveInfoTab(teacherProvider),
                  _buildApplyLeaveTab(teacherProvider),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLeaveInfoTab(TeacherProvider teacherProvider) {
    if (teacherProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Leave Balance Card
          if (teacherProvider.leaveBalance != null) ...[
            Text(
              'Leave Balance',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            
            _buildLeaveBalanceCard(teacherProvider.leaveBalance!),
            
            const SizedBox(height: 24),
          ],
          
          // Leave Requests History
          Text(
            'Leave Requests',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          
          if (teacherProvider.leaveRequests.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_available,
                        size: 48,
                        color: AppTheme.textSecondaryColor,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No leave requests found',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.textSecondaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            ...teacherProvider.leaveRequests.map((request) => _buildLeaveRequestCard(request)),
        ],
      ),
    );
  }

  Widget _buildLeaveBalanceCard(LeaveBalance balance) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildBalanceRow('Sick Leave', balance.sickLeaveRemaining, balance.sickLeaveTotal),
            const Divider(),
            _buildBalanceRow('Casual Leave', balance.casualLeaveRemaining, balance.casualLeaveTotal),
            const Divider(),
            _buildBalanceRow('Vacation Leave', balance.vacationLeaveRemaining, balance.vacationLeaveTotal),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceRow(String type, int remaining, int total) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              type,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            '$remaining / $total',
            style: TextStyle(
              color: remaining > 0 ? AppTheme.successColor : AppTheme.errorColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveRequestCard(LeaveRequest request) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${request.leaveType.toUpperCase()} LEAVE',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(request.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    request.status.toUpperCase(),
                    style: TextStyle(
                      color: _getStatusColor(request.status),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            Text(
              'Duration: ${request.duration.replaceAll('_', ' ').toUpperCase()}',
              style: TextStyle(
                color: AppTheme.textSecondaryColor,
                fontSize: 14,
              ),
            ),
            
            Text(
              'Dates: ${DateFormat('MMM dd, yyyy').format(request.startDate)} - ${DateFormat('MMM dd, yyyy').format(request.endDate)}',
              style: TextStyle(
                color: AppTheme.textSecondaryColor,
                fontSize: 14,
              ),
            ),
            
            Text(
              'Total Days: ${request.totalDays}',
              style: TextStyle(
                color: AppTheme.textSecondaryColor,
                fontSize: 14,
              ),
            ),
            
            const SizedBox(height: 8),
            
            Text(
              'Reason: ${request.reason}',
              style: const TextStyle(fontSize: 14),
            ),
            
            if (request.reviewComments != null) ...[
              const SizedBox(height: 8),
              Text(
                'Review Comments: ${request.reviewComments}',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textSecondaryColor,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return AppTheme.successColor;
      case 'rejected':
        return AppTheme.errorColor;
      case 'pending':
        return AppTheme.warningColor;
      default:
        return AppTheme.textSecondaryColor;
    }
  }

  Widget _buildApplyLeaveTab(TeacherProvider teacherProvider) {
    return const ApplyLeaveForm();
  }
}

class ApplyLeaveForm extends StatefulWidget {
  const ApplyLeaveForm({super.key});

  @override
  State<ApplyLeaveForm> createState() => _ApplyLeaveFormState();
}

class _ApplyLeaveFormState extends State<ApplyLeaveForm> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  
  String _selectedLeaveType = 'sick';
  String _selectedDuration = 'full_day';
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isEmergency = false;

  final List<Map<String, String>> _leaveTypes = [
    {'value': 'sick', 'label': 'Sick Leave'},
    {'value': 'casual', 'label': 'Casual Leave'},
    {'value': 'maternity', 'label': 'Maternity Leave'},
    {'value': 'paternity', 'label': 'Paternity Leave'},
    {'value': 'emergency', 'label': 'Emergency Leave'},
    {'value': 'vacation', 'label': 'Vacation Leave'},
    {'value': 'unpaid', 'label': 'Unpaid Leave'},
  ];

  final List<Map<String, String>> _durations = [
    {'value': 'half_day', 'label': 'Half Day'},
    {'value': 'full_day', 'label': 'Full Day'},
    {'value': 'multiple_days', 'label': 'Multiple Days'},
  ];

  @override
  void dispose() {
    _reasonController.dispose();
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
                // Leave Type
                Text(
                  'Leave Type',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: _selectedLeaveType,
                        items: _leaveTypes.map((type) {
                          return DropdownMenuItem<String>(
                            value: type['value'],
                            child: Text(type['label']!),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedLeaveType = newValue!;
                          });
                        },
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Duration
                Text(
                  'Duration',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: _selectedDuration,
                        items: _durations.map((duration) {
                          return DropdownMenuItem<String>(
                            value: duration['value'],
                            child: Text(duration['label']!),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedDuration = newValue!;
                          });
                        },
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Date Selection
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Start Date',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Card(
                            child: ListTile(
                              leading: const Icon(Icons.calendar_today),
                              title: Text(
                                _startDate != null
                                    ? DateFormat('MMM dd, yyyy').format(_startDate!)
                                    : 'Select Date',
                              ),
                              onTap: () => _selectStartDate(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(width: 16),
                    
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'End Date',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Card(
                            child: ListTile(
                              leading: const Icon(Icons.calendar_today),
                              title: Text(
                                _endDate != null
                                    ? DateFormat('MMM dd, yyyy').format(_endDate!)
                                    : 'Select Date',
                              ),
                              onTap: () => _selectEndDate(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Reason
                Text(
                  'Reason',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: TextFormField(
                      controller: _reasonController,
                      decoration: const InputDecoration(
                        hintText: 'Enter reason for leave...',
                        border: InputBorder.none,
                      ),
                      maxLines: 4,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a reason for leave';
                        }
                        if (value.trim().length < 10) {
                          return 'Reason must be at least 10 characters long';
                        }
                        return null;
                      },
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Emergency Checkbox
                Card(
                  child: CheckboxListTile(
                    title: const Text('Emergency Leave'),
                    subtitle: const Text('Check if this is an emergency leave request'),
                    value: _isEmergency,
                    onChanged: (bool? value) {
                      setState(() {
                        _isEmergency = value ?? false;
                      });
                    },
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Submit Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: teacherProvider.isLoading ? null : () => _submitLeaveRequest(context, teacherProvider),
                    child: teacherProvider.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Submit Leave Request'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
        // Reset end date if it's before start date
        if (_endDate != null && _endDate!.isBefore(picked)) {
          _endDate = null;
        }
      });
    }
  }

  Future<void> _selectEndDate(BuildContext context) async {
    if (_startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select start date first'),
          backgroundColor: AppTheme.warningColor,
        ),
      );
      return;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate!,
      firstDate: _startDate!,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (picked != null && picked != _endDate) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  Future<void> _submitLeaveRequest(BuildContext context, TeacherProvider teacherProvider) async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select both start and end dates'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    final success = await teacherProvider.applyLeave(
      leaveType: _selectedLeaveType,
      duration: _selectedDuration,
      startDate: _startDate!,
      endDate: _endDate!,
      reason: _reasonController.text.trim(),
      isEmergency: _isEmergency,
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
              content: const Text('Leave request submitted successfully. You will be notified once it is reviewed.'),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    // Reset form
                    _resetForm();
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
            content: Text(teacherProvider.error ?? 'Failed to submit leave request'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  void _resetForm() {
    setState(() {
      _selectedLeaveType = 'sick';
      _selectedDuration = 'full_day';
      _startDate = null;
      _endDate = null;
      _isEmergency = false;
    });
    _reasonController.clear();
  }
}
