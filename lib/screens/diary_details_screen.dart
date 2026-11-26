import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../models/diary_entry.dart';
import '../services/auth_service.dart';

class DiaryDetailsScreen extends StatefulWidget {
  const DiaryDetailsScreen({required this.entry, super.key});

  final DiaryEntry entry;

  @override
  State<DiaryDetailsScreen> createState() => _DiaryDetailsScreenState();
}

class _DiaryDetailsScreenState extends State<DiaryDetailsScreen> {
  late Future<DiaryEntry?> _entry;

  @override
  void initState() {
    super.initState();
    _loadEntry();
  }

  void _loadEntry() {
    _entry = AuthService.instance.currentUser().then((user) async {
      if (user == null) return null;
      final row = await DatabaseHelper.instance.getEntry(user.id, widget.entry.id);
      return row == null ? null : DiaryEntry.fromMap(row);
    });
  }

  Future<void> _delete(BuildContext context) async {
    final user = await AuthService.instance.currentUser();
    if (user == null) return;
    await DatabaseHelper.instance.deleteEntry(user.id, widget.entry.id);
    if (context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Entry'),
          actions: [
            IconButton(
              tooltip: 'Edit entry',
              onPressed: () async {
                await Navigator.pushNamed(context, '/edit', arguments: widget.entry);
                if (mounted) setState(_loadEntry);
              },
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete entry',
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Delete this entry?'),
                    content: const Text('This cannot be undone.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
                      FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Delete')),
                    ],
                  ),
                );
                if (confirmed == true && context.mounted) await _delete(context);
              },
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        body: FutureBuilder<DiaryEntry?>(
          future: _entry,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final entry = snapshot.data;
            if (entry == null) return const Center(child: Text('This entry is unavailable.'));
            return ListView(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 32),
              children: [
                Text(entry.mood, style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 8),
                Text(entry.title, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(DateFormat('MMMM d, y • h:mm a').format(entry.updatedAt.toLocal())),
                const Divider(height: 32),
                SelectableText(entry.content, style: Theme.of(context).textTheme.bodyLarge),
              ],
            );
          },
        ),
      );
}