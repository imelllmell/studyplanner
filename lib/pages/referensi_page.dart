import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ReferensiPage extends StatelessWidget {
  const ReferensiPage({super.key});

  static const Color biru = Color.fromARGB(255, 155, 156, 217);

  final List<Map<String, dynamic>> referensi = const [
    {
      'judul': 'Google Scholar',
      'deskripsi': 'Mencari artikel ilmiah, jurnal, dan penelitian.',
      'ikon': Icons.school,
      'url': 'https://scholar.google.com/',
    },
    {
      'judul': 'GARUDA',
      'deskripsi': 'Portal pencarian publikasi ilmiah Indonesia.',
      'ikon': Icons.menu_book,
      'url': 'https://garuda.kemdikbud.go.id/',
    },
    {
      'judul': 'Perpusnas',
      'deskripsi': 'Mengakses koleksi dan layanan perpustakaan nasional.',
      'ikon': Icons.local_library,
      'url': 'https://www.perpusnas.go.id/',
    },
    {
      'judul': 'Khan Academy',
      'deskripsi': 'Belajar berbagai materi melalui pembelajaran online.',
      'ikon': Icons.lightbulb_outline,
      'url': 'https://www.khanacademy.org/',
    },
  ];

  Future<void> _bukaReferensi(
    BuildContext context,
    String url,
  ) async {
    final uri = Uri.parse(url);

    try {
      final berhasil = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!berhasil && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka website'),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuka website: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Referensi Belajar'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.menu_book,
                    size: 36,
                    color: biru,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Referensi Mahasiswa',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Temukan berbagai sumber belajar untuk '
                    'membantu kegiatan perkuliahan dan pengerjaan tugas.',
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Text(
            'SUMBER BELAJAR',
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          ...referensi.map((item) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: biru.withValues(alpha: 0.2),
                  child: Icon(
                    item['ikon'] as IconData,
                    color: warna.primary,
                  ),
                ),
                title: Text(
                  item['judul'] as String,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  item['deskripsi'] as String,
                ),
                trailing: const Icon(Icons.open_in_new),
                onTap: () {
                  _bukaReferensi(
                    context,
                    item['url'] as String,
                  );
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}
