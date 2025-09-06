import 'package:edusync/providers/message_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MessageFormScreen extends StatefulWidget {
  final Map<String, dynamic>? message;
  const MessageFormScreen({super.key, this.message});

  @override
  State<MessageFormScreen> createState() => _MessageFormScreenState();
}

class _MessageFormScreenState extends State<MessageFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _contentController = TextEditingController();
  String _priority = "medium";

  final List<String> _priorities = ["low", "medium", "high", "urgent"];
  final List<String> _templates = [
    "Homework Reminder",
    "Parent Meeting Update",
    "Exam Schedule Notice",
    "General Announcement"
  ];

  @override
  void initState() {
    super.initState();
    if (widget.message != null) {
      _subjectController.text = widget.message!['subject'] ?? "";
      _contentController.text = widget.message!['content'] ?? "";
      _priority = widget.message!['priority'] ?? "medium";
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.message == null ? "Create Message" : "Edit Message",
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Subject
                TextFormField(
                  controller: _subjectController,
                  style: theme.textTheme.bodyLarge,
                  decoration: const InputDecoration(
                    labelText: "Subject",
                    prefixIcon: Icon(Icons.title_outlined),
                  ),
                  validator: (value) =>
                  value == null || value.isEmpty ? "Enter subject" : null,
                ),
                const SizedBox(height: 20),

                // Content
                TextFormField(
                  controller: _contentController,
                  style: theme.textTheme.bodyLarge,
                  decoration: const InputDecoration(
                    labelText: "Content",
                    prefixIcon: Icon(Icons.message_outlined),
                    alignLabelWithHint: true,
                  ),
                  maxLines: 6,
                  validator: (value) =>
                  value == null || value.isEmpty ? "Enter content" : null,
                ),
                const SizedBox(height: 24),

                // Priority
                Text("Priority", style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  children: _priorities.map((p) {
                    final isSelected = _priority == p;
                    Color color;
                    switch (p) {
                      case "low":
                        color = Colors.green;
                        break;
                      case "medium":
                        color = Colors.amber;
                        break;
                      case "high":
                        color = Colors.deepOrange;
                        break;
                      case "urgent":
                        color = Colors.red;
                        break;
                      default:
                        color = theme.colorScheme.primary;
                    }
                    return ChoiceChip(
                      label: Text(p.toUpperCase()),
                      selected: isSelected,
                      selectedColor: color.withOpacity(0.15),
                      labelStyle: TextStyle(
                        color: isSelected ? color : theme.colorScheme.onSurface,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                      onSelected: (_) => setState(() => _priority = p),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 28),

                // Templates
                Text("Quick Templates", style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                SizedBox(
                  height: 50,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _templates.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final t = _templates[index];
                      return OutlinedButton.icon(
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(t),
                        onPressed: () {
                          _subjectController.text = t;
                          _contentController.text =
                          "Dear Parents/Students,\n\nThis is regarding $t.\n\nRegards,\nTeacher";
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 80), // spacing so button won’t overlap
              ],
            ),
          ),
        ),
      ),

      // Full-width bottom button
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 56,
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _submitForm,
            icon: const Icon(Icons.send),
            label: Text(
              widget.message == null ? "Send Message" : "Update Message",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<MessageProvider>(context, listen: false);
      final data = {
        "subject": _subjectController.text.trim(),
        "content": _contentController.text.trim(),
        "priority": _priority,
        "recipient_type": "class",
        "recipient_class": 3,
        "recipient_section": 2,
        "message_type": "announcement",
      };

      final success = widget.message == null
          ? await provider.createMessage(data)
          : await provider.updateMessage(widget.message!['id'], data);

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.message == null
                ? "Message created successfully"
                : "Message updated successfully"),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
            Text("Failed: ${provider.error ?? 'Unknown error'}"),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
