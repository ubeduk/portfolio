import 'package:flutter/material.dart';
import '../../services/portfolio_service.dart';
import '../../widgets/error_state.dart';

class AiQueriesTab extends StatefulWidget {
  const AiQueriesTab({super.key, required this.service});

  final PortfolioService service;

  @override
  State<AiQueriesTab> createState() => _AiQueriesTabState();
}

class _AiQueriesTabState extends State<AiQueriesTab> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = widget.service.fetchAiQueries();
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
              child: Text('No AI queries logged yet.', style: TextStyle(color: Colors.white54)),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final q = items[i];
              return Card(
                color: const Color(0xFF111114),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Colors.white10),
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
                              q['question'] ?? '',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete query',
                            icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                            onPressed: () async {
                              await widget.service.deleteAiQuery(q['id'].toString());
                              if (mounted) setState(_reload);
                            },
                          ),
                        ],
                      ),
                      Text(
                        'Source: ${q['source'] ?? 'portfolio-ai'}',
                        style: const TextStyle(fontSize: 11, color: Colors.white54),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        q['answer'] ?? '',
                        style: const TextStyle(fontSize: 13, color: Colors.white70, height: 1.45),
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
