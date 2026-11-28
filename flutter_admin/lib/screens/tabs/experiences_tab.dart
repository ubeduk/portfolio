import 'package:flutter/material.dart';
import '../../services/portfolio_service.dart';
import '../../widgets/error_state.dart';

class ExperiencesTab extends StatefulWidget {
  const ExperiencesTab({super.key, required this.service});

  final PortfolioService service;

  @override
  State<ExperiencesTab> createState() => _ExperiencesTabState();
}

class _ExperiencesTabState extends State<ExperiencesTab> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = widget.service.fetchExperiences();
  }

  Future<void> _openEditor([Map<String, dynamic>? item]) async {
    final companyCtrl = TextEditingController(text: item?['company'] ?? '');
    final roleCtrl = TextEditingController(text: item?['role'] ?? '');
    final periodCtrl = TextEditingController(text: item?['period'] ?? '');
    final durationCtrl = TextEditingController(text: item?['duration'] ?? '');
    final pointsCtrl = TextEditingController(
      text: (item?['points'] as List?)?.join('\n') ?? '',
    );
    final tagsCtrl = TextEditingController(
      text: (item?['tags'] as List?)?.join(', ') ?? '',
    );
    bool isCurrent = item?['is_current'] == true;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text(item == null ? 'Add Experience' : 'Edit Experience'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: companyCtrl, decoration: const InputDecoration(labelText: 'Company')),
                  TextField(controller: roleCtrl, decoration: const InputDecoration(labelText: 'Role')),
                  TextField(controller: periodCtrl, decoration: const InputDecoration(labelText: 'Period')),
                  TextField(controller: durationCtrl, decoration: const InputDecoration(labelText: 'Duration')),
                  TextField(
                    controller: pointsCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'Bullet points (one per line)'),
                  ),
                  TextField(
                    controller: tagsCtrl,
                    decoration: const InputDecoration(labelText: 'Tags (comma separated)'),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Current role'),
                    value: isCurrent,
                    onChanged: (v) => setModalState(() => isCurrent = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                final payload = {
                  'company': companyCtrl.text.trim(),
                  'role': roleCtrl.text.trim(),
                  'period': periodCtrl.text.trim(),
                  'duration': durationCtrl.text.trim(),
                  'is_current': isCurrent,
                  'points': pointsCtrl.text
                      .split('\n')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .toList(),
                  'tags': tagsCtrl.text
                      .split(',')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .toList(),
                };
                await widget.service.saveExperience(payload, id: item?['id']?.toString());
                if (ctx.mounted) Navigator.pop(ctx, true);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && mounted) setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: const Text('Experience'),
      ),
      body: RefreshIndicator(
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
                child: Text('No experiences yet. Tap + to add.', style: TextStyle(color: Colors.white54)),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final e = items[i];
                return Card(
                  color: const Color(0xFF111114),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Colors.white10),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    title: Text(e['company'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      '${e['role'] ?? ''} · ${e['period'] ?? ''}',
                      style: const TextStyle(color: Colors.white60, fontSize: 13),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _openEditor(e),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                          onPressed: () async {
                            await widget.service.deleteExperience(e['id'].toString());
                            if (mounted) setState(_reload);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
