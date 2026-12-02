import 'package:material_ui/material_ui.dart';
import 'gerak.dart';

/// Kartu satu baris: judul, keterangan kecil, elemen kanan opsional.
class KartuBaris extends StatelessWidget {
  const KartuBaris({
    super.key,
    required this.judul,
    this.sub,
    this.trailing,
    this.onTap,
  });
  final String judul;
  final String? sub;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => KartuGerak(
        child: Card(
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            title: Text(judul),
            subtitle: sub == null ? null : Text(sub!),
            trailing: trailing,
            onTap: onTap,
          ),
        ),
      );
}

/// Lencana nilai huruf. Warna dari tema, jadi aman di mode gelap.
class LencanaNilai extends StatelessWidget {
  const LencanaNilai(this.grade, {super.key});
  final String grade;

  @override
  Widget build(BuildContext context) {
    final w = Theme.of(context).colorScheme;
    final g = grade.trim().toUpperCase();
    final awal = g.isEmpty ? '' : g[0];
    final (bg, fg) = switch (awal) {
      'A' => (w.primaryContainer, w.onPrimaryContainer),
      'B' => (w.secondaryContainer, w.onSecondaryContainer),
      'C' => (w.tertiaryContainer, w.onTertiaryContainer),
      'D' || 'E' => (w.errorContainer, w.onErrorContainer),
      _ => (w.surface, w.onSurfaceVariant),
    };
    return Container(
      constraints: const BoxConstraints(minWidth: 40),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(g.isEmpty ? '-' : g,
          textAlign: TextAlign.center,
          style: TextStyle(color: fg, fontWeight: FontWeight.bold)),
    );
  }
}

/// Deretan angka besar: IPK, SKS, semester.
class RingkasanAngka extends StatelessWidget {
  const RingkasanAngka({super.key, required this.item});
  final List<(String nilai, String label)> item;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Card(
      color: t.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        child: Row(
          children: [
            for (final (nilai, label) in item)
              Expanded(
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(nilai,
                          style: t.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: t.colorScheme.onPrimaryContainer)),
                    ),
                    const SizedBox(height: 4),
                    Text(label,
                        style: t.textTheme.labelMedium?.copyWith(
                            color: t.colorScheme.onPrimaryContainer)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Pita peringatan (bentrok jadwal, dsb.).
class PitaPeringatan extends StatelessWidget {
  const PitaPeringatan(this.pesan, {super.key});
  final String pesan;

  @override
  Widget build(BuildContext context) {
    final w = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: w.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: w.onErrorContainer),
          const SizedBox(width: 12),
          Expanded(
              child: Text(pesan, style: TextStyle(color: w.onErrorContainer))),
        ],
      ),
    );
  }
}

/// Aksi cepat: ikon bulat + label. Pakai 4 buah dalam satu Row.
class AksiCepat extends StatelessWidget {
  const AksiCepat({
    super.key,
    required this.ikon,
    required this.label,
    required this.onTap,
    this.warna,
  });
  final IconData ikon;
  final String label;
  final VoidCallback onTap;
  final Color? warna;

  @override
  Widget build(BuildContext context) {
    final w = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: warna?.withValues(alpha: 0.16) ?? w.secondaryContainer,
              child: Icon(ikon, color: warna ?? w.onSecondaryContainer),
            ),
            const SizedBox(height: 6),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}

/// Batang sederhana untuk riwayat IP (tanpa paket tambahan).
class BatangIp extends StatelessWidget {
  const BatangIp({super.key, required this.label, required this.nilai});
  final String label;
  final double nilai;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(width: 96, child: Text(label)),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                    value: (nilai / 4).clamp(0, 1).toDouble(), minHeight: 12),
              ),
            ),
            const SizedBox(width: 12),
            Text(nilai.toStringAsFixed(2),
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      );
}

/// Lingkaran foto; bila tidak ada foto, tampil inisial nama.
class AvatarProfil extends StatelessWidget {
  const AvatarProfil({super.key, required this.nama, this.foto, this.radius = 28});
  final String nama;
  final ImageProvider? foto;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final w = Theme.of(context).colorScheme;
    final kata = nama.trim().split(RegExp(r'\s+')).where((k) => k.isNotEmpty);
    final inisial = kata.take(2).map((k) => k[0].toUpperCase()).join();
    return CircleAvatar(
      radius: radius,
      backgroundColor: w.primary,
      foregroundColor: w.onPrimary,
      backgroundImage: foto,
      // Bila gambar gagal dimuat, inisial tetap tampil di bawahnya.
      onBackgroundImageError: foto == null ? null : (_, _) {},
      child: Text(inisial.isEmpty ? '?' : inisial,
          style: TextStyle(fontSize: radius * 0.7, fontWeight: FontWeight.bold)),
    );
  }
}

/// Satu kartu berisi banyak baris dengan garis pemisah (lebih rapi daripada kartu bertumpuk).
class KartuDaftar extends StatelessWidget {
  const KartuDaftar({super.key, required this.anak, this.kosong});
  final List<Widget> anak;
  final String? kosong;

  @override
  Widget build(BuildContext context) => KartuGerak(
        child: Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: anak.isEmpty
              ? ListTile(title: Text(kosong ?? '-'))
              : Column(children: [
                  for (var i = 0; i < anak.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, indent: 16, endIndent: 16),
                    anak[i],
                  ],
                ]),
        ),
      );
}

/// Judul bagian + tautan "Lihat semua" opsional.
class JudulBagian extends StatelessWidget {
  const JudulBagian(this.judul, {super.key, this.aksi, this.onAksi});
  final String judul;
  final String? aksi;
  final VoidCallback? onAksi;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 24, 0, 8),
        child: Row(children: [
          Expanded(
              child: JudulKata(judul,
                  gaya: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600))),
          if (aksi != null) TextButton(onPressed: onAksi, child: Text(aksi!)),
        ]),
      );
}