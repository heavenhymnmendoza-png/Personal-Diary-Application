import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/diary_entry.dart';
import '../services/auth_service.dart';
import '../widgets/diary_card.dart';

class DiaryListScreen extends StatefulWidget {
  const DiaryListScreen({this.embedded = false, super.key});

  final bool embedded;

  @override
  State<DiaryListScreen> createState() => _DiaryListScreenState();
}

class _DiaryListScreenState extends State<DiaryListScreen> {
  Future<List<DiaryEntry>>? _entries;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _entries = AuthService.instance.currentUser().then((user) async {
      if (user == null) return <DiaryEntry>[];
      final rows = await DatabaseHelper.instance.listEntries(user.id);
      return rows.map(DiaryEntry.fromMap).toList();
    });
  }

  Future<void> _open(DiaryEntry entry) async {
    await Navigator.pushNamed(context, '/details', arguments: entry);
    if (mounted) setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    final list = FutureBuilder<List<DiaryEntry>>(
      future: _entries,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final entries = snapshot.data ?? [];
        if (entries.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.auto_stories_outlined, size: 42, color: Color(0xFF9A89B5)),
                  const SizedBox(height: 14),
                  Text('Your pages start here', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 6),
                  const Text('Write down a moment, a thought, or anything you want to remember.', textAlign: TextAlign.center),
                ],
              ),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          itemCount: entries.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, index) => DiaryCard(entry: entries[index], onTap: () => _open(entries[index])),
        );
      },
    );

    if (widget.embedded) return list;
    return Scaffold(
      appBar: AppBar(title: const Text('All entries')),
      body: list,
      floatingActionButton: FloatingActionButton(
        tooltip: 'Create entry',
        onPressed: () async {
          await Navigator.pushNamed(context, '/create');
          if (mounted) setState(_reload);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}