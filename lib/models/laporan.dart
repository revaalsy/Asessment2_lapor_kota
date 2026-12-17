class Laporan {
  final String id;
  final String userId;
  final String judul;
  final String alamat;
  final String tanggalRawat;
  final bool selesai;

  const Laporan({
    required this.id,
    required this.userId,
    required this.judul,
    required this.alamat,
    required this.tanggalRawat,
    required this.selesai,
  });

  factory Laporan.fromMap(Map<String, dynamic> map) {
    return Laporan(
      id: map['id'].toString(),
      userId: map['user_id'].toString(),
      judul: map['judul'] ?? '',
      alamat: map['alamat'] ?? '',
      tanggalRawat: map['tanggal_rawat'].toString(),
      selesai: map['selesai'] == true ||
          map['selesai'] == 1,
    );
  }

  Map<String, dynamic> toSQLiteMap() {
    return {
      'id': id,
      'user_id': userId,
      'judul': judul,
      'alamat': alamat,
      'tanggal_rawat': tanggalRawat,
      'selesai': selesai ? 1 : 0,
    };
  }
}