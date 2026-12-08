import 'package:flutter/material.dart';

class DeliveryPhotoGuidance {
  final String badgeLabel;
  final IconData badgeIcon;
  final Color accentColor;
  final Color badgeBgColor;
  final Color badgeBorderColor;
  final Color badgeTextColor;
  final String ktpRoleLabel;
  final String ktpExplanation;
  final String ktpCameraGuide;
  final String recipientRoleLabel;
  final String recipientExplanation;
  final String recipientCameraGuide;

  const DeliveryPhotoGuidance({
    required this.badgeLabel,
    required this.badgeIcon,
    required this.accentColor,
    required this.badgeBgColor,
    required this.badgeBorderColor,
    required this.badgeTextColor,
    required this.ktpRoleLabel,
    required this.ktpExplanation,
    required this.ktpCameraGuide,
    required this.recipientRoleLabel,
    required this.recipientExplanation,
    required this.recipientCameraGuide,
  });

  factory DeliveryPhotoGuidance.fromDeliveryType(String deliveryType) {
    final normalized = deliveryType.toUpperCase();

    if (normalized.contains('BEDA KK') || normalized.contains('BEDAKK')) {
      return const DeliveryPhotoGuidance(
        badgeLabel: 'Perwakilan (Beda KK)',
        badgeIcon: Icons.badge_rounded,
        accentColor: Color(0xFF7C3AED),
        badgeBgColor: Color(0xFFF3E8FF),
        badgeBorderColor: Color(0xFFD8B4FE),
        badgeTextColor: Color(0xFF6B21A8),
        ktpRoleLabel: 'Perwakilan Beda KK • KTP Pengambil + Surat Kuasa',
        ktpExplanation:
            'Penerima diwakilkan oleh kerabat/tetangga beda KK. Wajib memfoto KTP asli perwakilan (pengambil) beserta Surat Kuasa resmi dari RT/Desa agar dokumen sah.',
        ktpCameraGuide:
            'Mode Perwakilan (Beda KK): Posisikan KTP asli perwakilan beserta Surat Kuasa RT/Desa di dalam bingkai oranye hingga NIK & tanda tangan terbaca jelas.',
        recipientRoleLabel: 'Perwakilan Beda KK Memegang Beras 10 Kg',
        recipientExplanation:
            'Foto diambil bersama perwakilan (beda KK) yang diberi kuasa saat memegang karung beras bantuan 10 Kg. Pastikan wajah perwakilan dan karung beras tampak jelas.',
        recipientCameraGuide:
            'Mode Perwakilan (Beda KK): Pastikan wajah perwakilan (bukan PBP awal) dan karung beras 10 Kg terlihat jelas bersamaan dalam satu bingkai.',
      );
    }

    if (normalized.contains('1 KK') || normalized.contains('1KK') || normalized.contains('PERWAKILAN')) {
      return const DeliveryPhotoGuidance(
        badgeLabel: 'Perwakilan (1 KK)',
        badgeIcon: Icons.family_restroom_rounded,
        accentColor: Color(0xFF2563EB),
        badgeBgColor: Color(0xFFEFF6FF),
        badgeBorderColor: Color(0xFFBFDBFE),
        badgeTextColor: Color(0xFF1D4ED8),
        ktpRoleLabel: 'Perwakilan 1 KK • KTP Pengambil + KK Asli',
        ktpExplanation:
            'Penerima diwakilkan oleh anggota keluarga dalam 1 Kartu Keluarga. Wajib memfoto KTP asli pengambil/perwakilan bersama KK asli yang mencantumkan nama PBP.',
        ktpCameraGuide:
            'Mode Perwakilan (1 KK): Posisikan KTP asli perwakilan bersama Kartu Keluarga (KK) asli di dalam bingkai oranye hingga NIK & nama keluarga terbaca jelas.',
        recipientRoleLabel: 'Perwakilan (1 KK) Memegang Beras 10 Kg',
        recipientExplanation:
            'Foto diambil bersama anggota keluarga (1 KK) yang mewakili pengambilan sambil memegang karung beras bantuan 10 Kg. Pastikan wajah perwakilan dan karung beras jelas.',
        recipientCameraGuide:
            'Mode Perwakilan (1 KK): Pastikan wajah anggota keluarga (1 KK) yang mewakili dan karung beras 10 Kg terlihat jelas bersamaan.',
      );
    }

    if (normalized.contains('PENGGANTI') || normalized.contains('SPTJM')) {
      return const DeliveryPhotoGuidance(
        badgeLabel: 'Pengganti (SPTJM)',
        badgeIcon: Icons.published_with_changes_rounded,
        accentColor: Color(0xFFE11D48),
        badgeBgColor: Color(0xFFFFF1F2),
        badgeBorderColor: Color(0xFFFECDD3),
        badgeTextColor: Color(0xFFBE123C),
        ktpRoleLabel: 'Penerima Pengganti • KTP Pengganti + SPTJM Desa',
        ktpExplanation:
            'Penyaluran dialihkan ke penerima pengganti sesuai SPTJM Desa. Wajib memfoto KTP asli milik penerima pengganti (bukan KTP PBP awal) hingga NIK terbaca jelas.',
        ktpCameraGuide:
            'Mode Pengganti (SPTJM): Posisikan KTP asli penerima pengganti (bukan PBP awal) di dalam bingkai oranye hingga NIK dan nama sesuai SPTJM terbaca jelas.',
        recipientRoleLabel: 'Penerima Pengganti Memegang Beras 10 Kg',
        recipientExplanation:
            'Foto diambil bersama penerima pengganti yang telah disahkan melalui SPTJM Desa sambil memegang karung beras 10 Kg sebagai bukti serah terima sah.',
        recipientCameraGuide:
            'Mode Pengganti (SPTJM): Pastikan wajah penerima pengganti dan karung beras bantuan 10 Kg terlihat jelas bersamaan.',
      );
    }

    if (normalized.contains('KOLEKTIF') || normalized.contains('3T')) {
      return const DeliveryPhotoGuidance(
        badgeLabel: 'Kolektif Daerah 3T',
        badgeIcon: Icons.local_shipping_rounded,
        accentColor: Color(0xFF059669),
        badgeBgColor: Color(0xFFECFDF5),
        badgeBorderColor: Color(0xFFA7F3D0),
        badgeTextColor: Color(0xFF047857),
        ktpRoleLabel: 'Kolektif 3T • KTP Kepala Dusun / Perwakilan Wilayah',
        ktpExplanation:
            'Penyaluran kolektif untuk wilayah 3T. Wajib memfoto KTP asli Kepala Dusun atau penanggung jawab wilayah bersama Berita Acara Kolektif BULOG.',
        ktpCameraGuide:
            'Mode Kolektif 3T: Posisikan KTP asli Kepala Dusun / perwakilan wilayah beserta Berita Acara Kolektif di dalam bingkai oranye hingga terbaca jelas.',
        recipientRoleLabel: 'Kepala Dusun / Perwakilan 3T Bersama Beras',
        recipientExplanation:
            'Foto diambil bersama Kepala Dusun atau petugas perwakilan wilayah 3T dengan karung/tumpukan beras bantuan yang diterima untuk disalurkan ke warga.',
        recipientCameraGuide:
            'Mode Kolektif 3T: Pastikan wajah Kepala Dusun / perwakilan wilayah dan karung beras bantuan terlihat jelas bersamaan.',
      );
    }

    // Default: PBP NORMAL (Penerima Langsung)
    return const DeliveryPhotoGuidance(
      badgeLabel: 'Normal (PBP Langsung)',
      badgeIcon: Icons.how_to_reg_rounded,
      accentColor: Color(0xFFE88B00),
      badgeBgColor: Color(0xFFFEF3C7),
      badgeBorderColor: Color(0xFFFDE68A),
      badgeTextColor: Color(0xFFB45309),
      ktpRoleLabel: 'PBP Langsung (Bukan Perwakilan) • KTP Asli PBP',
      ktpExplanation:
          'Penerima hadir sendiri tanpa diwakilkan. Wajib memfoto KTP asli milik PBP yang terdaftar langsung di undangan, pastikan NIK dan nama terbaca jelas tanpa silau.',
      ktpCameraGuide:
          'Mode Normal (PBP Langsung): Posisikan KTP asli milik PBP langsung (bukan perwakilan) di dalam bingkai oranye hingga NIK & nama terbaca jelas.',
      recipientRoleLabel: 'PBP Langsung (Bukan Perwakilan) Memegang Beras',
      recipientExplanation:
          'Foto diambil bersama PBP langsung (bukan perwakilan) sambil memegang karung beras bantuan 10 Kg. Pastikan wajah PBP dan karung beras tampak jelas.',
      recipientCameraGuide:
          'Mode Normal (PBP Langsung): Pastikan wajah PBP langsung (bukan perwakilan) dan karung 10 Kg Beras Bantuan terlihat jelas bersamaan.',
    );
  }
}
