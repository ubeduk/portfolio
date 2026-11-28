import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/portfolio_service.dart';
import '../../widgets/error_state.dart';

class _ThemePreset {
  const _ThemePreset({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.bgColor,
    required this.colors,
    required this.defaultAccent,
    required this.defaultBg,
  });

  final String id;
  final String name;
  final String subtitle;
  final Color bgColor;
  final List<Color> colors;
  final String defaultAccent;
  final String defaultBg;
}

typedef _ThemeState = ({
  String theme,
  String accent,
  String cardStyle,
  String bgPreset,
});

const _themes = [
  _ThemePreset(
    id: 'apple',
    name: 'Apple Monochrome',
    subtitle: 'Pure black canvas, silver typography, 3D starfield',
    bgColor: Color(0xFF000000),
    colors: [Colors.white, Color(0xFF888888), Color(0xFF1A1A1A)],
    defaultAccent: '#ffffff',
    defaultBg: 'auto',
  ),
  _ThemePreset(
    id: 'gemini',
    name: 'Google Gemini',
    subtitle: 'Deep slate navy, blue-violet-pink aurora & soft glass',
    bgColor: Color(0xFF0B0F19),
    colors: [Color(0xFF60A5FA), Color(0xFFA78BFA), Color(0xFFF472B6)],
    defaultAccent: '#8ab4f8',
    defaultBg: 'auto',
  ),
  _ThemePreset(
    id: 'minimal_light',
    name: 'Editorial Light',
    subtitle: 'Crisp light surface, high-contrast ink typography',
    bgColor: Color(0xFFF8FAFC),
    colors: [Color(0xFF0F172A), Color(0xFF64748B), Color(0xFFE2E8F0)],
    defaultAccent: '#0f172a',
    defaultBg: 'auto',
  ),
  _ThemePreset(
    id: 'cyber',
    name: 'Neon Cyber',
    subtitle: 'Emerald-cyan gradients with architectural cyber grid',
    bgColor: Color(0xFF04090B),
    colors: [Color(0xFF10B981), Color(0xFF22D3EE), Color(0xFF064E3B)],
    defaultAccent: '#10b981',
    defaultBg: 'auto',
  ),
  _ThemePreset(
    id: 'royal',
    name: 'Obsidian Gold',
    subtitle: 'Warm luxury obsidian with champagne-amber accents',
    bgColor: Color(0xFF09070A),
    colors: [Color(0xFFFDE68A), Color(0xFFF59E0B), Color(0xFF78350F)],
    defaultAccent: '#f59e0b',
    defaultBg: 'auto',
  ),
];

const _accentOptions = [
  ('#ffffff', Color(0xFFFFFFFF)),
  ('#8ab4f8', Color(0xFF8AB4F8)),
  ('#a78bfa', Color(0xFFA78BFA)),
  ('#10b981', Color(0xFF10B981)),
  ('#f59e0b', Color(0xFFF59E0B)),
  ('#f472b6', Color(0xFFF472B6)),
];

const _cardStyles = [
  ('glass', 'Frosted Glass'),
  ('solid', 'Solid Surface'),
  ('outline', 'Clean Outline'),
];

const _bgOverrides = [
  ('auto', 'Match Theme'),
  ('particles', '3D Starfield'),
  ('aurora', 'Aurora Glow'),
  ('grid', 'Cyber Grid'),
  ('nebula', 'Deep Violet'),
  ('minimal', 'Minimal'),
];

class PersonalizeTab extends StatefulWidget {
  const PersonalizeTab({super.key, required this.service});

  final PortfolioService service;

  @override
  State<PersonalizeTab> createState() => _PersonalizeTabState();
}

class _PersonalizeTabState extends State<PersonalizeTab> {
  Map<String, dynamic>? _profile;
  final List<_ThemeState> _history = [];
  int _historyIndex = -1;
  bool _loading = true;
  bool _applying = false;
  bool _needsMigration = false;

  _ThemeState get _current => _historyIndex >= 0 && _historyIndex < _history.length
      ? _history[_historyIndex]
      : (theme: 'apple', accent: '#ffffff', cardStyle: 'glass', bgPreset: 'auto');

  bool get _canUndo => _historyIndex > 0 && !_applying;
  bool get _canRedo => _historyIndex >= 0 && _historyIndex < _history.length - 1 && !_applying;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await widget.service.fetchProfile();
      if (!mounted) return;
      _profile = p;
      final initial = (
        theme: (p?['theme_preset'] as String?) ?? 'apple',
        accent: (p?['accent_color'] as String?) ?? '#ffffff',
        cardStyle: (p?['card_style'] as String?) ?? 'glass',
        bgPreset: (p?['background_preset'] as String?) ?? 'auto',
      );
      _history
        ..clear()
        ..add(initial);
      _historyIndex = 0;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pushAndApply({
    String? theme,
    String? accent,
    String? cardStyle,
    String? bgPreset,
    String? toast,
  }) async {
    final prev = _current;
    final next = (
      theme: theme ?? prev.theme,
      accent: accent ?? prev.accent,
      cardStyle: cardStyle ?? prev.cardStyle,
      bgPreset: bgPreset ?? prev.bgPreset,
    );

    if (next == prev) return;

    setState(() {
      if (_historyIndex < _history.length - 1) {
        _history.removeRange(_historyIndex + 1, _history.length);
      }
      _history.add(next);
      _historyIndex = _history.length - 1;
    });

    await _persistState(next, toast: toast);
  }

  Future<void> _undo() async {
    if (!_canUndo) return;
    setState(() => _historyIndex--);
    await _persistState(_current, toast: 'Undid theme change');
  }

  Future<void> _redo() async {
    if (!_canRedo) return;
    setState(() => _historyIndex++);
    await _persistState(_current, toast: 'Redid theme change');
  }

  Future<void> _persistState(_ThemeState target, {String? toast}) async {
    setState(() {
      _applying = true;
      _needsMigration = false;
    });

    final payload = {
      'name': _profile?['name'] ?? 'Ubed Kazi',
      'title': _profile?['title'] ?? 'Software Developer · Flutter Specialist',
      'tagline': _profile?['tagline'] ??
          'Building scalable, high-performance mobile applications with clean interfaces.',
      'bio': _profile?['bio'] ?? 'Flutter Developer building scalable mobile apps.',
      'location': _profile?['location'] ?? 'Bhavnagar, India',
      'email': _profile?['email'] ?? 'Ubedkazii5151@gmail.com',
      'phone': _profile?['phone'] ?? '+91 7041038720',
      'theme_preset': target.theme,
      'accent_color': target.accent,
      'card_style': target.cardStyle,
      'background_preset': target.bgPreset,
    };

    try {
      await widget.service.upsertProfile(payload);
      if (mounted && toast != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(toast)));
      }
    } catch (e) {
      final msg = e.toString();
      final missingCol = msg.contains('PGRST204') || msg.contains('schema cache');
      if (mounted) {
        setState(() => _needsMigration = missingCol);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              missingCol
                  ? 'Missing theme columns in Supabase. Tap "Copy Update SQL" above and run it in SQL Editor.'
                  : 'Failed to update theme: $e',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final current = _current;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_needsMigration)
          Card(
            color: const Color(0xFF2B1B12),
            margin: const EdgeInsets.only(bottom: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Colors.amberAccent),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Database Column Update Needed (PGRST204)',
                    style: TextStyle(fontWeight: FontWeight.w600, color: Colors.amberAccent),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Your Supabase profile table needs the new theme_preset, accent_color, card_style, and background_preset columns.',
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(const ClipboardData(text: kPortfolioSchemaSql));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('SQL copied! Paste & Run in Supabase SQL Editor.'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('Copy Update SQL'),
                  ),
                ],
              ),
            ),
          ),
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Landing Page Design',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Tap any design to transform your live Next.js website look & feel.',
                    style: TextStyle(fontSize: 12, color: Colors.white54),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Undo',
              onPressed: _canUndo ? _undo : null,
              icon: const Icon(Icons.undo_rounded),
            ),
            IconButton(
              tooltip: 'Redo',
              onPressed: _canRedo ? _redo : null,
              icon: const Icon(Icons.redo_rounded),
            ),
            if (_applying)
              const Padding(
                padding: EdgeInsets.only(left: 6),
                child: SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        ..._themes.map((t) {
          final selected = current.theme == t.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => _pushAndApply(
                theme: t.id,
                accent: t.defaultAccent,
                bgPreset: t.defaultBg,
                toast: 'Switched website design to ${t.name}',
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF111114),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: selected ? Colors.white : Colors.white12,
                    width: selected ? 1.8 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: t.bgColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: t.colors
                              .map(
                                (c) => Container(
                                  width: 8,
                                  height: 8,
                                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                                  decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.name,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            t.subtitle,
                            style: const TextStyle(fontSize: 12, color: Colors.white60),
                          ),
                        ],
                      ),
                    ),
                    if (selected) const Icon(Icons.check_circle, color: Colors.white),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        const Text('Accent Color', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _accentOptions.map((item) {
            final selected = current.accent.toLowerCase() == item.$1;
            return GestureDetector(
              onTap: () => _pushAndApply(accent: item.$1, toast: 'Accent color updated'),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: item.$2,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? Colors.white : Colors.white24,
                    width: selected ? 3 : 1,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        const Text('Card Surface Style', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _cardStyles.map((item) {
            final selected = current.cardStyle == item.$1;
            return ChoiceChip(
              label: Text(item.$2),
              selected: selected,
              onSelected: (_) => _pushAndApply(cardStyle: item.$1, toast: 'Card style: ${item.$2}'),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        const Text('Background Style', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _bgOverrides.map((item) {
            final selected = current.bgPreset == item.$1;
            return ChoiceChip(
              label: Text(item.$2),
              selected: selected,
              onSelected: (_) => _pushAndApply(bgPreset: item.$1, toast: 'Background: ${item.$2}'),
            );
          }).toList(),
        ),
      ],
    );
  }
}
