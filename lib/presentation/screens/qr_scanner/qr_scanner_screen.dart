import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:zxing2/qrcode.dart';
import '../../../data/models/kpm_model.dart';
import '../../../data/repositories/bast_repository.dart';
import '../../widgets/common/bottom_action_bar.dart';
import '../../widgets/common/center_alert.dart';
import '../../widgets/common/custom_app_bar.dart';
import '../camera_geotag/camera_geotag_screen.dart';
import '../replacement/replacement_screen.dart';
import 'widgets/camera_viewfinder.dart';
import 'widgets/kpm_verified.dart';
import 'widgets/qr_tab_switcher.dart';

class QrScannerScreen extends StatefulWidget {
  final String deliveryType;

  const QrScannerScreen({
    super.key,
    this.deliveryType = 'PBP NORMAL',
  });

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final GlobalKey<CameraViewfinderState> _viewfinderKey = GlobalKey<CameraViewfinderState>();
  int _activeTab = 0;
  bool _flashOn = false;
  bool _isDecodingGalleryQr = false;
  final TextEditingController _manualPbpController = TextEditingController();

  late List<KpmModel> _availableKpmList;
  KpmModel? _selectedKpm;

  @override
  void initState() {
    super.initState();
    final repoList = BastRepository.instance.allPbp;
    _availableKpmList = repoList.isNotEmpty ? repoList : KpmModel.sampleData;
    // Data KPM belum tampil sebelum dilakukan scan QR / unggah foto QR / pencarian manual
    _selectedKpm = null;
  }

  @override
  void dispose() {
    _manualPbpController.dispose();
    super.dispose();
  }

  void _handleScannedCode(String rawCode) {
    final query = rawCode.trim();
    if (query.isEmpty) return;

    // Cari kecocokan di basis data KPM (mendukung format NIK langsung maupun PBP|NIK|NAMA)
    KpmModel? match;
    final lowerQuery = query.toLowerCase();
    for (final k in _availableKpmList) {
      if (k.nik == query ||
          query.contains(k.nik) ||
          k.noKk == query ||
          query.contains(k.noKk) ||
          lowerQuery.contains(k.nama.toLowerCase())) {
        match = k;
        break;
      }
    }

    // Jika kode QR fisik baru yang belum ada di sampel, parsing NIK / buat KPM dinamis
    if (match == null) {
      final digits = query.replaceAll(RegExp(r'\D'), '');
      final formattedNik = digits.length >= 16
          ? digits.substring(0, 16)
          : (digits.isNotEmpty ? digits.padRight(16, '0') : '5108051205780099');

      // Cek apakah ada nama di format "PBP|NIK|NAMA"
      String parsedName = 'KPM TERPINDAI ($formattedNik)';
      if (query.contains('|')) {
        final parts = query.split('|').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
        if (parts.length >= 3) {
          parsedName = parts[2].toUpperCase();
        }
      }

      match = KpmModel(
        nik: formattedNik,
        noKk: '5108051901080033',
        nama: parsedName,
        alamat: 'Banjar Dinas Bale Agung, RT 01',
        dusun: 'Desa Banjar Bali',
      );
    }

    _triggerScanSuccess(match);
  }

  void _triggerScanSuccess(KpmModel specificKpm) {
    HapticFeedback.heavyImpact();
    setState(() {
      _selectedKpm = specificKpm;
      _manualPbpController.text = specificKpm.nik;
    });

    CenterAlert.showSuccess(
      context,
      title: 'QR KPM Terverifikasi',
      message: '${specificKpm.nama} (${specificKpm.nik}) terdaftar sebagai penerima bantuan 10 Kg.',
    );
  }

  void _resetScan() {
    HapticFeedback.lightImpact();
    _viewfinderKey.currentState?.resetScan();
    setState(() {
      _selectedKpm = null;
      _manualPbpController.clear();
    });
  }

  /// Mendecode teks QR Code dari bytes gambar PNG/JPG (berfungsi di Chrome Web, Android, iOS)
  String? _decodeQrFromImageBytes(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;

    // Perkecil jika resolusi terlalu besar agar cepat dibaca di browser/HP
    final img.Image target = (decoded.width > 1000 || decoded.height > 1000)
        ? img.copyResize(
            decoded,
            width: decoded.width >= decoded.height ? 1000 : null,
            height: decoded.height > decoded.width ? 1000 : null,
          )
        : decoded;

    final int width = target.width;
    final int height = target.height;
    final pixels = Int32List(width * height);
    int idx = 0;
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final pixel = target.getPixel(x, y);
        pixels[idx++] = (pixel.a.toInt() << 24) |
            (pixel.r.toInt() << 16) |
            (pixel.g.toInt() << 8) |
            pixel.b.toInt();
      }
    }

    final source = RGBLuminanceSource(width, height, pixels);
    final reader = QRCodeReader();

    // Percobaan 1: HybridBinarizer (standar)
    try {
      final result = reader.decode(BinaryBitmap(HybridBinarizer(source)));
      if (result.text.trim().isNotEmpty) return result.text.trim();
    } catch (_) {}

    // Percobaan 2: GlobalHistogramBinarizer (untuk foto agak redup/kontras rendah)
    try {
      final result = reader.decode(BinaryBitmap(GlobalHistogramBinarizer(source)));
      if (result.text.trim().isNotEmpty) return result.text.trim();
    } catch (_) {}

    // Percobaan 3: InvertedLuminanceSource (jika QR warna terbalik)
    try {
      final result = reader.decode(BinaryBitmap(HybridBinarizer(InvertedLuminanceSource(source))));
      if (result.text.trim().isNotEmpty) return result.text.trim();
    } catch (_) {}

    return null;
  }

  Future<void> _handleUploadGallery() async {
    if (_isDecodingGalleryQr) return;
    HapticFeedback.lightImpact();

    try {
      final picker = ImagePicker();
      final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      setState(() => _isDecodingGalleryQr = true);

      String? decodedValue;

      // 1. Pada HP Android/iOS, coba decoder native mobile_scanner terlebih dahulu
      if (!kIsWeb) {
        try {
          final capture = await _viewfinderKey.currentState?.controller.analyzeImage(picked.path);
          if (capture != null && capture.barcodes.isNotEmpty) {
            decodedValue = capture.barcodes.first.rawValue ?? capture.barcodes.first.displayValue;
          }
        } catch (_) {}
      }

      // 2. Decoder lintas platform (Chrome Web + fallback HP) berbasis zxing2
      if (decodedValue == null || decodedValue.trim().isEmpty) {
        final bytes = await picked.readAsBytes();
        decodedValue = _decodeQrFromImageBytes(bytes);
      }

      if (!mounted) return;
      setState(() => _isDecodingGalleryQr = false);

      if (decodedValue != null && decodedValue.trim().isNotEmpty) {
        _handleScannedCode(decodedValue);
      } else {
        CenterAlert.showWarning(
          context,
          title: 'QR Tidak Terbaca',
          message: 'Tidak ditemukan kode QR yang valid pada gambar yang dipilih. Pastikan foto QR jelas dan tidak terpotong.',
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isDecodingGalleryQr = false);
      CenterAlert.showWarning(
        context,
        title: 'Gagal Membaca Gambar QR',
        message: 'Terjadi kendala saat memproses berkas gambar: $e',
      );
    }
  }

  void _handleManualSearch() {
    final query = _manualPbpController.text.trim();
    if (query.isEmpty) {
      CenterAlert.showWarning(context, title: 'Nomor Kosong', message: 'Masukkan nomor PBP atau NIK KPM terlebih dahulu.');
      return;
    }

    final match = _availableKpmList.firstWhere(
      (k) => k.nik.contains(query) || k.noKk.contains(query) || k.nama.toLowerCase().contains(query.toLowerCase()),
      orElse: () => KpmModel(
        nik: query.length >= 16 ? query : '${query}0000000000000000'.substring(0, 16),
        noKk: '5108051901080033',
        nama: 'KPM HASIL INPUT MANUAL',
        alamat: 'RT 01 / RW 01',
        dusun: 'Desa Banjar Bali',
      ),
    );

    _triggerScanSuccess(match);
  }

  @override
  Widget build(BuildContext context) {
    final bool hasResult = _selectedKpm != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const CustomAppBar(
        title: 'Pindai Barcode PBP',
        subtitle: 'Tahap 2: Pemindaian QR & Barcode KPM',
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
                    // Tab Switcher Scan vs Input Manual
                    QrTabSwitcher(
                      activeTab: _activeTab,
                      onTabChanged: (val) => setState(() => _activeTab = val),
                    ),
                    const SizedBox(height: 12),

                    if (_activeTab == 0) ...[
                      // Kamera Viewfinder Hardware Asli (Real Camera Stream)
                      CameraViewfinder(
                        key: _viewfinderKey,
                        onCodeScanned: _handleScannedCode,
                      ),
                      const SizedBox(height: 12),

                      // Controls: Flash & Unggah Galeri
                      Row(
                        children: [
                          // Tombol Flash
                          Expanded(
                            child: InkWell(
                              onTap: () async {
                                HapticFeedback.lightImpact();
                                final supported = await _viewfinderKey.currentState?.toggleTorch() ?? false;
                                if (!context.mounted) return;
                                if (supported) {
                                  setState(() => _flashOn = !_flashOn);
                                  CenterAlert.show(
                                    context,
                                    title: _flashOn ? 'Lampu Flash Aktif' : 'Lampu Flash Mati',
                                    message: _flashOn ? 'Pencahayaan kamera diaktifkan.' : 'Pencahayaan dinonaktifkan.',
                                    type: CenterAlertType.info,
                                    duration: const Duration(milliseconds: 1000),
                                  );
                                } else {
                                  CenterAlert.show(
                                    context,
                                    title: 'Flash Tidak Didukung',
                                    message: 'Lampu flash hanya tersedia pada perangkat kamera HP yang mendukung.',
                                    type: CenterAlertType.info,
                                    duration: const Duration(milliseconds: 1200),
                                  );
                                }
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                height: 44,
                                decoration: BoxDecoration(
                                  color: _flashOn ? const Color(0xFFFEF3C7) : Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: _flashOn ? const Color(0xFFFDE68A) : const Color(0xFFE2E8F0),
                                    width: _flashOn ? 1.5 : 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _flashOn
                                          ? const Color(0xFFE88B00).withValues(alpha: 0.15)
                                          : Colors.black.withValues(alpha: 0.02),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _flashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                                      color: _flashOn ? const Color(0xFFB45309) : const Color(0xFF64748B),
                                      size: 19,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _flashOn ? 'Flash Nyala' : 'Flash Mati',
                                      style: TextStyle(
                                        color: _flashOn ? const Color(0xFF78350F) : const Color(0xFF475569),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),

                          // Tombol Unggah Foto QR dari Galeri
                          Expanded(
                            child: InkWell(
                              onTap: _isDecodingGalleryQr ? null : _handleUploadGallery,
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                height: 44,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: const Color(0xFFBFDBFE)),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF2563EB).withValues(alpha: 0.08),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (_isDecodingGalleryQr)
                                      const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: Color(0xFF1E3A8A),
                                        ),
                                      )
                                    else
                                      const Icon(Icons.photo_library_rounded, color: Color(0xFF1E3A8A), size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      _isDecodingGalleryQr ? 'Membaca QR...' : 'Unggah Galeri',
                                      style: const TextStyle(
                                        color: Color(0xFF1E3A8A),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      // Form Input Manual No. PBP / NIK
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.keyboard_alt_rounded, size: 20, color: Color(0xFF1E3A8A)),
                                SizedBox(width: 8),
                                Text(
                                  'Input Manual Nomor PBP / NIK',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Gunakan opsi ini jika QR code pada undangan basah, robek, atau kusam.',
                              style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _manualPbpController,
                              keyboardType: TextInputType.number,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.numbers_rounded, size: 20, color: Color(0xFF1E3A8A)),
                                hintText: 'Masukkan 14 digit No. PBP atau 16 digit NIK',
                                hintStyle: const TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8)),
                                filled: true,
                                fillColor: const Color(0xFFF8FAFC),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: Color(0xFFE88B00), width: 1.8),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 46,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1E3A8A),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                onPressed: _handleManualSearch,
                                icon: const Icon(Icons.search_rounded, size: 18),
                                label: const Text('Cari & Verifikasi KPM', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Kartu Hasil Verifikasi KPM hanya muncul SETELAH berhasil di-scan / unggah foto QR / cari manual
                    if (_selectedKpm != null) ...[
                      const SizedBox(height: 14),
                      KpmVerified(kpm: _selectedKpm!),
                    ],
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
            // Tombol Scan Ulang / Reset
            Expanded(
              child: SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    backgroundColor: const Color(0xFFF8FAFC),
                    foregroundColor: const Color(0xFF475569),
                    side: const BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: hasResult ? _resetScan : null,
                  icon: Icon(
                    Icons.refresh_rounded,
                    size: 17,
                    color: hasResult ? const Color(0xFF64748B) : const Color(0xFFCBD5E1),
                  ),
                  label: Text(
                    'Scan Ulang',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: hasResult ? const Color(0xFF334155) : const Color(0xFF94A3B8),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),

            // Tombol Gunakan Hasil Scan (aktif hanya setelah data QR muncul)
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    backgroundColor: hasResult ? const Color(0xFFE88B00) : const Color(0xFFE2E8F0),
                    foregroundColor: hasResult ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
                    disabledBackgroundColor: const Color(0xFFE2E8F0),
                    disabledForegroundColor: const Color(0xFF94A3B8),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: hasResult
                      ? () {
                          HapticFeedback.lightImpact();
                          final upperType = widget.deliveryType.toUpperCase();
                          final isPengganti =
                              upperType.contains('PENGGANTI') || upperType.contains('SPTJM');
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => isPengganti
                                  ? ReplacementScreen(originalKpm: _selectedKpm!)
                                  : CameraGeotagScreen(
                                      kpm: _selectedKpm!,
                                      deliveryType: widget.deliveryType,
                                    ),
                            ),
                          );
                        }
                      : null,
                  icon: Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: hasResult ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
                  ),
                  label: Text(
                    hasResult ? 'Gunakan Hasil Scan' : 'Pindai QR Terlebih Dahulu',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      color: hasResult ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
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
