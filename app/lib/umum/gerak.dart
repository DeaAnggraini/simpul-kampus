import 'dart:ui' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';

/// Judul yang muncul kata demi kata mengikuti scroll (mirip ScrollTrigger scrub).
class JudulKata extends StatefulWidget {
  const JudulKata(this.teks, {super.key, this.gaya});
  final String teks;
  final TextStyle? gaya;
  @override
  State<JudulKata> createState() => _JudulKataState();
}

class _JudulKataState extends State<JudulKata> {
  ScrollPosition? _pos;

  @override
  void initState() {
    super.initState();
    // Setelah frame pertama posisi di layar baru diketahui
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pos?.removeListener(_ubah);
    _pos = Scrollable.maybeOf(context)?.position;
    _pos?.addListener(_ubah);
  }

  @override
  void dispose() {
    _pos?.removeListener(_ubah);
    super.dispose();
  }

  void _ubah() => setState(() {});

  /// 0 = baru masuk dari bawah layar, 1 = sudah naik cukup jauh
  double _progres() {
    if (MediaQuery.disableAnimationsOf(context)) return 1;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return 0;
    final atas = box.localToGlobal(Offset.zero).dy;
    final tinggi = MediaQuery.sizeOf(context).height;
    return ((tinggi * 0.92 - atas) / (tinggi * 0.35)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final dasar = widget.gaya ?? Theme.of(context).textTheme.titleLarge!;
    final warna = dasar.color ?? Theme.of(context).colorScheme.onSurface;
    final kata = widget.teks.split(' ');
    final p = _progres();
    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < kata.length; i++)
            TextSpan(
              text: i == kata.length - 1 ? kata[i] : '${kata[i]} ',
              style: dasar.copyWith(
                color: warna.withValues(alpha: (p * kata.length - i).clamp(0.0, 1.0) * 0.85 + 0.15 * (p > 0 ? 1 : 0)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Animasi masuk card: memudar + naik sedikit, bertahap menurut urutan. Hanya sekali.
extension MasukKartu on Widget {
  Widget masuk([int urutan = 0]) {
    final tunda = 60 * urutan.clamp(0, 8);
    final total = 350 + tunda;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(tunda / total, 1, curve: Curves.easeOut),
      builder: (_, v, anak) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, (1 - v) * 16), child: anak),
      ),
      child: this,
    );
  }
}

/// Card membesar saat hover (mouse) dan mengecil saat ditekan (sentuh).
class KartuGerak extends StatefulWidget {
  const KartuGerak({super.key, required this.child});
  final Widget child;
  @override
  State<KartuGerak> createState() => _KartuGerakState();
}

class _KartuGerakState extends State<KartuGerak> {
  bool _hover = false, _tekan = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hover = true),
    onExit: (_) => setState(() => _hover = false),
    child: Listener(
      onPointerDown: (_) => setState(() => _tekan = true),
      onPointerUp: (_) => setState(() => _tekan = false),
      onPointerCancel: (_) => setState(() => _tekan = false),
      child: AnimatedScale(
        scale: _tekan ? 0.98 : (_hover ? 1.02 : 1),
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    ),
  );
}

class GulirHalus extends MaterialScrollBehavior {
  const GulirHalus();
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}