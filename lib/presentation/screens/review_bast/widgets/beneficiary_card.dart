import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../widgets/common/banpang_image.dart';

class BeneficiaryCard extends StatelessWidget {
  final String nama;
  final String nik;
  final String noKk;
  final String alamat;
  final String jenis;
  final bool isPengganti;
  final bool isKolektif;
  final String? replacedName;
  final String ricePhotoUrl;
  final String sptjmPhotoUrl;
  final String? kolektifVerificationPhotoUrl;
  final VoidCallback? onTapKolektifCamera;
  final VoidCallback? onTapKolektifPreview;
  final VoidCallback? onTapRicePhoto;
  final VoidCallback? onTapSptjmPhoto;

  const BeneficiaryCard({
    super.key,
    this.nama = 'LUH SUMANTRI ARYANI',
    this.nik = '5108065209840002',
    this.noKk = '5108061204090011',
    this.alamat = 'Banjar Dinas Bale Agung, RT 02 / RW 01, Banjar Bali, Buleleng, Bali',
    this.jenis = 'PBP NORMAL',
    this.isPengganti = false,
    this.isKolektif = false,
    this.replacedName,
    this.ricePhotoUrl = 'assets/images/contoh_penerima_beras.jpg',
    this.sptjmPhotoUrl = 'assets/images/contoh_ktp.jpg',
    this.kolektifVerificationPhotoUrl,
    this.onTapKolektifCamera,
    this.onTapKolektifPreview,
    this.onTapRicePhoto,
    this.onTapSptjmPhoto,
  });

  String _statusChipLabel() {
    final upper = jenis.toUpperCase();
    if (isPengganti || upper.contains('PENGGANTI') || upper.contains('SPTJM')) {
      return 'Pengganti SPTJM';
    }
    if (isKolektif || upper.contains('KOLEKTIF') || upper.contains('3T')) {
      return 'Kolektif Daerah 3T';
    }
    if (upper.contains('BEDA KK') || upper.contains('BEDAKK')) {
      return 'Perwakilan (Beda KK)';
    }
    if (upper.contains('1 KK') || upper.contains('1KK') || upper.contains('PERWAKILAN')) {
      return 'Perwakilan (1 KK)';
    }
    return 'PBP Normal';
  }

  Color _statusChipBgColor() {
    final upper = jenis.toUpperCase();
    if (isPengganti || upper.contains('PENGGANTI') || upper.contains('SPTJM')) {
      return const Color(0xFFFFF1F2);
    }
    if (isKolektif || upper.contains('KOLEKTIF') || upper.contains('3T')) {
      return const Color(0xFFECFDF5);
    }
    if (upper.contains('BEDA KK') || upper.contains('BEDAKK')) {
      return const Color(0xFFF3E8FF);
    }
    if (upper.contains('1 KK') || upper.contains('1KK') || upper.contains('PERWAKILAN')) {
      return const Color(0xFFEFF6FF);
    }
    return const Color(0xFFFEF3C7);
  }

  Color _statusChipTextColor() {
    final upper = jenis.toUpperCase();
    if (isPengganti || upper.contains('PENGGANTI') || upper.contains('SPTJM')) {
      return const Color(0xFFBE123C);
    }
    if (isKolektif || upper.contains('KOLEKTIF') || upper.contains('3T')) {
      return const Color(0xFF047857);
    }
    if (upper.contains('BEDA KK') || upper.contains('BEDAKK')) {
      return const Color(0xFF6B21A8);
    }
    if (upper.contains('1 KK') || upper.contains('1KK') || upper.contains('PERWAKILAN')) {
      return const Color(0xFF1D4ED8);
    }
    return const Color(0xFFB45309);
  }

  @override
  Widget build(BuildContext context) {
    final bool hasKolektifPhoto =
        kolektifVerificationPhotoUrl != null && kolektifVerificationPhotoUrl!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Judul & Status Kemendagri
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Row(
                  children: [
                    Icon(Icons.badge_rounded, size: 19, color: Color(0xFF1E3A8A)),
                    SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        'Data Penerima Manfaat',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle_rounded, size: 12, color: Color(0xFF059669)),
                    SizedBox(width: 4),
                    Text(
                      'Kemendagri Valid',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF047857),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Profil Penerima (Tanpa Foto Profil)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                nama,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: _statusChipBgColor(),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _statusChipLabel(),
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: _statusChipTextColor(),
                      ),
                    ),
                  ),
                  Text(
                    'NIK: $nik',
                    style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: Color(0xFF475569), fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Grid KK & (jika pengganti) KPM Sebelumnya
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Nomor Kartu Keluarga', style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
                      const SizedBox(height: 3),
                      Text(noKk, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, fontFamily: 'monospace', color: Color(0xFF0F172A))),
                    ],
                  ),
                ),
              ),
              if (isPengganti) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFECDD3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('KPM Sebelumnya (Diganti)', style: TextStyle(fontSize: 9.5, color: Color(0xFF9F1239), fontWeight: FontWeight.w600)),
                        const SizedBox(height: 3),
                        Text(replacedName ?? 'I GEDE SUARDIKA', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: Color(0xFFE11D48))),
                        const Text('(Meninggal Dunia)', style: TextStyle(fontSize: 9.5, color: Color(0xFFBE123C))),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),

          // Alokasi Bantuan Pangan
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE88B00),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.inventory_2_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ALOKASI BANTUAN PANGAN', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Color(0xFF92400E))),
                      SizedBox(height: 1),
                      Text('Beras Medium CPP 10 Kg', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E3A8A),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '1 Karung',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Alamat Domisili KPM
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_rounded, size: 16, color: Color(0xFFE88B00)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Alamat Domisili KPM', style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B), fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(
                        alamat,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF0F172A), height: 1.35),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Lampiran Bukti Penyerahan
          const Row(
            children: [
              Text(
                'LAMPIRAN BUKTI PENYERAHAN',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF64748B), letterSpacing: 0.3),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              // Lampiran 1: Fisik Beras
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onTapRicePhoto?.call();
                  },
                  child: Container(
                    height: 86,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      image: DecorationImage(
                        image: banpangImageProvider(ricePhotoUrl),
                        fit: BoxFit.cover,
                      ),
                    ),
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(11)),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: const Text(
                        'Fisik Beras',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Lampiran 2: Fisik KTP / SPTJM
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onTapSptjmPhoto?.call();
                  },
                  child: Container(
                    height: 86,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      image: DecorationImage(
                        image: banpangImageProvider(sptjmPhotoUrl),
                        fit: BoxFit.cover,
                      ),
                    ),
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(11)),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        isPengganti ? 'Surat SPTJM' : 'Foto KTP / KK',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Khusus Alur Penyaluran Kolektif: Kamera Verifikasi Kolektif (Pengganti TTD)
          if (isKolektif) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: hasKolektifPhoto ? const Color(0xFFF0FDF4) : const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: hasKolektifPhoto ? const Color(0xFF86EFAC) : const Color(0xFFA7F3D0),
                  width: 1.2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Row(
                          children: [
                            Icon(Icons.camera_alt_rounded, size: 16, color: Color(0xFF059669)),
                            SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Kamera Verifikasi Kolektif',
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF065F46),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: hasKolektifPhoto ? const Color(0xFF059669) : const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          hasKolektifPhoto ? '✓ Terverifikasi' : 'Bisa Menyusul',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: hasKolektifPhoto ? Colors.white : const Color(0xFFB45309),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Anda dapat langsung menekan "Simpan Data" terlebih dahulu dan melengkapi foto verifikasi kolektif bersama Kepala Dusun melalui menu Riwayat Transaksi, atau ambil foto sekarang.',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFF047857),
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (hasKolektifPhoto) ...[
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onTapKolektifPreview?.call();
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          children: [
                            BanpangImage(
                              imagePath: kolektifVerificationPhotoUrl!,
                              height: 120,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              top: 6,
                              right: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.zoom_in_rounded, size: 11, color: Colors.white),
                                    SizedBox(width: 3),
                                    Text(
                                      'Perbesar',
                                      style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Container(
                                color: Colors.black.withValues(alpha: 0.72),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                child: const Text(
                                  '✓ Foto Kamera Verifikasi Kolektif Sah (Geotag Aktif)',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Color(0xFF34D399), fontSize: 9.5, fontWeight: FontWeight.w800),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 38,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF047857),
                          side: const BorderSide(color: Color(0xFF86EFAC)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          onTapKolektifCamera?.call();
                        },
                        icon: const Icon(Icons.camera_alt_rounded, size: 15),
                        label: const Text(
                          'Ambil Ulang Foto Verifikasi Kolektif',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ] else
                    SizedBox(
                      width: double.infinity,
                      height: 42,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF059669),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          onTapKolektifCamera?.call();
                        },
                        icon: const Icon(Icons.photo_camera_rounded, size: 17),
                        label: const Text(
                          'Buka Kamera Verifikasi Kolektif',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
