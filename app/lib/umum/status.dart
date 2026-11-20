import 'package:material_ui/material_ui.dart';

class StatusMemuat extends StatelessWidget {
  const StatusMemuat({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class StatusKosong extends StatelessWidget {
  const StatusKosong({
    super.key,
    required this.ikon,
    required this.judul,
    this.saran,
  });
  final IconData ikon;
  final String judul;
  final String? saran;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 64, color: t.colorScheme.outline),
            const SizedBox(height: 16),
            Text(judul, style: t.textTheme.titleMedium,
                textAlign: TextAlign.center),
            if (saran != null) ...[
              const SizedBox(height: 8),
              Text(saran!,
                  textAlign: TextAlign.center,
                  style: t.textTheme.bodyMedium
                      ?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            ],
          ],
        ),
      ),
    );
  }
}

class StatusGalat extends StatelessWidget {
  const StatusGalat({super.key, required this.pesan, required this.onCoba});
  final String pesan;
  final VoidCallback onCoba;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_outlined, size: 64, color: t.colorScheme.error),
            const SizedBox(height: 16),
            Text(pesan, textAlign: TextAlign.center,
                style: t.textTheme.bodyLarge),
            const SizedBox(height: 16),
            SizedBox(
              width: 200,
              child: FilledButton.tonal(
                  onPressed: onCoba, child: const Text('Coba lagi')),
            ),
          ],
        ),
      ),
    );
  }
}