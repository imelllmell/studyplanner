import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/auth_state.dart';
import '../storage/settings_storage.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _nim = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _daftar = false;
  bool _lihat = false;

  @override
  void initState() {
    super.initState();
    // Isi otomatis dengan email yang terakhir dipakai login.
    SettingsStorage().getLastEmail().then((e) {
      if (e != null && mounted) _email.text = e;
    });
  }

  @override
  void dispose() {
    _nama.dispose();
    _nim.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_form.currentState!.validate()) return;
    final auth = context.read<AuthState>();
    final ok = _daftar
        ? await auth.register(_nama.text, _nim.text, _email.text, _pass.text)
        : await auth.login(_email.text, _pass.text);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? 'Gagal masuk.')),
      );
    }
    if (ok) {
      await SettingsStorage().setLastEmail(_email.text.trim());
    }
  }

  Future<void> _lupa() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi email yang valid dulu.')),
      );
      return;
    }
    final auth = context.read<AuthState>();
    final ok = await auth.resetKataSandi(email);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok
            ? 'Tautan reset dikirim ke $email.'
            : auth.error ?? 'Gagal mengirim tautan.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.select<AuthState, bool>((s) => s.loading);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.school,
                        size: 64, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 8),
                    Text('StudyPlanner',
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 24),
                    if (_daftar) ...[
                      TextFormField(
                        controller: _nama,
                        decoration: const InputDecoration(
                          labelText: 'Nama',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nama wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nim,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'NIM',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'NIM wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || !v.contains('@'))
                          ? 'Email tidak valid'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _pass,
                      obscureText: !_lihat,
                      decoration: InputDecoration(
                        labelText: 'Kata sandi',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(_lihat
                              ? Icons.visibility_off
                              : Icons.visibility),
                          onPressed: () => setState(() => _lihat = !_lihat),
                        ),
                      ),
                      validator: (v) => (v == null || v.length < 6)
                          ? 'Minimal 6 karakter'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: loading ? null : _kirim,
                        child: loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(_daftar ? 'Daftar' : 'Masuk'),
                      ),
                    ),
                    if (!_daftar)
                      TextButton(
                        onPressed: loading ? null : _lupa,
                        child: const Text('Lupa kata sandi?'),
                      ),
                    TextButton(
                      onPressed: loading
                          ? null
                          : () => setState(() => _daftar = !_daftar),
                      child: Text(_daftar
                          ? 'Sudah punya akun? Masuk'
                          : 'Belum punya akun? Daftar'),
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
}