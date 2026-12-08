import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../widgets/common/banpang_image.dart';
import '../../../widgets/common/bast_document_preview_dialog.dart';
import '../../../widgets/common/center_alert.dart';

class BastDetailSheet extends StatelessWidget {
  final String bastNo;
  final String nama;
  final String nik;
  final String noKk;
  final String pbp;
  final String waktu;
  final String jenis;
  final String lokasi;
  final String imageUrl;
  final String ktpPhotoUrl;
  final String? kolektifVerificationPhotoUrl;
  final String? replacedName;
  final String? representativeName;
  final String? verificationNote;

  const BastDetailSheet({
    super.key,
    required this.bastNo,
    required this.nama,
    required this.nik,
    this.noKk = '5108060101750001',
    required this.pbp,
    required this.waktu,
    required this.jenis,
    this.lokasi = 'Desa Banjar Bali, Buleleng',
    required this.imageUrl,
    this.ktpPhotoUrl = 'https://images.unsplash.com/photo-1586771107445-d3ca888129ff?q=80&w=600',
    this.kolektifVerificationPhotoUrl,
    this.replacedName,
    this.representativeName,
    this.verificationNote,
  });

  void _showPhotoPreview(BuildContext context, String title, String path) {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BanpangImage(imagePath: path, fit: BoxFit.contain),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String jenisUpper = jenis.toUpperCase();
    final bool isPengganti = jenisUpper.contains('PENGGANTI');
    final bool isBedaKk = jenisUpper.contains('BEDA KK');
    final bool isPerwakilan = jenisUpper.contains('PERWAKILAN');
    final bool isKolektif = jenisUpper.contains('KOLEKTIF') || jenisUpper.contains('3T');
    final bool hasKolektifPhoto =
        kolektifVerificationPhotoUrl != null && kolektifVerificationPhotoUrl!.isNotEmpty;

    final Color badgeBg = isPengganti
        ? const Color(0xFFFFF1F2)
        : (isBedaKk
            ? const Color(0xFFF3E8FF)
            : (isPerwakilan
                ? const Color(0xFFEFF6FF)
                : (isKolektif ? const Color(0xFFECFDF5) : const Color(0xFFFEF3C7))));

    final Color badgeText = isPengganti
        ? const Color(0xFFBE123C)
        : (isBedaKk
            ? const Color(0xFF6B21A8)
            : (isPerwakilan
                ? const Color(0xFF1D4ED8)
                : (isKolektif ? const Color(0xFF047857) : const Color(0xFFB45309))));

    final Color badgeBorder = isPengganti
        ? const Color(0xFFFECDD3)
        : (isBedaKk
            ? const Color(0xFFD8B4FE)
            : (isPerwakilan
                ? const Color(0xFFBFDBFE)
                : (isKolektif ? const Color(0xFFA7F3D0) : const Color(0xFFFDE68A))));

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detail Berita Acara (BAST)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    bastNo,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E3A8A),
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(height: 16),

          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Foto bukti & KPM
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => _showPhotoPreview(context, 'Foto Penerima Bersama Beras', imageUrl),
                        child: BanpangImage(
                          imagePath: imageUrl,
                          width: 64,
                          height: 64,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nama,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'NIK: $nik',
                              style: const TextStyle(
                                fontSize: 11,
                                fontFamily: 'monospace',
                                color: Color(0xFF64748B),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: badgeBorder),
                              ),
                              child: Text(
                                jenis,
                                style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: badgeText),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Keterangan Metode Verifikasi Fitur Penyaluran
                  if (verificationNote != null && verificationNote!.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: badgeBorder),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.verified_user_rounded, size: 16, color: badgeText),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Keterangan Alur & Verifikasi',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w900,
                                    color: badgeText,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  verificationNote!,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: Color(0xFF334155),
                                    fontWeight: FontWeight.w600,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Rincian Penyerahan
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        _rowItem('Nomor Registrasi PBP', pbp),
                        const Divider(height: 12),
                        _rowItem('Nomor Kartu Keluarga', noKk),
                        if (representativeName != null && representativeName!.isNotEmpty) ...[
                          const Divider(height: 12),
                          _rowItem(
                            isKolektif ? 'Penanggung Jawab 3T' : 'Penerima Perwakilan',
                            representativeName!,
                          ),
                        ],
                        if (replacedName != null && replacedName!.isNotEmpty) ...[
                          const Divider(height: 12),
                          _rowItem('KPM Digantikan (SPTJM)', replacedName!),
                        ],
                        const Divider(height: 12),
                        _rowItem('Waktu Penyerahan', waktu),
                        const Divider(height: 12),
                        _rowItem('Komoditas', '10 Kg Beras Medium CPP'),
                        const Divider(height: 12),
                        _rowItem('Titik Lokasi', lokasi),
                        const Divider(height: 12),
                        _rowItem(
                          'Metode Pengesahan',
                          isKolektif ? 'Kamera Verifikasi Kolektif & Geotag' : 'Dokumentasi Foto & Geotag Sah',
                        ),
                        const Divider(height: 12),
                        _rowItem('Status Sinkronisasi', 'Tersinkronisasi ke Server BULOG'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Lampiran Foto Dokumentasi
                  const Text(
                    'LAMPIRAN FOTO DOKUMENTASI (KLIK UNTUK PERBESAR)',
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF64748B),
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _photoThumb(
                          context: context,
                          label: 'Foto Beras & Penerima',
                          path: imageUrl,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _photoThumb(
                          context: context,
                          label: isPengganti ? 'KTP Pengganti / SPTJM' : 'Foto Fisik KTP / KK',
                          path: ktpPhotoUrl,
                        ),
                      ),
                      if (hasKolektifPhoto) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: _photoThumb(
                            context: context,
                            label: 'Kamera Verif. 3T',
                            path: kolektifVerificationPhotoUrl!,
                            highlightGreen: true,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // Tombol Aksi
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    CenterAlert.showInfo(
                      context,
                      title: 'Tautan Berhasil Disalin',
                      message: 'Tautan dokumen "$bastNo" siap dibagikan.',
                    );
                  },
                  icon: const Icon(Icons.share_rounded, size: 16, color: Color(0xFF1E3A8A)),
                  label: const Text(
                    'Bagikan',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Color(0xFF1E3A8A)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    BastDocumentPreviewDialog.show(
                      context,
                      bastNo: bastNo,
                      nama: nama,
                      nik: nik,
                      noKk: noKk,
                      pbpNo: pbp,
                      waktu: waktu,
                      jenis: jenis,
                      alamat: lokasi,
                      imageUrl: imageUrl,
                      kolektifVerificationPhotoUrl: kolektifVerificationPhotoUrl,
                    );
                  },
                  icon: const Icon(Icons.picture_as_pdf_rounded, size: 16, color: Color(0xFFFDE68A)),
                  label: const Text('Pratinjau BAST (PDF)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _photoThumb({
    required BuildContext context,
    required String label,
    required String path,
    bool highlightGreen = false,
  }) {
    return GestureDetector(
      onTap: () => _showPhotoPreview(context, label, path),
      child: Container(
        height: 76,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: highlightGreen ? const Color(0xFF10B981) : const Color(0xFFE2E8F0),
            width: highlightGreen ? 1.5 : 1,
          ),
          image: DecorationImage(
            image: banpangImageProvider(path),
            fit: BoxFit.cover,
          ),
        ),
        alignment: Alignment.bottomCenter,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.74),
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(9)),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: highlightGreen ? const Color(0xFF34D399) : Colors.white,
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  Widget _rowItem(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 5,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
          ),
        ),
      ],
    );
  }
}
