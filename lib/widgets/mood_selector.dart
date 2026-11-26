import 'package:flutter/material.dart';

class MoodSelector extends StatelessWidget {
  const MoodSelector({required this.value, required this.onChanged, super.key});

  final String value;
  final ValueChanged<String> onChanged;

  static const moods = <String, String>{
    'Calm': '☁️',
    'Happy': '☀️',
    'Grateful': '🌱',
    'Thoughtful': '🌙',
    'Tired': '🍂',
  };

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: moods.entries.map((mood) {
          final selected = value == mood.key;
          return ChoiceChip(
            label: Text('${mood.value} ${mood.key}'),
            selected: selected,
            onSelected: (_) => onChanged(mood.key),
            backgroundColor: Colors.white,
            selectedColor: const Color(0xFFDCD2EB),
            side: BorderSide.none,
          );
        }).toList(),
      );
}