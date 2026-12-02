import 'package:material_ui/material_ui.dart';

/// Palet aplikasi. Warna kecil (kuning, oranye, dst.) dipakai untuk ikon agar tidak monoton.
class Palet {
  static const biruTua = Color(0xFF0A74C9);
  static const biruMuda = Color(0xFF4DB3F0);
  static const ungu = Color(0xFF7B61FF);
  static const oranye = Color(0xFFFF8A3D);
  static const hijau = Color(0xFF22B573);
  static const kuning = Color(0xFFF5B301);
  static const pink = Color(0xFFFF6B8A);
}

/// Tombol utama bergradasi dengan bayangan (seperti tombol "Advanced Search" / "Login").
class TombolGradien extends StatelessWidget {
  const TombolGradien({super.key, required this.label, required this.onPressed, this.ikon});
  final String label;
  final VoidCallback? onPressed;
  final IconData? ikon;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(14);
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Palet.biruTua, Palet.biruMuda]),
          borderRadius: r,
          boxShadow: [
            BoxShadow(
              color: Palet.biruTua.withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: r,
            onTap: onPressed,
            child: SizedBox(
              height: 48,
              child: Center(
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (ikon != null) ...[
                    Icon(ikon, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(label,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}