class Jadwal {
  final int? id;
  final String mataKuliah, hari, jam, ruang;

  const Jadwal({
    this.id,
    required this.mataKuliah,
    required this.hari,
    required this.jam,
    required this.ruang,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'mata_kuliah': mataKuliah,
        'hari': hari,
        'jam': jam,
        'ruang': ruang,
      };

  factory Jadwal.fromMap(Map<String, Object?> m) => Jadwal(
        id: m['id'] as int?,
        mataKuliah: m['mata_kuliah'] as String,
        hari: m['hari'] as String,
        jam: m['jam'] as String,
        ruang: m['ruang'] as String,
      );
}
