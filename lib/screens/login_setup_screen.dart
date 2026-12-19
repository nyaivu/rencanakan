import 'package:flutter/material.dart';

import '../core/routes/app_routes.dart';
import '../providers/auth_provider.dart';

/// Layar Login dan Setup Awal profil serta gaya bantuan asisten.
class LoginSetupScreen extends StatefulWidget {
  const LoginSetupScreen({super.key});

  @override
  State<LoginSetupScreen> createState() => _LoginSetupScreenState();
}

class _LoginSetupScreenState extends State<LoginSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isRegisterMode = true;
  bool _obscurePassword = true;
  String _verbosity = 'singkat';
  String _tone = 'tenang';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Email wajib diisi';
    }
    if (!text.contains('@') || !text.contains('.')) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) {
      return 'Password wajib diisi';
    }
    if (text.length < 6) {
      return 'Password minimal 6 karakter';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = AuthScope.of(context);
    final bool success;
    if (_isRegisterMode) {
      success = await auth.register(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        assistantVerbosity: _verbosity,
        assistantTone: _tone,
      );
    } else {
      success = await auth.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );
    }

    if (!mounted) return;
    if (success) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.briefingHome);
    } else if (_isRegisterMode && auth.infoMessage != null) {
      setState(() => _isRegisterMode = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isRegisterMode ? 'Setup Awal Akun' : 'Masuk'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Daftar & Setup')),
                    ButtonSegment(value: false, label: Text('Masuk')),
                  ],
                  selected: {_isRegisterMode},
                  onSelectionChanged: (selection) {
                    auth.clearMessages();
                    _formKey.currentState?.reset();
                    setState(() => _isRegisterMode = selection.first);
                  },
                ),
                const SizedBox(height: 20),
                if (_isRegisterMode) ...[
                  TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      if (_isRegisterMode && (value?.trim().isEmpty ?? true)) {
                        return 'Nama lengkap wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Email Mahasiswa',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: _validateEmail,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => auth.isLoading ? null : _submit(),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: _validatePassword,
                ),
                if (_isRegisterMode) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Gaya Bantuan Asisten',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Panjang Ringkasan',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'singkat', label: Text('Singkat')),
                      ButtonSegment(value: 'detail', label: Text('Detail')),
                    ],
                    selected: {_verbosity},
                    onSelectionChanged: (selection) {
                      setState(() => _verbosity = selection.first);
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Nada Sapaan',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'tenang', label: Text('Tenang')),
                      ButtonSegment(value: 'proaktif', label: Text('Proaktif')),
                    ],
                    selected: {_tone},
                    onSelectionChanged: (selection) {
                      setState(() => _tone = selection.first);
                    },
                  ),
                ],
                const SizedBox(height: 20),
                if (auth.infoMessage != null) ...[
                  Text(
                    auth.infoMessage!,
                    style: TextStyle(color: theme.colorScheme.primary),
                  ),
                  const SizedBox(height: 12),
                ],
                if (auth.errorMessage != null) ...[
                  Text(
                    auth.errorMessage!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  const SizedBox(height: 12),
                ],
                FilledButton(
                  onPressed: auth.isLoading ? null : _submit,
                  child: auth.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isRegisterMode ? 'Simpan & Mulai' : 'Masuk'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
