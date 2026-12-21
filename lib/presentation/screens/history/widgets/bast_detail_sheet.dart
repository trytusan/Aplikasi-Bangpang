import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../data/repositories/bast_repository.dart';
import '../../../widgets/common/banpang_image.dart';
import '../../../widgets/common/bast_document_preview_dialog.dart';
import '../../../widgets/common/center_alert.dart';
import '../../camera_geotag/widgets/camera_capture_dialog.dart';
import '../../camera_geotag/widgets/delivery_photo_guidance.dart';

class BastDetailSheet extends StatefulWidget {
  final String? recordId;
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
    this.recordId,
    required this.bastNo,
    required this.nama,
    required this.nik,
    this.noKk = '5108060101750001',
    required this.pbp,
    required this.waktu,
    required this.jenis,
    this.lokasi = 'Desa Banjar Bali, Buleleng',
    required this.imageUrl,
    this.ktpPhotoUrl = 'assets/images/contoh_ktp.jpg',
    this.kolektifVerificationPhotoUrl,
    this.replacedName,
    this.representativeName,
    this.verificationNote,
  });

  @override
  State<BastDetailSheet> createState() => _BastDetailSheetState();
}

class _BastDetailSheetState extends State<BastDetailSheet> {
  String? _kolektifPhotoPath;
  String? _verificationNote;

  @override
  void initState() {
    super.initState();
    _kolektifPhotoPath = widget.kolektifVerificationPhotoUrl;
    _verificationNote = widget.verificationNote;
  }

  void _applyKolektifPhoto(String path) {
    final targetId = widget.recordId ?? widget.bastNo;
    BastRepository.instance.updateKolektifVerificationPhoto(targetId, path);
    setState(() {
      _kolektifPhotoPath = path;
      _verificationNote =
          'Penyaluran kolektif daerah 3T terverifikasi melalui Kamera Verifikasi Kolektif & GPS Geotag (tanpa TTD).';
    });
    CenterAlert.showSuccess(
      context,
      title: 'Foto Verifikasi Kolektif Tersimpan',
      message: 'Data BAST "${widget.bastNo}" kini resmi terverifikasi dengan foto kolektif.',
    );
  }

  void _openKolektifCamera() {
    HapticFeedback.lightImpact();
    final guidance = DeliveryPhotoGuidance.fromDeliveryType(widget.jenis);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => CameraCaptureDialog(
        title: 'Kamera Verifikasi Kolektif 3T',
        guideText:
            'Verifikasi Kolektif: Pastikan wajah Kepala Dusun / Perwakilan Wilayah, Berita Acara Kolektif, dan beras bantuan tampak jelas.',
        isKtp: false,
        guidance: guidance,
        onPhotoCaptured: (newPath) {
          _applyKolektifPhoto(newPath);
        },
      ),
    );
  }

  Future<void> _pickKolektifFromGallery() async {
    try {
      HapticFeedback.lightImpact();
      final picker = ImagePicker();
      final XFile? photo = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (photo != null && mounted) {
        _applyKolektifPhoto(photo.path);
      }
    } catch (e) {
      if (!mounted) return;
      CenterAlert.showWarning(
        context,
        title: 'Gagal Membuka Galeri',
        message: 'Tidak dapat mengakses berkas foto: $e',
      );
    }
  }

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
    final String jenisUpper = widget.jenis.toUpperCase();
    final bool isPengganti = jenisUpper.contains('PENGGANTI');
    final bool isBedaKk = jenisUpper.contains('BEDA KK');
    final bool isPerwakilan = jenisUpper.contains('PERWAKILAN');
    final bool isKolektif = jenisUpper.contains('KOLEKTIF') || jenisUpper.contains('3T');
    final bool hasKolektifPhoto = _kolektifPhotoPath != null && _kolektifPhotoPath!.isNotEmpty;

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
                    widget.bastNo,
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
                        onTap: () => _showPhotoPreview(context, 'Foto Penerima Bersama Beras', widget.imageUrl),
                        child: BanpangImage(
                          imagePath: widget.imageUrl,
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
                              widget.nama,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'NIK: ${widget.nik}',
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
                                widget.jenis,
                                style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: badgeText),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Banner Aksi Lengkapi Foto Verifikasi Kolektif (Jika Disimpan Dulu)
                  if (isKolektif && !hasKolektifPhoto) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFFDE68A), width: 1.2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.camera_alt_rounded, size: 16, color: Color(0xFFD97706)),
                              SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Lengkapi Foto Verifikasi Kolektif',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF92400E),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Data kolektif ini baru disimpan sementara. Ambil atau unggah foto verifikasi kolektif sekarang untuk mengesahkan BAST.',
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFFB45309),
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: SizedBox(
                                  height: 38,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF1E3A8A),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    onPressed: _openKolektifCamera,
                                    icon: const Icon(Icons.photo_camera_rounded, size: 15),
                                    label: const Text(
                                      'Buka Kamera',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: SizedBox(
                                  height: 38,
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: const Color(0xFF1E3A8A),
                                      side: const BorderSide(color: Color(0xFFBFDBFE)),
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    onPressed: _pickKolektifFromGallery,
                                    icon: const Icon(Icons.photo_library_rounded, size: 15),
                                    label: const Text(
                                      'Galeri',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Keterangan Metode Verifikasi Fitur Penyaluran
                  if (_verificationNote != null && _verificationNote!.isNotEmpty) ...[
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
                                  _verificationNote!,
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
                        _rowItem('Nomor Registrasi PBP', widget.pbp),
                        const Divider(height: 12),
                        _rowItem('Nomor Kartu Keluarga', widget.noKk),
                        if (widget.representativeName != null && widget.representativeName!.isNotEmpty) ...[
                          const Divider(height: 12),
                          _rowItem(
                            isKolektif ? 'Penanggung Jawab 3T' : 'Penerima Perwakilan',
                            widget.representativeName!,
                          ),
                        ],
                        if (widget.replacedName != null && widget.replacedName!.isNotEmpty) ...[
                          const Divider(height: 12),
                          _rowItem('KPM Digantikan (SPTJM)', widget.replacedName!),
                        ],
                        const Divider(height: 12),
                        _rowItem('Waktu Penyerahan', widget.waktu),
                        const Divider(height: 12),
                        _rowItem('Komoditas', '10 Kg Beras Medium CPP'),
                        const Divider(height: 12),
                        _rowItem('Titik Lokasi', widget.lokasi),
                        const Divider(height: 12),
                        _rowItem(
                          'Metode Pengesahan',
                          isKolektif
                              ? (hasKolektifPhoto
                                  ? 'Kamera Verifikasi Kolektif & Geotag'
                                  : 'Disimpan Sementara (Menunggu Foto Kolektif)')
                              : 'Dokumentasi Foto & Geotag Sah',
                        ),
                        const Divider(height: 12),
                        _rowItem(
                          'Status Sinkronisasi',
                          (isKolektif && !hasKolektifPhoto)
                              ? 'Tersimpan Lokal (Menunggu Foto)'
                              : 'Tersinkronisasi ke Server BULOG',
                        ),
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
                          path: widget.imageUrl,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _photoThumb(
                          context: context,
                          label: isPengganti ? 'KTP Pengganti / SPTJM' : 'Foto Fisik KTP / KK',
                          path: widget.ktpPhotoUrl,
                        ),
                      ),
                      if (hasKolektifPhoto) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: _photoThumb(
                            context: context,
                            label: 'Kamera Verif. 3T',
                            path: _kolektifPhotoPath!,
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
                      message: 'Tautan dokumen "${widget.bastNo}" siap dibagikan.',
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
                      bastNo: widget.bastNo,
                      nama: widget.nama,
                      nik: widget.nik,
                      noKk: widget.noKk,
                      pbpNo: widget.pbp,
                      waktu: widget.waktu,
                      jenis: widget.jenis,
                      alamat: widget.lokasi,
                      imageUrl: widget.imageUrl,
                      kolektifVerificationPhotoUrl: _kolektifPhotoPath,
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
