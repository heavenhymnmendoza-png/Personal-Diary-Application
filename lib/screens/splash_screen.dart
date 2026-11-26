import 'dart:async';

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _fade = Tween<double>(begin: 0.35, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    Timer(const Duration(milliseconds: 2400), _continue);
  }

  Future<void> _continue() async {
    final user = await AuthService.instance.currentUser();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      user == null ? '/login' : '/home',
      (_) => false,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF8F2E9), Color(0xFFEAE3F2), Color(0xFFF4EAE5)],
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _NotebookIllustration(),
                  const SizedBox(height: 30),
                  Text(
                    'My Personal Diary',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 30),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Your thoughts, your memories, your private space.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: diaryMuted, height: 1.5),
                  ),
                  const SizedBox(height: 34),
                  FadeTransition(
                    opacity: _fade,
                    child: const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF88769F)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _NotebookIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 154,
        height: 170,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform.rotate(
              angle: -0.11,
              child: Container(
                width: 112,
                height: 148,
                decoration: BoxDecoration(
                  color: const Color(0xFFD5C9E8),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            Container(
              width: 112,
              height: 148,
              padding: const EdgeInsets.fromLTRB(22, 24, 14, 14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFEFB),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE7DED5)),
                boxShadow: const [BoxShadow(color: Color(0x1C403C46), blurRadius: 18, offset: Offset(0, 8))],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  5,
                  (index) => Container(
                    height: 1,
                    margin: const EdgeInsets.only(bottom: 15),
                    color: index == 1 ? const Color(0xFFC7B8DA) : const Color(0xFFE8E1DB),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 18,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  5,
                  (_) => Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(vertical: 7),
                    decoration: const BoxDecoration(color: Color(0xFFB9A9CE), shape: BoxShape.circle),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}