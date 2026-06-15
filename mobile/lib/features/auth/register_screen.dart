import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../providers.dart';
import '../../shared/widgets.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _age = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _age.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_name.text.isEmpty || _email.text.isEmpty || _password.text.length < 6) {
      setState(() => _error = 'Fill all fields (password 6+ chars).');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).register(
            _email.text.trim(),
            _name.text.trim(),
            _password.text,
            int.tryParse(_age.text),
          );
      if (mounted) context.go('/home');
    } catch (e) {
      setState(() => _error = 'Could not register. Email may be taken.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: Text('🌟', style: TextStyle(fontSize: 56))),
              const SizedBox(height: 12),
              Text('Create your account', style: AppText.h1, textAlign: TextAlign.center),
              const SizedBox(height: 28),
              _Field(controller: _name, hint: 'Your name', icon: Icons.person_outline),
              const SizedBox(height: 14),
              _Field(controller: _email, hint: 'Email', icon: Icons.email_outlined),
              const SizedBox(height: 14),
              _Field(
                  controller: _age,
                  hint: 'Age',
                  icon: Icons.cake_outlined,
                  number: true),
              const SizedBox(height: 14),
              _Field(
                  controller: _password,
                  hint: 'Password',
                  icon: Icons.lock_outline,
                  obscure: true),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!,
                    style: AppText.bodySoft.copyWith(color: AppColors.coral)),
              ],
              const SizedBox(height: 24),
              _loading
                  ? const LoadingView()
                  : ChunkyButton(
                      label: 'Create account',
                      color: AppColors.sky,
                      shadowColor: AppColors.skyDark,
                      onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.number = false,
  });
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final bool number;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      style: AppText.body,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.inkSoft),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.hairline, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.sky, width: 2),
        ),
      ),
    );
  }
}
