// message_form_screen.dart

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
    final provider = Provider.of<MessageProvider>(context, listen: false);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.message == null ? "Create Message" : "Edit Message"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _subjectController,
                decoration: const InputDecoration(labelText: "Subject"),
                validator: (value) =>
                value == null || value.isEmpty ? "Enter subject" : null,
              ),
              TextFormField(
                controller: _contentController,
                decoration: const InputDecoration(labelText: "Content"),
                maxLines: 5,
                validator: (value) =>
                value == null || value.isEmpty ? "Enter content" : null,
              ),
              DropdownButtonFormField<String>(
                value: _priority,
                decoration: const InputDecoration(labelText: "Priority"),
                items: ["low", "medium", "high", "urgent"]
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (val) => setState(() => _priority = val!),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final data = {
                      "subject": _subjectController.text.trim(),
                      "content": _contentController.text.trim(),
                      "priority": _priority,
                      "recipient_type": "class",
                      "recipient_class": 3,
                      "recipient_section": 2,
                    };
                    final success = widget.message == null
                        ? await provider.createMessage(data)
                        : await provider.updateMessage(widget.message!['id'], data);
                    if (mounted && success) Navigator.pop(context);
                  }
                },
                child: Text(widget.message == null ? "Create" : "Update"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
