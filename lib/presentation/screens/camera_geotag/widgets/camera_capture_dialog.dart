import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'delivery_photo_guidance.dart';

class CameraCaptureDialog extends StatefulWidget {
  final String title;
  final String guideText;
  final ValueChanged<String> onPhotoCaptured;
  final bool isKtp;
  final DeliveryPhotoGuidance? guidance;

  const CameraCaptureDialog({
    super.key,
    required this.title,
    required this.guideText,
    required this.onPhotoCaptured,
    this.isKtp = false,
    this.guidance,
  });

  @override
  State<CameraCaptureDialog> createState() => _CameraCaptureDialogState();
}

class _CameraCaptureDialogState extends State<CameraCaptureDialog> {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  int _selectedCameraIndex = 0;

  bool _isInitializingCamera = true;
  bool _isCameraReady = false;
  String? _cameraError;

  bool _isCapturing = false;
  bool _flashAnimation = false;
  int _sampleIndex = 0;

  late final List<String> _sampleImages;

  @override
  void initState() {
    super.initState();
    if (widget.isKtp) {
      _sampleImages = [
        'https://images.unsplash.com/photo-1586771107445-d3ca888129ff?q=80&w=600',
        'https://images.unsplash.com/photo-1618042164219-62c820f10723?q=80&w=600',
      ];
    } else {
      _sampleImages = [
        'https://images.unsplash.com/photo-1544717305-2782549b5136?q=80&w=600',
        'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=600',
        'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?q=80&w=600',
      ];
    }
    _initHardwareCamera();
  }

  Future<void> _initHardwareCamera() async {
    setState(() {
      _isInitializingCamera = true;
      _cameraError = null;
    });

    try {
      final cameras = await availableCameras();
      if (!mounted) return;

      if (cameras.isEmpty) {
        setState(() {
          _isInitializingCamera = false;
          _isCameraReady = false;
          _cameraError = 'Perangkat kamera / webcam tidak ditemukan.';
        });
        return;
      }

      _cameras = cameras;
      // Prioritaskan kamera belakang pada HP; pada laptop otomatis memilih webcam pertama
      final backIdx = cameras.indexWhere((c) => c.lensDirection == CameraLensDirection.back);
      _selectedCameraIndex = backIdx >= 0 ? backIdx : 0;

      await _startCameraController(_cameras[_selectedCameraIndex]);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isInitializingCamera = false;
        _isCameraReady = false;
        _cameraError = 'Izin kamera belum aktif atau webcam sedang dipakai aplikasi lain.';
      });
    }
  }

  Future<void> _startCameraController(CameraDescription camera) async {
    final oldController = _cameraController;
    _cameraController = null;
    if (mounted) {
      setState(() {
        _isCameraReady = false;
        _isInitializingCamera = true;
      });
    }
    await oldController?.dispose();

    final controller = CameraController(
      camera,
      kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
        _isCameraReady = true;
        _isInitializingCamera = false;
        _cameraError = null;
      });
    } catch (e) {
      await controller.dispose();
      if (!mounted) return;
      setState(() {
        _isCameraReady = false;
        _isInitializingCamera = false;
        _cameraError = 'Gagal membuka lensa kamera. Pastikan izin kamera di browser/HP diizinkan.';
      });
    }
  }

  Future<void> _switchCameraOrSample() async {
    HapticFeedback.selectionClick();
    if (_cameras.length > 1 && _isCameraReady) {
      _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
      await _startCameraController(_cameras[_selectedCameraIndex]);
    } else if (!_isCameraReady) {
      setState(() {
        _sampleIndex++;
      });
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _takePicture() async {
    if (_isCapturing) return;
    HapticFeedback.heavyImpact();

    setState(() {
      _flashAnimation = true;
      _isCapturing = true;
    });

    await Future.delayed(const Duration(milliseconds: 110));
    if (!mounted) return;
    setState(() {
      _flashAnimation = false;
    });

    // Jika kamera fisik / webcam aktif, ambil tangkapan gambar asli
    if (_isCameraReady && _cameraController != null && _cameraController!.value.isInitialized) {
      try {
        final XFile captured = await _cameraController!.takePicture();
        if (!mounted) return;
        widget.onPhotoCaptured(captured.path);
        Navigator.pop(context);
        return;
      } catch (e) {
        debugPrint('Gagal takePicture webcam/kamera: $e');
        if (!mounted) return;
        setState(() {
          _isCapturing = false;
          _cameraError = 'Gagal memotret dari kamera. Silakan coba lagi atau unggah dari galeri.';
        });
        return;
      }
    }

    // Fallback simulasi jika perangkat tidak memiliki kamera
    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    final selected = _sampleImages[_sampleIndex % _sampleImages.length];
    widget.onPhotoCaptured(selected);
    Navigator.pop(context);
  }

  Future<void> _pickFromGallery() async {
    if (_isCapturing) return;
    try {
      HapticFeedback.lightImpact();
      final picker = ImagePicker();
      final XFile? photo = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (photo != null) {
        widget.onPhotoCaptured(photo.path);
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('Error gallery: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final timeStr =
        'WITA ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      backgroundColor: Colors.black,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          color: Colors.black,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header Dialog (Di luar platform view agar 100% mudah diklik di Chrome Web)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                color: const Color(0xFF0F172A),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _isCameraReady
                            ? const Color(0xFF22C55E)
                            : (_isInitializingCamera ? const Color(0xFFF59E0B) : const Color(0xFF94A3B8)),
                        shape: BoxShape.circle,
                        boxShadow: _isCameraReady
                            ? [
                                BoxShadow(
                                  color: const Color(0xFF22C55E).withValues(alpha: 0.7),
                                  blurRadius: 6,
                                ),
                              ]
                            : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.white),
                          ),
                          Text(
                            _isCameraReady
                                ? 'Kamera Fisik / Webcam Aktif'
                                : (_isInitializingCamera ? 'Mengaktifkan sensor kamera...' : 'Mode Cadangan / Galeri'),
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: _isCameraReady ? const Color(0xFF34D399) : const Color(0xFFFBBF24),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!_isCameraReady && !_isInitializingCamera)
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFF59E0B),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: _initHardwareCamera,
                        child: const Text('Coba Lagi', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800)),
                      ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white70, size: 20),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),

              // Viewfinder Kamera Live (Webcam Laptop di Chrome & Kamera HP Android/iOS)
              SizedBox(
                height: 290,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // 1. Live Stream Kamera atau Fallback
                    if (_isCameraReady && _cameraController != null)
                      Container(
                        color: Colors.black,
                        alignment: Alignment.center,
                        child: CameraPreview(_cameraController!),
                      )
                    else if (_isInitializingCamera)
                      Container(
                        color: const Color(0xFF0F172A),
                        child: const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(color: Color(0xFFE88B00), strokeWidth: 3),
                              SizedBox(height: 12),
                              Text(
                                'Membuka Kamera / Webcam...',
                                style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Izinkan akses kamera bila muncul permintaan browser/HP',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.white54, fontSize: 9.5),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            _sampleImages[_sampleIndex % _sampleImages.length],
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: const Color(0xFF1E293B),
                              child: const Center(
                                child: Icon(Icons.camera_rounded, color: Colors.white38, size: 48),
                              ),
                            ),
                          ),
                          Container(
                            color: Colors.black.withValues(alpha: 0.55),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.videocam_off_rounded, color: Color(0xFFF59E0B), size: 32),
                                const SizedBox(height: 6),
                                Text(
                                  _cameraError ?? 'Kamera tidak tersedia',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Gunakan tombol Galeri di bawah atau tekan tombol jepret untuk simulasi.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.white70, fontSize: 9.5),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                    // 2. Grid Panduan & Sudut Bidik (Visual Only - IgnorePointer)
                    IgnorePointer(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.white24, width: 1),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Divider(color: Colors.white12, height: 1),
                                Divider(color: Colors.white12, height: 1),
                              ],
                            ),
                          ),

                          // Bingkai target (Rasio KTP vs Potret Penerima + Beras)
                          Center(
                            child: Container(
                              width: widget.isKtp ? 240 : 200,
                              height: widget.isKtp ? 150 : 200,
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFFE88B00), width: 2.2),
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),

                          // Geotag Watermark Overlay
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              color: Colors.black.withValues(alpha: 0.78),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Flexible(
                                    child: Text(
                                      '📍 GPS: -8.1124, 115.0876 (±2.4m RTK)',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Color(0xFF34D399),
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    timeStr,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 3. White Shutter Flash Effect
                    if (_flashAnimation) Container(color: Colors.white),

                    // 4. Loading overlay saat memproses
                    if (_isCapturing && !_flashAnimation)
                      Container(
                        color: Colors.black.withValues(alpha: 0.7),
                        child: const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(color: Color(0xFFE88B00), strokeWidth: 3.5),
                              SizedBox(height: 12),
                              Text(
                                'Menyematkan Geotag & Watermark...',
                                style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Bottom Control Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                color: const Color(0xFF0F172A),
                child: Column(
                  children: [
                    if (widget.guidance != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: widget.guidance!.badgeBgColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: widget.guidance!.badgeBorderColor),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(widget.guidance!.badgeIcon, size: 13, color: widget.guidance!.badgeTextColor),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                widget.guidance!.badgeLabel,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: widget.guidance!.badgeTextColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Text(
                      widget.guideText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFFCBD5E1),
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Tombol Putar Lensa / Ganti Kamera
                        InkWell(
                          onTap: _switchCameraOrSample,
                          borderRadius: BorderRadius.circular(14),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.cameraswitch_rounded, color: Colors.white, size: 22),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Putar Lensa',
                                style: TextStyle(fontSize: 9.5, color: Color(0xFF94A3B8), fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),

                        // Shutter Button (Jepret Webcam / Kamera Asli)
                        GestureDetector(
                          onTap: (_isCapturing || _isInitializingCamera) ? null : _takePicture,
                          child: Opacity(
                            opacity: (_isCapturing || _isInitializingCamera) ? 0.5 : 1.0,
                            child: Container(
                              width: 66,
                              height: 66,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 4),
                                color: const Color(0xFFE88B00),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFE88B00).withValues(alpha: 0.4),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Icon(Icons.camera_alt_rounded, color: Colors.black, size: 28),
                              ),
                            ),
                          ),
                        ),

                        // Tombol Unggah dari Galeri
                        InkWell(
                          onTap: _pickFromGallery,
                          borderRadius: BorderRadius.circular(14),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E3A8A).withValues(alpha: 0.5),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFF60A5FA).withValues(alpha: 0.4)),
                                ),
                                child: const Icon(Icons.photo_library_rounded, color: Colors.white, size: 22),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Galeri',
                                style: TextStyle(fontSize: 9.5, color: Color(0xFF93C5FD), fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
