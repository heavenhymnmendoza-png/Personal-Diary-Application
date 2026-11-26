import 'dart:convert';

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/custom_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final error = await AuthService.instance.register(
        fullName: _fullName.text,
        username: _username.text,
        email: _email.text,
        password: _password.text,
      );
      if (!mounted) return;
      if (error != null) {
        setState(() => _error = error);
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your private diary is ready.')),
      );
      Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);
    } catch (_) {
      if (mounted) setState(() => _error = 'We could not create your account. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    }

  String? _required(String? value, String label) =>
      value == null || value.trim().isEmpty ? '$label is required.' : null;

  @override
  void dispose() {
    _fullName.dispose();
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Create your account')),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Make this space yours', style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 8),
                      const Text('Your entries stay on this device.'),
                      const SizedBox(height: 24),
                      CustomTextField(
                        controller: _fullName,
                        label: 'Full name',
                        textCapitalization: TextCapitalization.words,
                        validator: (value) => _required(value, 'Full name'),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _username,
                        label: 'Username',
                        validator: (value) => _required(value, 'Username'),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _email,
                        label: 'Email address',
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          final required = _required(value, 'Email address');
                          if (required != null) return required;
                          return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value!.trim())
                              ? null
                              : 'Enter a valid email address.';
                        },
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _password,
                        label: 'Password (10 to 72 bytes)',
                        isPassword: true,
                        validator: (value) {
                          final required = _required(value, 'Password');
                          if (required != null) return required;
                          if (value!.length < 10) return 'Use at least 10 characters.';
                          return utf8.encode(value).length <= 72
                              ? null
                              : 'Password must be 72 bytes or fewer.';
                        },
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _confirm,
                        label: 'Confirm password',
                        isPassword: true,
                        validator: (value) {
                          final required = _required(value, 'Confirmation');
                          if (required != null) return required;
                          return value == _password.text ? null : 'Passwords do not match.';
                        },
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                      ],
                      const SizedBox(height: 22),
                      FilledButton(
                        onPressed: _busy ? null : _register,
                        style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                        child: _busy
                            ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Text('Create account'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}