import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../services/auth_service.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/mood_selector.dart';

class CreateDiaryScreen extends StatefulWidget {
  const CreateDiaryScreen({super.key});

  @override
  State<CreateDiaryScreen> createState() => _CreateDiaryScreenState();
}

class _CreateDiaryScreenState extends State<CreateDiaryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _content = TextEditingController();
  String _mood = 'Calm';
  bool _saving = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final user = await AuthService.instance.currentUser();
      if (user == null) return;
      final now = DateTime.now().toUtc().toIso8601String();
      await DatabaseHelper.instance.insertEntry({
        'user_id': user.id,
        'title': _title.text.trim(),
        'content': _content.text.trim(),
        'mood': _mood,
        'created_at': now,
        'updated_at': now,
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
        appBar: AppBar(title: const Text('New entry')),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Text('What is on your mind?', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 22),
                CustomTextField(
                  controller: _title,
                  label: 'Title',
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) => value == null || value.trim().isEmpty ? 'Add a title for this entry.' : null,
                ),
                const SizedBox(height: 16),
                const Text('How are you feeling?'),
                const SizedBox(height: 8),
                MoodSelector(value: _mood, onChanged: (value) => setState(() => _mood = value)),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _content,
                  label: 'Write your entry',
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 12,
                  validator: (value) => value == null || value.trim().isEmpty ? 'Write a little something first.' : null,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.bookmark_border),
                  label: Text(_saving ? 'Saving…' : 'Save entry'),
                ),
              ],
            ),
          ),
        ),
      );
}