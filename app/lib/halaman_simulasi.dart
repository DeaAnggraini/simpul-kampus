import 'package:material_ui/material_ui.dart';

import 'kelulusan.dart';
import 'pemuat_data.dart';
import 'simulasi_ip.dart';
import 'umum/komponen.dart';

class HalamanSimulasi extends StatelessWidget {
  const HalamanSimulasi({super.key, required this.repo});
  final KelulusanRepository repo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Simulasi IP Target')),
      body: PemuatData<Kelulusan>(
        ambil: repo.ambil,
        builder: (context, k) => _IsiSimulasi(data: k),
      ),
    );
  }
}

class _IsiSimulasi extends StatefulWidget {
  const _IsiSimulasi({required this.data});
  final Kelulusan data;
  @override
  State<_IsiSimulasi> createState() => _IsiSimulasiState();
}

class _IsiSimulasiState extends State<_IsiSimulasi> {
  final _target = TextEditingController(text: '3,50');

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  double? get _nilaiTarget {
    final n = double.tryParse(_target.text.trim().replaceAll(',', '.'));
    return (n == null || n < 0 || n > 4) ? null : n;
  }

  String _teksHasil(HasilSimulasi h) => switch (h.status) {
    StatusSimulasi.tanpaSisa =>
      'Semua SKS target sudah bernilai, IPK tidak dapat diubah lagi.',
    StatusSimulasi.sudahTercapai =>
      'Target sudah pasti tercapai. Nilai berapa pun pada sisa SKS tidak menurunkan IPK di bawah target.',
    StatusSimulasi.mustahil =>
      'Target tidak dapat dicapai. Dibutuhkan rata-rata IPS ${h.ipsDibutuhkan.toStringAsFixed(2)}, padahal nilai tertinggi 4,00.',
    StatusSimulasi.mungkin =>
      'Dibutuhkan rata-rata IPS ${h.ipsDibutuhkan.toStringAsFixed(2)} pada sisa ${h.sksSisa} SKS.\n'
          'Contoh komposisi nilai ${h.komposisi}.',
  };

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final w = Theme.of(context).colorScheme;
    final t = Theme.of(context);
    final target = _nilaiTarget;
    final hasil = target == null
        ? null
        : hitungSimulasi(
            ipkSaatIni: d.ipk,
            sksBernilai: d.sksBernilai,
            sksTarget: d.sksTarget,
            ipkTarget: target,
          );
    final gagal = hasil?.status == StatusSimulasi.mustahil;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        RingkasanAngka(
          item: [
            (d.ipk.toStringAsFixed(2), 'IPK saat ini'),
            ('${d.sksBernilai}/${d.sksTarget}', 'SKS bernilai'),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _target,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'IPK target (0,00 sampai 4,00)',
            prefixIcon: const Icon(Icons.flag_outlined),
            errorText: target == null ? 'Masukkan angka 0 sampai 4' : null,
          ),
        ),
        const SizedBox(height: 16),
        if (hasil != null)
          Card(
            color: gagal ? w.errorContainer : w.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    gagal ? Icons.warning_amber_rounded : Icons.insights,
                    color: gagal
                        ? w.onErrorContainer
                        : w.onSecondaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _teksHasil(hasil),
                      style: TextStyle(
                        color: gagal
                            ? w.onErrorContainer
                            : w.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        Text(
          'Bobot nilai A 4, B 3, C 2, D 1, E 0. Hitungan mengandaikan seluruh SKS target ditempuh.',
          style: t.textTheme.bodySmall?.copyWith(color: w.onSurfaceVariant),
        ),
      ],
    );
  }
}