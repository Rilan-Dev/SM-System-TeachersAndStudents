import 'package:edusync/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:edusync/providers/leave_provider.dart';
import 'package:edusync/theme/app_theme.dart';
import 'package:intl/intl.dart';

class CreateLeaveScreen extends StatefulWidget {
  const CreateLeaveScreen({super.key});

  @override
  State<CreateLeaveScreen> createState() => _CreateLeaveScreenState();
}

class _CreateLeaveScreenState extends State<CreateLeaveScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  final _commentsController = TextEditingController();

  String? _leaveType;
  String? _duration;
  DateTime? _startDate;
  DateTime? _endDate;
  int? _substituteTeacherId;
  bool _isEmergency = false;
  int _totalDays = 1; // Initialize with 1 day as default

  @override
  void dispose() {
    _reasonController.dispose();
    _commentsController.dispose();
    super.dispose();
  }


// Modify your _submitForm method
  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_leaveType == null || _duration == null || _startDate == null) return;

    // Calculate total days
    final totalDays = _calculateTotalDays();

    final leaveData = {
      'leave_type': _leaveType,
      'duration': _duration,
      'start_date': _startDate!.toIso8601String().split('T').first,
      'end_date': _endDate?.toIso8601String().split('T').first ??
          _startDate!.toIso8601String().split('T').first,
      'total_days': totalDays,
      'teacher': Provider.of<AuthProvider>(context, listen: false).currentUser?.id,
      'reason': _reasonController.text,
      'is_emergency': _isEmergency,
      if (_substituteTeacherId != null) 'substitute_teacher': _substituteTeacherId,
      if (_commentsController.text.isNotEmpty) 'review_comments': _commentsController.text,
    };

    try {
      await Provider.of<LeaveProvider>(context, listen: false).createLeaveRequest(leaveData);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create leave request: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final initialDate = isStartDate ? DateTime.now() : _startDate ?? DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null) {
      setState(() {
        if (isStartDate) {
          _startDate = pickedDate;
          if (_endDate == null || _endDate!.isBefore(pickedDate)) {
            _endDate = pickedDate;
          }
        } else {
          _endDate = pickedDate;
        }
        // Update total days whenever dates change
        _totalDays = _calculateTotalDays();
      });
    }
  }

// Add this helper method to calculate days
  int _calculateTotalDays() {
    if (_startDate == null || _endDate == null) return 1;
    return _endDate!.difference(_startDate!).inDays + 1;
  }

  @override
  Widget build(BuildContext context) {
    final leaveProvider = Provider.of<LeaveProvider>(context);
    final substituteTeachers = leaveProvider.substituteTeachers;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Leave Request'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: leaveProvider.isSubmitting ? null : _submitForm,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Leave Type
              Text(
                'Leave Type',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _LeaveTypeChip(
                    label: 'Sick',
                    selected: _leaveType == 'sick',
                    onSelected: (selected) {
                      setState(() {
                        _leaveType = selected ? 'sick' : null;
                      });
                    },
                  ),
                  _LeaveTypeChip(
                    label: 'Casual',
                    selected: _leaveType == 'casual',
                    onSelected: (selected) {
                      setState(() {
                        _leaveType = selected ? 'casual' : null;
                      });
                    },
                  ),
                  _LeaveTypeChip(
                    label: 'Vacation',
                    selected: _leaveType == 'vacation',
                    onSelected: (selected) {
                      setState(() {
                        _leaveType = selected ? 'vacation' : null;
                      });
                    },
                  ),
                  _LeaveTypeChip(
                    label: 'Emergency',
                    selected: _leaveType == 'emergency',
                    onSelected: (selected) {
                      setState(() {
                        _leaveType = selected ? 'emergency' : null;
                        if (selected) _isEmergency = true;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Duration
              Text(
                'Duration',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _DurationChip(
                    label: 'Full Day',
                    selected: _duration == 'full_day',
                    onSelected: (selected) {
                      setState(() {
                        _duration = selected ? 'full_day' : null;
                        if (selected && _startDate != null) {
                          _endDate = _startDate;
                        }
                      });
                    },
                  ),
                  _DurationChip(
                    label: 'Half Day',
                    selected: _duration == 'half_day',
                    onSelected: (selected) {
                      setState(() {
                        _duration = selected ? 'half_day' : null;
                        if (selected && _startDate != null) {
                          _endDate = _startDate;
                        }
                      });
                    },
                  ),
                  _DurationChip(
                    label: 'Multiple Days',
                    selected: _duration == 'multiple_days',
                    onSelected: (selected) {
                      setState(() {
                        _duration = selected ? 'multiple_days' : null;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Dates
              Row(
                children: [
                  Expanded(
                    child: _DateInputField(
                      label: 'Start Date',
                      date: _startDate,
                      onTap: () => _selectDate(context, true),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _DateInputField(
                      label: 'End Date',
                      date: _endDate,
                      enabled: _duration == 'multiple_days',
                      onTap: () => _selectDate(context, false),
                    ),
                  ),
                ],
              ),
              // After your date selection fields
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Leave Days',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      '$_totalDays ${_totalDays == 1 ? 'day' : 'days'}',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _totalDays < 1
                            ? AppTheme.errorColor
                            : (_duration == 'multiple_days' && _totalDays < 2)
                            ? AppTheme.warningColor
                            : AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              const SizedBox(height: 24),

              // Emergency Toggle
              SwitchListTile(
                title: const Text('Emergency Leave'),
                subtitle: const Text('Check if this is an emergency leave request'),
                value: _isEmergency,
                onChanged: (value) => setState(() => _isEmergency = value),
                activeColor: AppTheme.errorColor,
              ),
              const SizedBox(height: 16),

              // Substitute Teacher
              if (substituteTeachers.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Substitute Teacher',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      value: _substituteTeacherId,
                      decoration: InputDecoration(
                        hintText: 'Select substitute teacher',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      items: substituteTeachers.map((teacher) {
                        return DropdownMenuItem<int>(
                          value: teacher['id'],
                          child: Text(teacher['full_name'] ?? 'Unknown'),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => _substituteTeacherId = value),
                      validator: (value) {
                        if (_duration == 'multiple_days' && value == null) {
                          return 'Please select a substitute teacher';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),

              // Reason
              TextFormField(
                controller: _reasonController,
                decoration: InputDecoration(
                  labelText: 'Reason',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a reason for leave';
                  }
                  // Add the days validation here
                  if (_duration == 'multiple_days' && _totalDays < 2) {
                    return 'Multiple days leave must be at least 2 days';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Comments
              TextFormField(
                controller: _commentsController,
                decoration: InputDecoration(
                  labelText: 'Additional Comments (Optional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: leaveProvider.isSubmitting ? null : _submitForm,
                  child: leaveProvider.isSubmitting
                      ? const CircularProgressIndicator()
                      : const Text('Submit Leave Request'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LeaveTypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  const _LeaveTypeChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      selectedColor: AppTheme.primaryColor.withOpacity(0.2),
      checkmarkColor: AppTheme.primaryColor,
      labelStyle: TextStyle(
        color: selected ? AppTheme.primaryColor : AppTheme.textSecondary,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: selected ? AppTheme.primaryColor : Colors.grey.shade300,
        ),
      ),
    );
  }
}

class _DurationChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  const _DurationChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      selectedColor: AppTheme.accentColor.withOpacity(0.2),
      checkmarkColor: AppTheme.accentColor,
      labelStyle: TextStyle(
        color: selected ? AppTheme.accentColor : AppTheme.textSecondary,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: selected ? AppTheme.accentColor : Colors.grey.shade300,
        ),
      ),
    );
  }
}

class _DateInputField extends StatelessWidget {
  final String label;
  final DateTime? date;
  final bool enabled;
  final VoidCallback onTap;

  const _DateInputField({
    required this.label,
    required this.date,
    this.enabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          suffixIcon: const Icon(Icons.calendar_today_outlined),
          enabled: enabled,
        ),
        child: Text(
          date != null
              ? DateFormat('MMM dd, yyyy').format(date!)
              : 'Select date',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}