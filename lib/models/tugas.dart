class Tugas {
  final int? id;
  final String judul;
  final DateTime tenggat;
  final bool selesai;

  const Tugas({
    this.id,
    required this.judul,
    required this.tenggat,
    this.selesai = false,
  });

  Map<String, Object?> toMap() => {
    'id': id,
    'judul': judul,
    'tenggat': tenggat.toIso8601String(),
    'selesai': selesai ? 1 : 0,
  };

  factory Tugas.fromMap(Map<String, Object?> m) => Tugas(
    id: m['id'] as int?,
    judul: m['judul'] as String,
    tenggat: DateTime.parse(m['tenggat'] as String),
    selesai: m['selesai'] == 1,
  );
}
