import 'package:flutter/material.dart';
import '../../widgets/common/custom_app_bar.dart';
import 'widgets/donut_chart.dart';
import 'widgets/location_card.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  String _selectedVillage = 'Banjar Bali, Buleleng';
  String _selectedRegency = 'KAB. BULELENG, BALI';

  void _chooseLocation() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih Titik Lokasi Bagi',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pilih desa / kelurahan penugasan penyaluran beras bantuan.',
              style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 14),
            _locationTile(
              'Banjar Bali, Buleleng',
              'KAB. BULELENG, BALI • Kuota 48 KPM (Aktif)',
              isSelected: _selectedVillage.startsWith('Banjar Bali'),
              onTap: () {
                Navigator.pop(ctx);
                setState(() {
                  _selectedVillage = 'Banjar Bali, Buleleng';
                  _selectedRegency = 'KAB. BULELENG, BALI';
                });
              },
            ),
            _locationTile(
              'Kaliuntu, Buleleng',
              'KAB. BULELENG, BALI • Kuota 62 KPM',
              isSelected: _selectedVillage.startsWith('Kaliuntu'),
              onTap: () {
                Navigator.pop(ctx);
                setState(() {
                  _selectedVillage = 'Kaliuntu, Buleleng';
                  _selectedRegency = 'KAB. BULELENG, BALI';
                });
              },
            ),
            _locationTile(
              'Temukus, Banjar',
              'KAB. BULELENG, BALI • Kuota 55 KPM',
              isSelected: _selectedVillage.startsWith('Temukus'),
              onTap: () {
                Navigator.pop(ctx);
                setState(() {
                  _selectedVillage = 'Temukus, Banjar';
                  _selectedRegency = 'KAB. BULELENG, BALI';
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _locationTile(String title, String subtitle, {required bool isSelected, required VoidCallback onTap}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: isSelected ? const Color(0xFFD1FAE5) : const Color(0xFFEFF6FF),
        child: Icon(Icons.location_on, color: isSelected ? const Color(0xFF059669) : const Color(0xFF1E3A8A), size: 18),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 10)),
      trailing: isSelected ? const Icon(Icons.check, color: Color(0xFF059669)) : null,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const CustomAppBar(
        title: 'Laporan Distribusi Beras',
        subtitle: 'Realisasi Penyaluran CPP Titik Bagi',
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 28).clamp(0, double.infinity),
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LocationCard(
                        village: _selectedVillage,
                        regency: _selectedRegency,
                        onTap: _chooseLocation,
                      ),
                      const SizedBox(height: 14),
                      const Expanded(
                        child: DonutChart(expandToFill: true),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
