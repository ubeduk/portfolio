import 'package:flutter/material.dart';
import '../../services/portfolio_service.dart';
import '../../widgets/error_state.dart';

class SkillsTab extends StatefulWidget {
  const SkillsTab({super.key, required this.service});

  final PortfolioService service;

  @override
  State<SkillsTab> createState() => _SkillsTabState();
}

class _SkillsTabState extends State<SkillsTab> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = widget.service.fetchSkills();
  }

  Future<void> _openEditor([Map<String, dynamic>? item]) async {
    final nameCtrl = TextEditingController(text: item?['name'] ?? '');
    double level = (item?['level'] as num?)?.toDouble() ?? 85;
    String category = item?['category'] ?? 'core';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text(item == null ? 'Add Skill' : 'Edit Skill'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Skill / Tool name')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: category,
                items: const [
                  DropdownMenuItem(value: 'core', child: Text('Core Skill')),
                  DropdownMenuItem(value: 'tool', child: Text('Tool')),
                ],
                onChanged: (v) => setModalState(() => category = v ?? 'core'),
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              if (category == 'core') ...[
                const SizedBox(height: 12),
                Text('Level: ${level.round()}%'),
                Slider(
                  value: level,
                  min: 10,
                  max: 100,
                  divisions: 18,
                  onChanged: (v) => setModalState(() => level = v),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                await widget.service.saveSkill(
                  {
                    'name': nameCtrl.text.trim(),
                    'category': category,
                    'level': level.round(),
                  },
                  id: item?['id']?.toString(),
                );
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
        label: const Text('Skill'),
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
                child: Text('No skills yet. Tap + to add.', style: TextStyle(color: Colors.white54)),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final s = items[i];
                return Card(
                  color: const Color(0xFF111114),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: Colors.white10),
                  ),
                  child: ListTile(
                    title: Text(s['name'] ?? ''),
                    subtitle: Text(
                      s['category'] == 'core' ? 'Core · ${s['level']}%' : 'Tool',
                      style: const TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _openEditor(s),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                          onPressed: () async {
                            await widget.service.deleteSkill(s['id'].toString());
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
