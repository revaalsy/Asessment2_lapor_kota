
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/laporan.dart';
import 'sqlite_helper.dart';

class LaporanLoadResult {
  final List<Laporan> items;
  final bool fromLocal;

  const LaporanLoadResult({
    required this.items,
    required this.fromLocal,
  });
}

class LaporanService {
  final SupabaseClient client = Supabase.instance.client;
  final SQLiteHelper local = SQLiteHelper.instance;

  String get userId {
    final user = client.auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login');
    }

    return user.id;
  }

  Future<LaporanLoadResult> loadLaporan() async {
    final activeUser = userId;

    try {
      final response = await client
          .from('laporan')
          .select()
          .eq('user_id', activeUser)
          .order('tanggal_rawat', ascending: false);

      final items = (response as List)
          .map((e) => Laporan.fromMap(e))
          .toList();

      await local.replaceForUser(activeUser, items);

      return LaporanLoadResult(
        items: items,
        fromLocal: false,
      );
    } catch (e) {
      final items =
          await local.getLocalLaporan(activeUser);

      return LaporanLoadResult(
        items: items,
        fromLocal: true,
      );
    }
  }

  Future<void> addLaporan({
    required String judul,
    required String alamat,
    required String tanggalRawat,
    required bool selesai,
  }) async {
    await client.from('laporan').insert({
      'user_id': userId,
      'judul': judul,
      'alamat': alamat,
      'tanggal_rawat': tanggalRawat,
      'selesai': selesai,
    });

    await loadLaporan();
  }

  Future<void> updateLaporan(
    Laporan item,
  ) async {
    await client
        .from('laporan')
        .update({
          'judul': item.judul,
          'alamat': item.alamat,
          'tanggal_rawat': item.tanggalRawat,
          'selesai': item.selesai,
        })
        .eq('id', item.id)
        .eq('user_id', userId);

    await loadLaporan();
  }

  Future<void> deleteLaporan(String id) async {
    await client
        .from('laporan')
        .delete()
        .eq('id', id)
        .eq('user_id', userId);

    await loadLaporan();
  }
}
