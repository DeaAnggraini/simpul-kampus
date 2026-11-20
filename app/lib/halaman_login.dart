import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'auth_service.dart';
import 'umum/komponen.dart';

class HalamanLogin extends StatefulWidget {
  const HalamanLogin({super.key, required this.auth});
  final AuthService auth;
  @override
  State<HalamanLogin> createState() => _HalamanLoginState();
}

class _HalamanLoginState extends State<HalamanLogin> {
  final _form = GlobalKey<FormState>();
  final _nim = TextEditingController();
  final _sandi = TextEditingController();
  bool _memuat = false;
  bool _lihat = false;
  String? _galat;

  @override
  void dispose() {
    _nim.dispose();
    _sandi.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _memuat = true;
      _galat = null;
    });
    try {
      await widget.auth.masuk(_nim.text.trim(), _sandi.text);
    } on ApiGagal catch (e) {
      if (mounted) setState(() => _galat = e.pesan);
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(Icons.hub_outlined,
                          size: 56, color: t.colorScheme.primary),
                      const SizedBox(height: 16),
                      Text('Simpul Kampus',
                          style: t.textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center),
                      const SizedBox(height: 4),
                      Text('Masuk untuk melanjutkan',
                          textAlign: TextAlign.center,
                          style: t.textTheme.bodyMedium?.copyWith(
                              color: t.colorScheme.onSurfaceVariant)),
                      const SizedBox(height: 32),
                      TextFormField(
                        controller: _nim,
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.username],
                        decoration: const InputDecoration(
                          labelText: 'NIM atau NIP',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        validator: (v) => (v ?? '').trim().isEmpty
                            ? 'NIM atau NIP wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _sandi,
                        obscureText: !_lihat,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        onFieldSubmitted: (_) => _kirim(),
                        decoration: InputDecoration(
                          labelText: 'Kata sandi',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: _lihat
                                ? 'Sembunyikan sandi'
                                : 'Tampilkan sandi',
                            icon: Icon(_lihat
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined),
                            onPressed: () =>
                                setState(() => _lihat = !_lihat),
                          ),
                        ),
                        validator: (v) => (v ?? '').isEmpty
                            ? 'Kata sandi wajib diisi'
                            : null,
                      ),
                      if (_galat != null) ...[
                        const SizedBox(height: 16),
                        PitaPeringatan(_galat!),
                      ],
                      const SizedBox(height: 24),
                      FilledButton(
                        onPressed: _memuat ? null : _kirim,
                        child: _memuat
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2))
                            : const Text('Masuk'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}