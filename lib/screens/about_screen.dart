import 'package:flutter/material.dart';

import '../theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('About your diary')),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(color: diaryLavender, borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.auto_stories_outlined, size: 34, color: Color(0xFF62547A)),
            ),
            const SizedBox(height: 22),
            Text('My Personal Diary', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            const Text(
              'A small, private space to keep your thoughts and memories. Your diary entries are stored locally on this device and belong to your account.',
              style: TextStyle(height: 1.6),
            ),
          ],
        ),
      );
}