
import 'package:flutter/material.dart';

import '../models/laporan.dart';
import '../services/laporan_service.dart';
import 'laporan_form_page.dart';

class LaporanListPage extends StatefulWidget {
  const LaporanListPage({super.key});

  @override
  State<LaporanListPage> createState() =>
      _LaporanListPageState();
}

class _LaporanListPageState extends State<LaporanListPage> {
  final service = LaporanService();

  List<Laporan> items = [];
  bool loading = true;
  bool fromLocal = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Mengambil data laporan
  Future<void> loadData() async {
    if (!mounted) return;

    setState(() {
      loading = true;
    });

    try {
      final result = await service.loadLaporan();

      if (!mounted) return;

      setState(() {
        items = result.items;
        fromLocal = result.fromLocal;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat data: $e'),
        ),
      );
    }
  }

  // Menghapus laporan
  Future<void> deleteData(Laporan item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: Text(
            'Apakah kamu yakin ingin menghapus ${item.judul}?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(context, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    try {
      await service.deleteLaporan(item.id);

      if (!mounted) return;

      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data berhasil dihapus'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus: $e'),
        ),
      );
    }
  }

  // Mengubah laporan
  Future<void> editData(Laporan item) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LaporanFormPage(item: item),
      ),
    );

    if (!mounted) return;

    await loadData();
  }

  // Menambahkan laporan
  Future<void> addData() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LaporanFormPage(),
      ),
    );

    if (!mounted) return;

    await loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Laporan'),
        actions: [
          IconButton(
            onPressed: loadData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),

      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Mode offline
                  if (fromLocal)
                    const Card(
                      child: ListTile(
                        leading: Icon(Icons.cloud_off),
                        title: Text('Mode Offline'),
                        subtitle: Text(
                          'Data ditampilkan dari penyimpanan SQLite.',
                        ),
                      ),
                    ),

                  // Data kosong
                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(30),
                      child: Center(
                        child: Text(
                          'Belum ada data laporan.',
                        ),
                      ),
                    ),

                  // Daftar laporan
                  ...items.map((item) {
                    return Card(
                      margin: const EdgeInsets.only(
                        bottom: 12,
                      ),
                      child: ListTile(
                        leading: Icon(
                          item.selesai
                              ? Icons.check_circle
                              : Icons.pending_actions,
                          color: item.selesai
                              ? Colors.green
                              : Colors.orange,
                        ),

                        title: Text(item.judul),

                        subtitle: Text(
                          '${item.alamat}\n'
                          '${item.tanggalRawat}\n'
                          '${item.selesai ? "Sudah Dirawat" : "Belum Selesai"}',
                        ),

                        isThreeLine: true,

                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              editData(item);
                            } else if (value == 'delete') {
                              deleteData(item);
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('Ubah'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Hapus'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: addData,
        child: const Icon(Icons.add),
      ),
    );
  }
}
