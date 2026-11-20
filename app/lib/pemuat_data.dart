import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'umum/status.dart';

class PemuatData<T> extends StatefulWidget {
  const PemuatData({super.key, required this.ambil, required this.builder});
  final Future<T> Function() ambil;
  final Widget Function(BuildContext context, T data) builder;
  @override
  State<PemuatData<T>> createState() => _PemuatDataState<T>();
}

class _PemuatDataState<T> extends State<PemuatData<T>> {
  T? _data;
  bool _punyaData = false;
  bool _memuat = true;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final d = await widget.ambil();
      if (!mounted) return;
      setState(() {
        _data = d;
        _punyaData = true;
        _galat = null;
      });
    } catch (e) {
      if (!mounted) return;
      // Bila muat ulang gagal tetapi data lama ada, data lama tetap tampil
      if (!_punyaData) {
        setState(() => _galat = e is ApiGagal ? e.pesan : 'Terjadi kesalahan.');
      }
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  void _ulang() {
    setState(() {
      _memuat = true;
      _galat = null;
    });
    _muat();
  }

  @override
  Widget build(BuildContext context) {
    if (_punyaData) {
      return RefreshIndicator(
        onRefresh: _muat,
        child: widget.builder(context, _data as T),
      );
    }
    if (_memuat) return const StatusMemuat();
    return StatusGalat(pesan: _galat ?? 'Data tidak tersedia.', onCoba: _ulang);
  }
}