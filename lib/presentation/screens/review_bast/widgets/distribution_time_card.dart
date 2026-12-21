import 'package:flutter/material.dart';

class DistributionTimeCard extends StatelessWidget {
  final String? distributionTime;
  final String deliveryType;

  const DistributionTimeCard({
    super.key,
    this.distributionTime,
    this.deliveryType = 'PBP NORMAL',
  });

  String _formatCurrentTime() {
    final now = DateTime.now();
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final monthName = months[(now.month - 1).clamp(0, 11)];
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return '${now.day} $monthName ${now.year}, $hh:$mm WITA';
  }

  ({
    String statusLabel,
    String noteText,
    Color accentColor,
    Color bgColor,
    Color borderColor,
    Color textColor,
    IconData statusIcon,
  }) _resolveStyle() {
    final upper = deliveryType.toUpperCase();

    if (upper.contains('BEDA KK') || upper.contains('BEDAKK')) {
      return (
        statusLabel: 'Perwakilan (Beda KK)',
        noteText: 'Diwakilkan → Kerabat/Tetangga Beda KK (Surat Kuasa RT/Desa)',
        accentColor: const Color(0xFF7C3AED),
        bgColor: const Color(0xFFF3E8FF),
        borderColor: const Color(0xFFD8B4FE),
        textColor: const Color(0xFF6B21A8),
        statusIcon: Icons.badge_rounded,
      );
    }

    if (upper.contains('1 KK') || upper.contains('1KK') || upper.contains('PERWAKILAN')) {
      return (
        statusLabel: 'Perwakilan (1 KK)',
        noteText: 'Diwakilkan → Anggota Keluarga dalam 1 Kartu Keluarga (KK Asli)',
        accentColor: const Color(0xFF2563EB),
        bgColor: const Color(0xFFEFF6FF),
        borderColor: const Color(0xFFBFDBFE),
        textColor: const Color(0xFF1D4ED8),
        statusIcon: Icons.family_restroom_rounded,
      );
    }

    if (upper.contains('PENGGANTI') || upper.contains('SPTJM')) {
      return (
        statusLabel: 'Pengganti SPTJM',
        noteText: 'Diubah → Penerima Pengganti (Sesuai SPTJM Kelurahan/Desa)',
        accentColor: const Color(0xFFE11D48),
        bgColor: const Color(0xFFFFF1F2),
        borderColor: const Color(0xFFFECDD3),
        textColor: const Color(0xFFBE123C),
        statusIcon: Icons.published_with_changes_rounded,
      );
    }

    if (upper.contains('KOLEKTIF') || upper.contains('3T')) {
      return (
        statusLabel: 'Kolektif Daerah 3T',
        noteText: 'Penyaluran Kolektif → Wilayah 3T via Kepala Dusun & Berita Acara BULOG',
        accentColor: const Color(0xFF059669),
        bgColor: const Color(0xFFECFDF5),
        borderColor: const Color(0xFFA7F3D0),
        textColor: const Color(0xFF047857),
        statusIcon: Icons.local_shipping_rounded,
      );
    }

    // Default: PBP NORMAL
    return (
      statusLabel: 'PBP Normal',
      noteText: 'Penyaluran Langsung → PBP Hadir Sendiri (Sesuai Undangan)',
      accentColor: const Color(0xFFD97706),
      bgColor: const Color(0xFFFEF3C7),
      borderColor: const Color(0xFFFDE68A),
      textColor: const Color(0xFFB45309),
      statusIcon: Icons.how_to_reg_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = _resolveStyle();
    final timeLabel = distributionTime ?? _formatCurrentTime();

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris 1: Waktu Distribusi
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_available_rounded, size: 16, color: Color(0xFF1E3A8A)),
                  SizedBox(width: 8),
                  Text(
                    'Waktu Distribusi',
                    style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  timeLabel,
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Baris 2: Status Subjek Penyerahan (Menyesuaikan Fitur dari Tahap Awal)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(style.statusIcon, size: 16, color: style.accentColor),
                  const SizedBox(width: 8),
                  const Text(
                    'Status Subjek',
                    style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: style.bgColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: style.borderColor),
                  ),
                  child: Text(
                    style.statusLabel,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: style.textColor),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Baris 3: Catatan Alur Penyerahan (Menyesuaikan Fitur)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: style.bgColor.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: style.borderColor),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(Icons.info_rounded, size: 14, color: style.accentColor),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    style.noteText,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: style.textColor,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
