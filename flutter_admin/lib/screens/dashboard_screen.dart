import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/portfolio_service.dart';
import 'tabs/ai_queries_tab.dart';
import 'tabs/contacts_tab.dart';
import 'tabs/experiences_tab.dart';
import 'tabs/personalize_tab.dart';
import 'tabs/profile_tab.dart';
import 'tabs/projects_tab.dart';
import 'tabs/skills_tab.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _index = 0;
  late final PortfolioService _service = PortfolioService(Supabase.instance.client);

  static const _titles = [
    'Inbox',
    'Projects',
    'Experience',
    'Skills',
    'AI Queries',
    'Personalize',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 720;

    final pages = [
      ContactsTab(service: _service),
      ProjectsTab(service: _service),
      ExperiencesTab(service: _service),
      SkillsTab(service: _service),
      AiQueriesTab(service: _service),
      PersonalizeTab(service: _service),
      ProfileTab(service: _service),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          'Portfolio · ${_titles[_index]}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => Supabase.instance.client.auth.signOut(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  backgroundColor: const Color(0xFF0A0A0C),
                  selectedIndex: _index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(icon: Icon(Icons.mail_outline), label: Text('Inbox')),
                    NavigationRailDestination(icon: Icon(Icons.apps_rounded), label: Text('Projects')),
                    NavigationRailDestination(icon: Icon(Icons.work_outline), label: Text('Experience')),
                    NavigationRailDestination(icon: Icon(Icons.bolt_outlined), label: Text('Skills')),
                    NavigationRailDestination(icon: Icon(Icons.auto_awesome_outlined), label: Text('AI')),
                    NavigationRailDestination(icon: Icon(Icons.palette_outlined), label: Text('Theme')),
                    NavigationRailDestination(icon: Icon(Icons.person_outline), label: Text('Profile')),
                  ],
                ),
                const VerticalDivider(width: 1, color: Colors.white10),
                Expanded(child: pages[_index]),
              ],
            )
          : pages[_index],
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              backgroundColor: const Color(0xFF0A0A0C),
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.mail_outline), label: 'Inbox'),
                NavigationDestination(icon: Icon(Icons.apps_rounded), label: 'Projects'),
                NavigationDestination(icon: Icon(Icons.work_outline), label: 'Work'),
                NavigationDestination(icon: Icon(Icons.bolt_outlined), label: 'Skills'),
                NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), label: 'AI'),
                NavigationDestination(icon: Icon(Icons.palette_outlined), label: 'Theme'),
                NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
              ],
            ),
    );
  }
}
