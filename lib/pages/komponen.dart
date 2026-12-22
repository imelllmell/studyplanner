import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Dialog konfirmasi sebelum menghapus data.
Future<bool> konfirmasiHapus(BuildContext context, String nama) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Hapus data?'),
      content: Text('"$nama" akan dihapus.'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus')),
      ],
    ),
  );
  return hasil ?? false;
}

/// Tampilan saat daftar kosong.
class KosongView extends StatelessWidget {
  const KosongView({super.key, required this.ikon, required this.teks});
  final IconData ikon;
  final String teks;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(ikon, size: 64, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 8),
          Text(teks),
        ]),
      );
}

/// Header halaman: rata kiri, tebal, tanpa warna latar.
AppBar headerBar(BuildContext context, String judul) => AppBar(
      title: Text(judul,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
      centerTitle: false,
      backgroundColor: Colors.transparent,
      foregroundColor: Theme.of(context).colorScheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: Theme.of(context).brightness == Brightness.light
    ? SystemUiOverlayStyle.dark
    : SystemUiOverlayStyle.light,
    );

/// Chip pilihan yang terisi warna utama saat dipilih.
Widget pilihanChip(BuildContext context, String label, bool dipilih, VoidCallback onTap) {
  final w = Theme.of(context).colorScheme;
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: ChoiceChip(
      label: Text(label,
          style: TextStyle(
              fontWeight: FontWeight.w600, color: dipilih ? w.onPrimary : null)),
      selected: dipilih,
      selectedColor: w.primary,
      showCheckmark: false,
      onSelected: (_) => onTap(),
    ),
  );
}

/// Label kecil berlatar warna, mis. nama mata kuliah.
Widget tagPill(BuildContext context, String teks) {
  final w = Theme.of(context).colorScheme;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
        color: w.primaryContainer, borderRadius: BorderRadius.circular(8)),
    child: Text(teks,
        style: TextStyle(
            color: w.onPrimaryContainer, fontSize: 12, fontWeight: FontWeight.bold)),
  );
}
