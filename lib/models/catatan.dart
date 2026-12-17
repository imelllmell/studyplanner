class Catatan {
  final String judul;
  final String isi;
  final String mataKuliah;
  final bool penting;

  const Catatan({
    required this.judul,
    required this.isi,
    required this.mataKuliah,
    this.penting = false,
  });
}