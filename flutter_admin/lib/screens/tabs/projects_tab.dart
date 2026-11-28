import 'package:flutter/material.dart';
import '../../services/portfolio_service.dart';
import '../../widgets/error_state.dart';

class ProjectsTab extends StatefulWidget {
  const ProjectsTab({super.key, required this.service});

  final PortfolioService service;

  @override
  State<ProjectsTab> createState() => _ProjectsTabState();
}

class _ProjectsTabState extends State<ProjectsTab> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = widget.service.fetchProjects();
  }

  Future<void> _openEditor([Map<String, dynamic>? item]) async {
    final titleCtrl = TextEditingController(text: item?['title'] ?? '');
    final slugCtrl = TextEditingController(text: item?['slug'] ?? '');
    final catCtrl = TextEditingController(text: item?['category'] ?? '');
    final shortCtrl = TextEditingController(text: item?['short_description'] ?? '');
    final descCtrl = TextEditingController(text: item?['description'] ?? '');
    final stackCtrl = TextEditingController(
      text: (item?['stack'] as List?)?.join(', ') ?? '',
    );
    final highlightsCtrl = TextEditingController(
      text: (item?['highlights'] as List?)?.join(', ') ?? '',
    );
    final urlCtrl = TextEditingController(text: item?['live_url'] ?? '');
    bool live = item?['live'] == true;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: Text(item == null ? 'Add Project' : 'Edit Project'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
                  TextField(controller: slugCtrl, decoration: const InputDecoration(labelText: 'Slug (unique id)')),
                  TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Category')),
                  TextField(controller: shortCtrl, decoration: const InputDecoration(labelText: 'Short summary')),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Full description'),
                  ),
                  TextField(
                    controller: stackCtrl,
                    decoration: const InputDecoration(labelText: 'Stack (comma separated)'),
                  ),
                  TextField(
                    controller: highlightsCtrl,
                    decoration: const InputDecoration(labelText: 'Highlights (comma separated)'),
                  ),
                  TextField(controller: urlCtrl, decoration: const InputDecoration(labelText: 'Live URL (optional)')),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Live on Play Store / Web'),
                    value: live,
                    onChanged: (v) => setModalState(() => live = v),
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
                  'title': titleCtrl.text.trim(),
                  'slug': slugCtrl.text.trim().isEmpty
                      ? titleCtrl.text.trim().toLowerCase().replaceAll(' ', '-')
                      : slugCtrl.text.trim(),
                  'category': catCtrl.text.trim(),
                  'short_description': shortCtrl.text.trim(),
                  'description': descCtrl.text.trim(),
                  'stack': stackCtrl.text
                      .split(',')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .toList(),
                  'highlights': highlightsCtrl.text
                      .split(',')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .toList(),
                  'live': live,
                  'live_url': urlCtrl.text.trim().isEmpty ? null : urlCtrl.text.trim(),
                };
                await widget.service.saveProject(payload, id: item?['id']?.toString());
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
        label: const Text('Project'),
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
                child: Text('No projects in Supabase yet. Tap + to add.', style: TextStyle(color: Colors.white54)),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final p = items[i];
                return Card(
                  color: const Color(0xFF111114),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Colors.white10),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    title: Text(p['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      '${p['category'] ?? ''}\n${p['short_description'] ?? ''}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white60, fontSize: 13),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _openEditor(p),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                          onPressed: () async {
                            await widget.service.deleteProject(p['id'].toString());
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
