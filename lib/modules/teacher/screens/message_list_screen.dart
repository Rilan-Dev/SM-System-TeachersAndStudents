// message_list_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/message_provider.dart';
import '../widgets/message_form_screen.dart';

class MessageListScreen extends StatelessWidget {
  const MessageListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Messages")),
      body: Consumer<MessageProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.error != null) {
            return Center(child: Text(provider.error!));
          }
          if (provider.messages.isEmpty) {
            return const Center(child: Text("No messages found."));
          }
          return ListView.builder(
            itemCount: provider.messages.length,
            itemBuilder: (context, index) {
              final msg = provider.messages[index];
              return ListTile(
                title: Text(msg['subject'] ?? "No subject"),
                subtitle: Text(msg['content'] ?? ""),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MessageFormScreen(message: msg),
                          ),
                        );
                      },
                    ),
                    // IconButton(
                    //   icon: const Icon(Icons.delete),
                    //   onPressed: () => provider.deleteMessage(msg['id']),
                    // ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MessageFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
