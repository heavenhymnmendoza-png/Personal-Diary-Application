import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({required this.child, super.key});

  final Widget child;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Future _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = AuthService.instance.currentUser();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final user = await _userFuture;
    if (!mounted) return;
    if (user == null) {
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: _userFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.data == null) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return widget.child;
        },
      );
}