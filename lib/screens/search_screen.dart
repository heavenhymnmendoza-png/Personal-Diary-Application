import 'dart:async';

import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/diary_entry.dart';
import '../services/auth_service.dart';
import '../widgets/diary_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  Future<List<DiaryEntry>>? _results;

  void _search(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      setState(() {
        _results = AuthService.instance.currentUser().then((user) async {
          if (user == null || value.trim().isEmpty) return <DiaryEntry>[];
          final rows = await DatabaseHelper.instance.searchEntries(user.id, value);
          return rows.map(DiaryEntry.fromMap).toList();
        });
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Search your diary')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: TextField(
                controller: _controller,
                onChanged: _search,
                decoration: InputDecoration(
                  hintText: 'Search titles and entries',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _controller.clear();
                      setState(() => _results = null);
                    },
                    icon: const Icon(Icons.close),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _results == null
                  ? const Center(child: Text('Search your entries by a word or phrase.'))
                  : FutureBuilder<List<DiaryEntry>>(
                      future: _results,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState != ConnectionState.done) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        final entries = snapshot.data ?? [];
                        if (entries.isEmpty) return const Center(child: Text('No matching entries.'));
                        return ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: entries.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (_, index) => DiaryCard(
                            entry: entries[index],
                            onTap: () => Navigator.pushNamed(
                              context,
                              '/details',
                              arguments: entries[index],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      );
}