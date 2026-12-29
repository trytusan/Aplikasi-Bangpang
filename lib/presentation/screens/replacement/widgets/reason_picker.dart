import 'package:flutter/material.dart';

class ReasonPicker extends StatelessWidget {
  final bool useMusdesData;
  final ValueChanged<bool> onToggleMusdes;
  final String selectedReason;
  final ValueChanged<String> onSelectReason;

  const ReasonPicker({
    super.key,
    required this.useMusdesData,
    required this.onToggleMusdes,
    required this.selectedReason,
    required this.onSelectReason,
  });

  static const List<String> reasons = [
    'Meninggal Dunia',
    'Alamat Tidak Ditemukan',
    'Sudah Mampu',
    'ASN',
    'TNI',
    'Polri',
  ];

  String _normalizedValue() {
    if (selectedReason == 'Meninggal') return 'Meninggal Dunia';
    if (reasons.contains(selectedReason)) return selectedReason;
    return reasons.first;
  }

  String _helperNote(String value) {
    switch (value) {
      case 'Meninggal Dunia':
        return 'Memerlukan surat keterangan kematian atau SPTJM resmi dari Desa/Kelurahan.';
      case 'Alamat Tidak Ditemukan':
        return 'Memerlukan keterangan RT/RW setempat dan SPTJM resmi Desa/Kelurahan.';
      case 'Sudah Mampu':
        return 'Pengalihan kepada warga yang lebih berhak sesuai Berita Acara & SPTJM Desa.';
      case 'ASN':
      case 'TNI':
      case 'Polri':
        return 'PBP berstatus $value tidak memenuhi syarat penerima CPP; wajib lampirkan SPTJM Desa.';
      default:
        return 'Memerlukan dokumen SPTJM resmi yang disahkan Kepala Desa/Kelurahan.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentValue = _normalizedValue();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.check_box_outlined, color: Color(0xFFD97706), size: 20),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gunakan penerima pengganti dari data cadangan resmi SPTJM Desa',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF0F172A), height: 1.25),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Daftar terdaftar pada Musdes Penetapan Tambahan',
                      style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              Switch(
                value: useMusdesData,
                activeColor: const Color(0xFFE88B00),
                activeTrackColor: const Color(0xFFFDE68A),
                onChanged: onToggleMusdes,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        RichText(
          text: const TextSpan(
            text: 'Alasan Penggantian PBP ',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
            children: [
              TextSpan(text: '* ', style: TextStyle(color: Color(0xFFE11D48))),
              TextSpan(
                text: '(Wajib Sesuai Juknis)',
                style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Dropdown Fungsional Alasan Penggantian PBP
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: currentValue,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF64748B)),
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(14),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
              items: reasons.map((reason) {
                return DropdownMenuItem<String>(
                  value: reason,
                  child: Row(
                    children: [
                      const Icon(Icons.person_pin_outlined, size: 18, color: Color(0xFFD97706)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          reason,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  onSelectReason(val);
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 8),

        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(Icons.info_outline, size: 14, color: Color(0xFF2563EB)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _helperNote(currentValue),
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: Color(0xFF1E3A8A),
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
