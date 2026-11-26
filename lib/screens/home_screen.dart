import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'diary_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _name = 'friend';
  int _listVersion = 0;

  @override
  void initState() {
    super.initState();
    AuthService.instance.currentUser().then((user) {
      if (mounted && user != null) setState(() => _name = user.fullName.split(' ').first);
    });
  }

  Future<void> _logout() async {
    await AuthService.instance.logout();
    if (mounted) Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('My Personal Diary'),
          actions: [
            IconButton(
              tooltip: 'Search entries',
              onPressed: () => Navigator.pushNamed(context, '/search'),
              icon: const Icon(Icons.search),
            ),
            PopupMenuButton<String>(
              tooltip: 'More options',
              onSelected: (value) {
                if (value == 'logout') _logout();
                if (value == 'about') Navigator.pushNamed(context, '/about');
                if (value == 'all') Navigator.pushNamed(context, '/diaries');
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'all', child: Text('All entries')),
                PopupMenuItem(value: 'about', child: Text('About')),
                PopupMenuItem(value: 'logout', child: Text('Log out')),
              ],
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: Text('A little space for you, $_name.', style: Theme.of(context).textTheme.titleLarge),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Text('Take a breath. Begin wherever you are.'),
              ),
              Expanded(
                child: DiaryListScreen(
                  key: ValueKey(_listVersion),
                  embedded: true,
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            await Navigator.pushNamed(context, '/create');
            if (mounted) setState(() => _listVersion++);
          },
          icon: const Icon(Icons.add),
          label: const Text('New entry'),
        ),
      );
}