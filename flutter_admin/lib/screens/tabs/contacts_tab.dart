import 'package:flutter/material.dart';
import '../../services/portfolio_service.dart';
import '../../widgets/error_state.dart';

class ContactsTab extends StatefulWidget {
  const ContactsTab({super.key, required this.service});

  final PortfolioService service;

  @override
  State<ContactsTab> createState() => _ContactsTabState();
}

class _ContactsTabState extends State<ContactsTab> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = widget.service.fetchContacts();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => setState(_reload),
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorStateView(
              error: snapshot.error,
              onRetry: () => setState(_reload),
            );
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const Center(
              child: Text('No contact messages yet.', style: TextStyle(color: Colors.white54)),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final c = items[index];
              final isRead = c['is_read'] == true;
              return Card(
                color: const Color(0xFF111114),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: isRead ? Colors.white10 : Colors.white38,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              c['name'] ?? '',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                          ),
                          IconButton(
                            tooltip: isRead ? 'Mark unread' : 'Mark read',
                            icon: Icon(
                              isRead ? Icons.mark_email_read : Icons.mark_email_unread,
                              size: 20,
                            ),
                            onPressed: () async {
                              await widget.service.toggleContactRead(c['id'].toString(), !isRead);
                              if (mounted) setState(_reload);
                            },
                          ),
                          IconButton(
                            tooltip: 'Delete',
                            icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                            onPressed: () async {
                              await widget.service.deleteContact(c['id'].toString());
                              if (mounted) setState(_reload);
                            },
                          ),
                        ],
                      ),
                      Text(
                        '${c['email'] ?? ''}  ·  ${c['phone'] ?? ''}',
                        style: const TextStyle(fontSize: 12, color: Colors.white54),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        c['message'] ?? '',
                        style: const TextStyle(fontSize: 14, color: Colors.white70, height: 1.4),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
