class UserProfile {
  final String nama;
  final String nim;
  final String email;
  final int umur;
  final String status;
  final String telepon;

  const UserProfile({
    required this.nama,
    this.nim = '',
    required this.email,
    this.umur = 18,
    this.status = 'Mahasiswa',
    this.telepon = '',
  });

  UserProfile copyWith({
    String? nama,
    String? nim,
    String? email,
    int? umur,
    String? status,
    String? telepon,
  }) {
    return UserProfile(
      nama: nama ?? this.nama,
      nim: nim ?? this.nim,
      email: email ?? this.email,
      umur: umur ?? this.umur,
      status: status ?? this.status,
      telepon: telepon ?? this.telepon,
    );
  }

  Map<String, Object?> toMap() => {
        'nama': nama,
        'nim': nim,
        'email': email,
        'umur': umur,
        'status': status,
        'telepon': telepon,
      };

  factory UserProfile.fromMap(Map<String, Object?> map) {
    final rawUmur = map['umur'];
    final umurParsed = switch (rawUmur) {
      int v => v,
      num v => v.toInt(),
      String v => int.tryParse(v) ?? 18,
      _ => 18,
    };

    return UserProfile(
      nama: (map['nama'] as String?) ?? 'Mahasiswa',
      nim: (map['nim'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      umur: umurParsed,
      status: (map['status'] as String?)?.isNotEmpty == true
          ? map['status'] as String
          : 'Mahasiswa',
      telepon: (map['telepon'] as String?) ?? '',
    );
  }
}