import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/diary_entry.dart';
import '../services/auth_service.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/mood_selector.dart';

class EditDiaryScreen extends StatefulWidget {
  const EditDiaryScreen({required this.entry, super.key});

  final DiaryEntry entry;

  @override
  State<EditDiaryScreen> createState() => _EditDiaryScreenState();
}

class _EditDiaryScreenState extends State<EditDiaryScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _content;
  late String _mood;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.entry.title);
    _content = TextEditingController(text: widget.entry.content);
    _mood = widget.entry.mood;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final user = await AuthService.instance.currentUser();
      if (user == null) return;
      await DatabaseHelper.instance.updateEntry(user.id, widget.entry.id, {
        'title': _title.text.trim(),
        'content': _content.text.trim(),
        'mood': _mood,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Edit entry')),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                CustomTextField(
                  controller: _title,
                  label: 'Title',
                  validator: (value) => value == null || value.trim().isEmpty ? 'A title is required.' : null,
                ),
                const SizedBox(height: 16),
                const Text('Mood'),
                const SizedBox(height: 8),
                MoodSelector(value: _mood, onChanged: (value) => setState(() => _mood = value)),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _content,
                  label: 'Entry',
                  maxLines: 14,
                  validator: (value) => value == null || value.trim().isEmpty ? 'Entry text is required.' : null,
                ),
                const SizedBox(height: 18),
                FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Saving…' : 'Save changes')),
              ],
            ),
          ),
        ),
      );
}