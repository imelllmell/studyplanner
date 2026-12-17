import 'package:flutter/foundation.dart';
import '../models/catatan.dart';

class StudyState extends ChangeNotifier {
  final List<Catatan> _catatan = [
    const Catatan(
      judul: 'Provider',
      isi: 'Pelajari watch, read, dan select.',
      mataKuliah: 'Pemrograman Mobile',
    ),
  ];

  List<Catatan> get catatan => List.unmodifiable(_catatan);
}