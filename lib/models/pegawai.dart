class Pegawai {
  final String id;
  final String fullname;
  final String email;
  final String noHp;
  final String alamat;
  final String tglLahir;
  final String jabatan;
  final String gambarUrl;

  Pegawai({
    required this.id,
    required this.fullname,
    required this.email,
    required this.noHp,
    required this.alamat,
    required this.tglLahir,
    required this.jabatan,
    required this.gambarUrl,
  });

  factory Pegawai.fromJson(Map<String, dynamic> json) {
    return Pegawai(
      id: json['id'],
      fullname: json['fullname'],
      email: json['email'],
      noHp: json['no_hp'],
      alamat: json['alamat'],
      tglLahir: json['tgl_lahir'],
      jabatan: json['jabatan'],
      gambarUrl: json['gambar_url'] ?? '',
    );
  }
}
