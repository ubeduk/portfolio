import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../services/portfolio_service.dart';

class _BgPreset {
  const _BgPreset(this.id, this.label, this.color, this.icon);
  final String id;
  final String label;
  final Color color;
  final IconData icon;
}

const _presets = [
  _BgPreset('particles', '3D Starfield', Color(0xFF1E1E24), Icons.auto_awesome),
  _BgPreset('aurora', 'Midnight Aurora', Color(0xFF0E3B33), Icons.waves_rounded),
  _BgPreset('grid', 'Cyber Grid', Color(0xFF18222F), Icons.grid_on_rounded),
  _BgPreset('nebula', 'Deep Violet', Color(0xFF2B1645), Icons.blur_on_rounded),
  _BgPreset('minimal', 'Pure Obsidian', Color(0xFF080808), Icons.contrast_rounded),
];

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key, required this.service});

  final PortfolioService service;

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final _nameCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _taglineCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  final _focusCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _linkedinCtrl = TextEditingController();
  final _resumeCtrl = TextEditingController();
  final _yearsCtrl = TextEditingController();
  final _appsCtrl = TextEditingController();
  final _liveAppsCtrl = TextEditingController();
  final _domainsCtrl = TextEditingController();
  bool _available = true;
  String _bgPreset = 'particles';
  bool _loading = true;
  bool _saving = false;
  bool _uploadingResume = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _titleCtrl.dispose();
    _taglineCtrl.dispose();
    _bioCtrl.dispose();
    _focusCtrl.dispose();
    _locationCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _linkedinCtrl.dispose();
    _resumeCtrl.dispose();
    _yearsCtrl.dispose();
    _appsCtrl.dispose();
    _liveAppsCtrl.dispose();
    _domainsCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final p = await widget.service.fetchProfile();
      if (!mounted) return;
      if (p != null) {
        _nameCtrl.text = p['name'] ?? '';
        _titleCtrl.text = p['title'] ?? '';
        _taglineCtrl.text = p['tagline'] ?? '';
        _bioCtrl.text = p['bio'] ?? '';
        _focusCtrl.text = p['about_focus'] ?? '';
        _locationCtrl.text = p['location'] ?? '';
        _emailCtrl.text = p['email'] ?? '';
        _phoneCtrl.text = p['phone'] ?? '';
        _linkedinCtrl.text = p['linkedin_url'] ?? '';
        _resumeCtrl.text = p['resume_url'] ?? '/Kazi Ubed-2.pdf';
        _yearsCtrl.text = p['years_experience'] ?? '2+';
        _appsCtrl.text = p['production_apps'] ?? '6';
        _liveAppsCtrl.text = p['live_apps'] ?? '2';
        _domainsCtrl.text = p['domains_count'] ?? '5+';
        _available = p['available_for_work'] ?? true;
        _bgPreset = p['background_preset'] ?? 'particles';
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Map<String, dynamic> _buildPayload({String? overrideBg}) => {
        'name': _nameCtrl.text.trim().isEmpty ? 'Ubed Kazi' : _nameCtrl.text.trim(),
        'title': _titleCtrl.text.trim().isEmpty
            ? 'Software Developer · Flutter Specialist'
            : _titleCtrl.text.trim(),
        'tagline': _taglineCtrl.text.trim().isEmpty
            ? 'Building scalable, high-performance mobile applications.'
            : _taglineCtrl.text.trim(),
        'bio': _bioCtrl.text.trim().isEmpty
            ? 'Flutter Developer building scalable mobile apps.'
            : _bioCtrl.text.trim(),
        'about_focus': _focusCtrl.text.trim(),
        'location': _locationCtrl.text.trim().isEmpty ? 'Bhavnagar, India' : _locationCtrl.text.trim(),
        'email': _emailCtrl.text.trim().isEmpty ? 'Ubedkazii5151@gmail.com' : _emailCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim().isEmpty ? '+91 7041038720' : _phoneCtrl.text.trim(),
        'linkedin_url': _linkedinCtrl.text.trim(),
        'resume_url': _resumeCtrl.text.trim().isEmpty ? '/Kazi Ubed-2.pdf' : _resumeCtrl.text.trim(),
        'years_experience': _yearsCtrl.text.trim().isEmpty ? '2+' : _yearsCtrl.text.trim(),
        'production_apps': _appsCtrl.text.trim().isEmpty ? '6' : _appsCtrl.text.trim(),
        'live_apps': _liveAppsCtrl.text.trim().isEmpty ? '2' : _liveAppsCtrl.text.trim(),
        'domains_count': _domainsCtrl.text.trim().isEmpty ? '5+' : _domainsCtrl.text.trim(),
        'available_for_work': _available,
        'background_preset': overrideBg ?? _bgPreset,
      };

  Future<void> _selectBackground(String presetId) async {
    setState(() => _bgPreset = presetId);
    try {
      await widget.service.upsertProfile(_buildPayload(overrideBg: presetId));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Website background switched to $presetId')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update background: $e')),
        );
      }
    }
  }

  Future<void> _uploadResume() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    final file = files.firstOrNull;
    if (file == null) return;

    setState(() => _uploadingResume = true);
    try {
      final bytes = await file.readAsBytes();
      final url = await widget.service.uploadResume(bytes, file.name);
      _resumeCtrl.text = url;
      await widget.service.upsertProfile(_buildPayload());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Resume PDF uploaded & saved!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Resume upload failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingResume = false);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await widget.service.upsertProfile(_buildPayload());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile & About stats updated in Supabase')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFF111114),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Colors.white10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'One-Click Website Background',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tap any preset to switch your live Next.js website background immediately.',
                  style: TextStyle(fontSize: 12, color: Colors.white54),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _presets.map((preset) {
                    final selected = _bgPreset == preset.id;
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _selectBackground(preset.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: preset.color,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? Colors.white : Colors.white24,
                            width: selected ? 1.8 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(preset.icon, size: 16, color: Colors.white),
                            const SizedBox(width: 6),
                            Text(
                              preset.label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          title: const Text('Available for opportunities'),
          value: _available,
          onChanged: (v) => setState(() => _available = v),
        ),
        const SizedBox(height: 12),
        TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: _taglineCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Hero Tagline', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: _bioCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'About Bio', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: _focusCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'About Focus Paragraph', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: TextField(controller: _yearsCtrl, decoration: const InputDecoration(labelText: 'Years Exp', border: OutlineInputBorder()))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: _appsCtrl, decoration: const InputDecoration(labelText: 'Prod Apps', border: OutlineInputBorder()))),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: TextField(controller: _liveAppsCtrl, decoration: const InputDecoration(labelText: 'Live on Store', border: OutlineInputBorder()))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: _domainsCtrl, decoration: const InputDecoration(labelText: 'Domains', border: OutlineInputBorder()))),
          ],
        ),
        const SizedBox(height: 12),
        TextField(controller: _locationCtrl, decoration: const InputDecoration(labelText: 'Location', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Phone', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: _linkedinCtrl, decoration: const InputDecoration(labelText: 'LinkedIn URL', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(
          controller: _resumeCtrl,
          decoration: const InputDecoration(
            labelText: 'Resume Path or URL',
            hintText: '/Kazi Ubed-2.pdf or https://...',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _uploadingResume ? null : _uploadResume,
          icon: _uploadingResume
              ? const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.upload_file_rounded, size: 18),
          label: Text(_uploadingResume ? 'Uploading PDF...' : 'Upload Resume PDF'),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _saving ? null : _save,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: Text(_saving ? 'Saving...' : 'Save Profile'),
        ),
      ],
    );
  }
}
