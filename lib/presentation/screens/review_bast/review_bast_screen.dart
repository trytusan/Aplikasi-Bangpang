import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/models/kpm_model.dart';
import '../../../data/repositories/bast_repository.dart';
import '../../widgets/common/banpang_image.dart';
import '../../widgets/common/bottom_action_bar.dart';
import '../../widgets/common/center_alert.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../camera_geotag/widgets/camera_capture_dialog.dart';
import '../camera_geotag/widgets/delivery_photo_guidance.dart';
import 'widgets/bast_success_dialog.dart';
import 'widgets/beneficiary_card.dart';
import 'widgets/distribution_time_card.dart';
import 'widgets/geotag_map_box.dart';
import 'widgets/officer_notice.dart';

class ReviewBastScreen extends StatefulWidget {
  final KpmModel? kpm;
  final String deliveryType;
  final String? replacedName;
  final String? ktpPhotoUrl;
  final String? recipientPhotoUrl;

  const ReviewBastScreen({
    super.key,
    this.kpm,
    this.deliveryType = 'PBP NORMAL',
    this.replacedName,
    this.ktpPhotoUrl,
    this.recipientPhotoUrl,
  });

  @override
  State<ReviewBastScreen> createState() => _ReviewBastScreenState();
}

class _ReviewBastScreenState extends State<ReviewBastScreen> {
  late KpmModel _currentKpm;
  String? _kolektifVerificationPhotoPath;
  bool _isSubmitting = false;

  bool get _isKolektif {
    final normalized = widget.deliveryType.toUpperCase();
    return normalized.contains('KOLEKTIF') || normalized.contains('3T');
  }

  @override
  void initState() {
    super.initState();
    _currentKpm = widget.kpm ?? KpmModel.sampleData.first;
  }

  void _openKolektifVerificationCamera() {
    HapticFeedback.lightImpact();
    final guidance = DeliveryPhotoGuidance.fromDeliveryType(widget.deliveryType);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.verified_user_rounded, color: Color(0xFF059669), size: 20),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kamera Verifikasi Kolektif',
                        style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                      ),
                      SizedBox(height: 1),
                      Text(
                        'Pengesahan penyaluran kolektif daerah 3T via kamera',
                        style: TextStyle(fontSize: 10.5, color: Color(0xFF047857), fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFA7F3D0)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF059669)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ambil foto verifikasi penyerahan kolektif bersama Kepala Dusun / Perwakilan Wilayah dan Berita Acara Kolektif BULOG (menggantikan verifikasi TTD).',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFF065F46),
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _verificationOptionTile(
              icon: Icons.photo_camera_rounded,
              iconColor: const Color(0xFF059669),
              bgColor: const Color(0xFFECFDF5),
              borderColor: const Color(0xFFA7F3D0),
              title: 'Buka Kamera Fisik HP (Asli)',
              subtitle: 'Ambil foto verifikasi kolektif langsung menggunakan kamera perangkat',
              badge: 'Kamera Hardware',
              onTap: () async {
                Navigator.pop(ctx);
                await _pickKolektifFromCamera();
              },
            ),
            const SizedBox(height: 10),
            _verificationOptionTile(
              icon: Icons.photo_library_rounded,
              iconColor: const Color(0xFF2563EB),
              bgColor: const Color(0xFFEFF6FF),
              borderColor: const Color(0xFFBFDBFE),
              title: 'Pilih dari Galeri Perangkat',
              subtitle: 'Pilih foto verifikasi kolektif yang tersimpan di galeri lokal',
              onTap: () async {
                Navigator.pop(ctx);
                await _pickKolektifFromGallery();
              },
            ),
            const SizedBox(height: 10),
            _verificationOptionTile(
              icon: Icons.view_in_ar_rounded,
              iconColor: const Color(0xFFD97706),
              bgColor: const Color(0xFFFFFBEB),
              borderColor: const Color(0xFFFDE68A),
              title: 'Buka Viewfinder Verifikasi Geotag',
              subtitle: 'Panduan bidik verifikasi kolektif dengan watermark GPS RTK',
              onTap: () {
                Navigator.pop(ctx);
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => CameraCaptureDialog(
                    title: 'Kamera Verifikasi Kolektif 3T',
                    guideText:
                        'Verifikasi Kolektif: Pastikan wajah Kepala Dusun / Perwakilan Wilayah, Berita Acara Kolektif, dan beras bantuan tampak jelas.',
                    isKtp: false,
                    guidance: guidance,
                    onPhotoCaptured: (newUrl) {
                      setState(() => _kolektifVerificationPhotoPath = newUrl);
                      CenterAlert.showSuccess(
                        context,
                        title: 'Foto Verifikasi Kolektif Tersimpan',
                        message: 'Bukti kamera verifikasi kolektif & geotag GPS (±2.4m) telah disahkan.',
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _verificationOptionTile({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required Color borderColor,
    required String title,
    required String subtitle,
    String? badge,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: borderColor),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF059669),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            badge,
                            style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: Colors.white),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), height: 1.25),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8), size: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _pickKolektifFromCamera() async {
    try {
      final picker = ImagePicker();
      final XFile? photo = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1600,
        maxHeight: 1600,
      );

      if (photo != null) {
        setState(() => _kolektifVerificationPhotoPath = photo.path);
        if (!mounted) return;
        CenterAlert.showSuccess(
          context,
          title: 'Foto Verifikasi Kolektif Tersimpan',
          message: 'Foto kamera fisik verifikasi kolektif & Geotag GPS sah tercatat dalam BAST.',
        );
      }
    } catch (e) {
      if (!mounted) return;
      CenterAlert.showWarning(
        context,
        title: 'Kamera Tidak Tersedia',
        message: 'Tidak dapat membuka kamera fisik ($e). Silakan gunakan galeri atau viewfinder.',
      );
    }
  }

  Future<void> _pickKolektifFromGallery() async {
    try {
      final picker = ImagePicker();
      final XFile? photo = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
        maxHeight: 1600,
      );

      if (photo != null) {
        setState(() => _kolektifVerificationPhotoPath = photo.path);
        if (!mounted) return;
        CenterAlert.showSuccess(
          context,
          title: 'Foto Verifikasi Kolektif Dipilih',
          message: 'Foto verifikasi kolektif dari galeri berhasil dilampirkan pada BAST.',
        );
      }
    } catch (e) {
      if (!mounted) return;
      CenterAlert.showWarning(
        context,
        title: 'Gagal Membuka Galeri',
        message: 'Tidak dapat mengakses memori perangkat: $e',
      );
    }
  }

  void _showImageLightbox(String title, String imageUrl) {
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
                  icon: const Icon(Icons.close, color: Colors.white, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BanpangImage(
                imagePath: imageUrl,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSubmitBast() async {
    final bool isPendingKolektifPhoto = _isKolektif &&
        (_kolektifVerificationPhotoPath == null || _kolektifVerificationPhotoPath!.isEmpty);

    // Tampilkan Loading Penyimpanan / Sinkronisasi BAST
    setState(() => _isSubmitting = true);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: Color(0xFFE88B00), strokeWidth: 3.5),
                const SizedBox(height: 18),
                Text(
                  isPendingKolektifPhoto
                      ? 'Menyimpan Data Kolektif...'
                      : 'Mengirim Berita Acara (BAST)...',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 6),
                Text(
                  isPendingKolektifPhoto
                      ? 'Menyimpan data penyaluran kolektif sementara. Foto verifikasi dapat dilengkapi belakangan di Riwayat.'
                      : 'Menyinkronkan data GPS & foto bukti penyerahan ke Server Pusat BULOG & BAPANAS.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), height: 1.3),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await Future.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;

    final now = DateTime.now();
    final bastNo =
        'BAST-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}${now.millisecondsSinceEpoch.toString().substring(7)}';

    // Simpan ke In-Memory Database Sementara
    final guidance = DeliveryPhotoGuidance.fromDeliveryType(widget.deliveryType);
    final newRecord = BastRecord(
      id: UniqueKey().toString(),
      bastNo: bastNo,
      nama: _currentKpm.nama,
      nik: _currentKpm.nik,
      noKk: _currentKpm.noKk,
      pbpNo: _currentKpm.nik.substring(0, 14.clamp(0, _currentKpm.nik.length)),
      waktu: 'Hari ini, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WITA',
      jenis: widget.deliveryType,
      imageUrl: widget.recipientPhotoUrl ?? 'assets/images/contoh_penerima_beras.jpg',
      ktpPhotoUrl: widget.ktpPhotoUrl ?? 'assets/images/contoh_ktp.jpg',
      kolektifVerificationPhotoUrl: _kolektifVerificationPhotoPath,
      lokasi: '${_currentKpm.dusun}, Banjar Bali',
      isSynced: !isPendingKolektifPhoto,
      replacedName: widget.replacedName ?? _currentKpm.namaPengganti,
      verificationNote: _isKolektif
          ? (isPendingKolektifPhoto
              ? 'Data kolektif 3T telah disimpan sementara. Menunggu kelengkapan Foto Verifikasi Kolektif melalui menu Riwayat Transaksi.'
              : 'Penyaluran kolektif daerah 3T terverifikasi melalui Kamera Verifikasi Kolektif & GPS Geotag (tanpa TTD).')
          : '${guidance.badgeLabel}: ${guidance.recipientExplanation}',
    );
    BastRepository.instance.addRecord(newRecord);

    Navigator.pop(context); // Tutup dialog loading
    setState(() => _isSubmitting = false);

    // Tampilkan Dialog Sukses BAST
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => BastSuccessDialog(
        bastNumber: bastNo,
        recipientName: newRecord.nama,
        nik: newRecord.nik,
        deliveryType: widget.deliveryType,
        address: '${_currentKpm.alamat}, ${_currentKpm.dusun}',
        imageUrl: newRecord.imageUrl,
        kolektifVerificationPhotoUrl: _kolektifVerificationPhotoPath,
        isPendingKolektifPhoto: isPendingKolektifPhoto,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isPengganti = widget.deliveryType.contains('PENGGANTI') || _currentKpm.isSptjm;
    final String riceImg = widget.recipientPhotoUrl ?? 'assets/images/contoh_penerima_beras.jpg';
    final String ktpImg = widget.ktpPhotoUrl ?? 'assets/images/contoh_ktp.jpg';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const CustomAppBar(
        title: 'Review Berita Acara',
        subtitle: 'Tahap Akhir: Pengesahan BAST',
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DistributionTimeCard(
                      deliveryType: widget.deliveryType,
                    ),
                    const SizedBox(height: 14),
                    BeneficiaryCard(
                      nama: _currentKpm.nama,
                      nik: _currentKpm.nik,
                      noKk: _currentKpm.noKk,
                      alamat: '${_currentKpm.alamat}, ${_currentKpm.dusun}, Banjar Bali, Buleleng',
                      jenis: widget.deliveryType,
                      isPengganti: isPengganti,
                      isKolektif: _isKolektif,
                      replacedName: widget.replacedName ?? _currentKpm.namaPengganti,
                      ricePhotoUrl: riceImg,
                      sptjmPhotoUrl: ktpImg,
                      kolektifVerificationPhotoUrl: _kolektifVerificationPhotoPath,
                      onTapKolektifCamera: _openKolektifVerificationCamera,
                      onTapKolektifPreview: _kolektifVerificationPhotoPath != null
                          ? () => _showImageLightbox(
                                'Foto Kamera Verifikasi Kolektif',
                                _kolektifVerificationPhotoPath!,
                              )
                          : null,
                      onTapRicePhoto: () => _showImageLightbox(
                        'Foto Fisik Beras & Penerima',
                        riceImg,
                      ),
                      onTapSptjmPhoto: () => _showImageLightbox(
                        isPengganti ? 'Dokumen Surat SPTJM Terverifikasi' : 'Foto Fisik KTP/KK',
                        ktpImg,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const GeotagMapBox(),
                    const SizedBox(height: 14),
                    const OfficerNotice(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BanpangBottomActionBar(
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 48,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFFF8FAFC),
                    foregroundColor: const Color(0xFF475569),
                    side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kembali', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE88B00),
                    foregroundColor: const Color(0xFF0F172A),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _isSubmitting ? null : _handleSubmitBast,
                  icon: Icon(
                    (_isKolektif &&
                            (_kolektifVerificationPhotoPath == null || _kolektifVerificationPhotoPath!.isEmpty))
                        ? Icons.save_rounded
                        : Icons.verified_rounded,
                    size: 18,
                    color: const Color(0xFF0F172A),
                  ),
                  label: Text(
                    (_isKolektif &&
                            (_kolektifVerificationPhotoPath == null || _kolektifVerificationPhotoPath!.isEmpty))
                        ? 'Simpan Data'
                        : 'Sahkan & Terbitkan BAST',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0F172A),
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
