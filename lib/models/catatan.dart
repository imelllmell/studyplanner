class Catatan {
  final int? id;
  final String judul;
  final String isi;
  final String mataKuliah;
  final bool penting;

  const Catatan({
    this.id,
    required this.judul,
    required this.isi,
    required this.mataKuliah,
    this.penting = false,
  });

  Catatan copyWith({bool? penting}) => Catatan(
      id: id,
      judul: judul,
      isi: isi,
      mataKuliah: mataKuliah,
      penting: penting ?? this.penting);

  Map<String, Object?> toMap() => {
        'id': id,
        'judul': judul,
        'isi': isi,
        'mata_kuliah': mataKuliah,
        'penting': penting ? 1 : 0,
      };

  factory Catatan.fromMap(Map<String, Object?> m) => Catatan(
        id: m['id'] as int?,
        judul: m['judul'] as String,
        isi: m['isi'] as String,
        mataKuliah: m['mata_kuliah'] as String,
        penting: m['penting'] == 1,
      );
}
