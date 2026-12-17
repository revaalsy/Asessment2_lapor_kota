import 'package:flutter/material.dart';
import '../models/laporan.dart';
import '../services/Laporan_service.dart';

class LaporanFormPage extends StatefulWidget {
  final Laporan? item;

  const LaporanFormPage({
    super.key,
    this.item,
  });

  @override
  State<LaporanFormPage> createState() =>
      _LaporanFormPageState();
}

class _LaporanFormPageState
    extends State<LaporanFormPage> {

  final formKey = GlobalKey<FormState>();

  final judulController = TextEditingController();
  final alamatController = TextEditingController();

  final service = LaporanService();

  DateTime? tanggal;
  bool selesai = false;
  bool loading = false;

  bool get isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();

    if (widget.item != null) {
      judulController.text = widget.item!.judul;
      alamatController.text = widget.item!.alamat;
      tanggal = DateTime.tryParse(
        widget.item!.tanggalRawat,
      );
      selesai = widget.item!.selesai;
    }
  }

  @override
  void dispose() {
    judulController.dispose();
    alamatController.dispose();
    super.dispose();
  }

  Future<void> pilihTanggal() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: tanggal ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (selected != null) {
      setState(() {
        tanggal = selected;
      });
    }
  }

  Future<void> simpanData() async {
    if (!formKey.currentState!.validate()) return;

    if (tanggal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tanggal rawat wajib dipilih'),
        ),
      );
      return;
    }

    setState(() => loading = true);

    final tanggalFormat =
        '${tanggal!.year.toString().padLeft(4, '0')}-'
        '${tanggal!.month.toString().padLeft(2, '0')}-'
        '${tanggal!.day.toString().padLeft(2, '0')}';

    try {
      if (isEdit) {
        final old = widget.item!;

        await service.updateLaporan(
          Laporan(
            id: old.id,
            userId: old.userId,
            judul: judulController.text.trim(),
            alamat: alamatController.text.trim(),
            tanggalRawat: tanggalFormat,
            selesai: selesai,
          ),
        );
      } else {
        await service.addLaporan(
          judul: judulController.text.trim(),
          alamat: alamatController.text.trim(),
          tanggalRawat: tanggalFormat,
          selesai: selesai,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEdit
                ? 'Data berhasil diubah'
                : 'Data berhasil ditambahkan',
          ),
        ),
      );

      Navigator.pop(context, true);

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan data: $e'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit ? 'Ubah Laporan' : 'Tambah Laporan',
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),

        child: Form(
          key: formKey,

          child: Column(
            children: [

              TextFormField(
                controller: judulController,
                decoration: const InputDecoration(
                  labelText: 'Judul Laporan',
                  hintText: 'Contoh: Pengaduan Jalan Rusak',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Laporan wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: alamatController,
                decoration: const InputDecoration(
                  labelText: 'Lokasi / Alamat Kecamatan',
                  hintText: 'Contoh: Taman Kota',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Alamat wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.calendar_month),
                  title: const Text('Tanggal Rawat'),
                  subtitle: Text(
                    tanggal == null
                        ? 'Belum memilih tanggal'
                        : '${tanggal!.day}/'
                          '${tanggal!.month}/'
                          '${tanggal!.year}',
                  ),
                  trailing: const Icon(Icons.date_range),
                  onTap: pilihTanggal,
                ),
              ),

              const SizedBox(height: 12),

              SwitchListTile(
                title: const Text('Sudah selesai dirawat'),
                subtitle: const Text(
                  'Aktifkan jika kegiatan sudah selesai',
                ),
                value: selesai,
                onChanged: (value) {
                  setState(() {
                    selesai = value;
                  });
                },
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: loading ? null : simpanData,
                  icon: const Icon(Icons.save),
                  label: Text(
                    loading ? 'Menyimpan...' : 'Simpan Data',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
