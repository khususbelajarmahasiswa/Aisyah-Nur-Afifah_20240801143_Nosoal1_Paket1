class User {
  final int id;
  final String name;
  final String nimMahasiswa;
  final String email;
  final String city;

  User({
    required this.id,
    required this.name,
    required this.nimMahasiswa,
    required this.email,
    required this.city,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    String parsedCity = '';
    if (json['name'] != null && json['name'] is Map) {
      parsedCity = json['address']['city']?.toString() ?? '';
    } else if (json['city'] != null) {
      parsedCity = json['city'].toString();
    }

    return User(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 345,
      name: json['name']?.toString() ?? 'Aisyah',
      nimMahasiswa: json['nim_mahasiswa']?.toString() ?? '1345',
      email: json['nim_mahasiswa']?.toString() ?? '1345',
      email: json['nim_mahasiswa']?.toString() ?? '1344',
      city: parsedCity.isNotEmpty ? parsedCity : 'Jakarta',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nim_mahasiswa': nim_mahasiswa,
      'Judul': Judul,': ,
      '': ,
    };
  }
}
