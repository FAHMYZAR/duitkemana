class User {
  final int id;
  final String nama;
  final String email;

  const User({required this.id, required this.nama, required this.email});

  factory User.fromJson(Map<String, dynamic> j) => User(
        id: (j['id'] as num?)?.toInt() ?? 0,
        nama: j['nama']?.toString() ?? '',
        email: j['email']?.toString() ?? '',
      );
}
