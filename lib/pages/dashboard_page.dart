
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/laporan.dart';
import '../services/laporan_service.dart';
import 'laporan_list_page.dart';
import 'laporan_form_page.dart';
import 'settings_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final service = LaporanService();

  List<Laporan> items = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    refreshData();
  }

  Future<void> refreshData() async {
    try {
      final result = await service.loadLaporan();

      if (!mounted) return;

      setState(() {
        items = result.items;
        loading = false;
      });
    } catch (e) {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> logout() async {
    await Supabase.instance.client.auth.signOut();
  }

  Widget menuCard(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(icon, size: 35, color: const Color(0xFF16866A)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(subtitle),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget summaryCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 30),
              const SizedBox(height: 10),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(title, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalSelesai =
        items.where((item) => item.selesai).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lapor Kota'),
        actions: [
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: refreshData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Dashboard Pelaporan',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Selamat datang di aplikasi LaporKota.',
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                summaryCard(
                  'Total Laporan',
                  loading ? '...' : '${items.length}',
                  Icons.list_alt,
                ),

                summaryCard(
                  'Selesai Dikerjakan',
                  loading ? '...' : '$totalSelesai',
                  Icons.check_circle,
                ),
              ],
            ),

            const SizedBox(height: 20),

            menuCard(
              Icons.list_alt,
              'Daftar Laporan',
              'Lihat seluruh data Laporan ',
              () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LaporanListPage(),
                  ),
                );
                refreshData();
              },
            ),

            menuCard(
              Icons.add_circle,
              'Tambah Laporan',
              'Tambahkan laporan baru',
              () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LaporanFormPage(),
                  ),
                );
                refreshData();
              },
            ),

            menuCard(
              Icons.settings,
              'Pengaturan',
              'Atur tema aplikasi',
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SettingsPage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}