import 'package:flutter/foundation.dart';
import '../models/kpm_model.dart';

class BastRecord {
  final String id;
  final String bastNo;
  final String nama;
  final String nik;
  final String noKk;
  final String pbpNo;
  final String waktu;
  final String jenis; // 'PBP NORMAL', 'PERWAKILAN (1 KK)', 'PERWAKILAN (BEDA KK)', 'ALUR PENGGANTI (SPTJM)', 'KOLEKTIF DAERAH 3T'
  final String imageUrl;
  final String ktpPhotoUrl;
  final String? kolektifVerificationPhotoUrl;
  final String lokasi;
  final bool isSynced;
  final String? replacedName;
  final String? representativeName;
  final String? verificationNote;
  final bool isDummy;

  BastRecord({
    required this.id,
    required this.bastNo,
    required this.nama,
    required this.nik,
    this.noKk = '5108060101750001',
    required this.pbpNo,
    required this.waktu,
    required this.jenis,
    this.imageUrl = 'assets/images/contoh_penerima_beras.jpg',
    this.ktpPhotoUrl = 'assets/images/contoh_ktp.jpg',
    this.kolektifVerificationPhotoUrl,
    this.lokasi = 'Banjar Bali, Buleleng',
    this.isSynced = true,
    this.replacedName,
    this.representativeName,
    this.verificationNote,
    this.isDummy = false,
  });

  bool get isKolektif {
    final upper = jenis.toUpperCase();
    return upper.contains('KOLEKTIF') || upper.contains('3T');
  }

  bool get isPendingKolektifPhoto =>
      isKolektif && (kolektifVerificationPhotoUrl == null || kolektifVerificationPhotoUrl!.isEmpty);

  BastRecord copyWith({
    String? kolektifVerificationPhotoUrl,
    String? verificationNote,
    bool? isSynced,
  }) {
    return BastRecord(
      id: id,
      bastNo: bastNo,
      nama: nama,
      nik: nik,
      noKk: noKk,
      pbpNo: pbpNo,
      waktu: waktu,
      jenis: jenis,
      imageUrl: imageUrl,
      ktpPhotoUrl: ktpPhotoUrl,
      kolektifVerificationPhotoUrl: kolektifVerificationPhotoUrl ?? this.kolektifVerificationPhotoUrl,
      lokasi: lokasi,
      isSynced: isSynced ?? this.isSynced,
      replacedName: replacedName,
      representativeName: representativeName,
      verificationNote: verificationNote ?? this.verificationNote,
      isDummy: isDummy,
    );
  }
}

/// In-Memory Database Sementara (Menyimpan data dummy 5 fitur penyaluran + transaksi baru selama sesi aktif)
class BastRepository extends ChangeNotifier {
  static final BastRepository _instance = BastRepository._internal();
  static BastRepository get instance => _instance;
  BastRepository._internal() {
    _initPbpData();
    _initDummyRecords();
  }

  /// Total Kuota Alokasi Titik Bagi Desa Banjar Bali
  final int totalQuota = 48;

  /// Daftar penampung transaksi sementara di RAM
  final List<BastRecord> _records = [];

  /// Daftar master Penerima Bantuan Pangan (PBP) di titik bagi
  final List<KpmModel> _pbpList = [];

  void _initPbpData() {
    _pbpList.clear();
    _pbpList.addAll(KpmModel.sampleData);
  }

  /// Data dummy perwakilan masing-masing 5 fitur penyaluran agar detail tiap alur bisa dilihat di Pencarian PBP
  void _initDummyRecords() {
    _records.clear();
    _records.addAll([
      // 1. Fitur Normal (PBP Langsung)
      BastRecord(
        id: 'dummy-normal-01',
        bastNo: 'BAST-202507230942001',
        nama: 'JRO NYOMAN SETIASIH',
        nik: '5108061204780003',
        noKk: '5108061901080015',
        pbpNo: '51080612047800',
        waktu: 'Hari ini, 09:42 WITA',
        jenis: 'PBP NORMAL',
        imageUrl: 'assets/images/contoh_penerima_beras.jpg',
        ktpPhotoUrl: 'assets/images/contoh_ktp.jpg',
        lokasi: 'Banjar Dinas Bale Agung, RT 01, Banjar Bali',
        isSynced: true,
        verificationNote:
            'PBP hadir langsung tanpa diwakilkan. Terverifikasi melalui Foto KTP Asli PBP + Foto PBP memegang beras 10 Kg dengan GPS Geotag (±2.4m).',
        isDummy: true,
      ),

      // 2. Fitur Perwakilan (1 KK)
      BastRecord(
        id: 'dummy-1kk-02',
        bastNo: 'BAST-202507230955002',
        nama: 'I MADE SUKADANA',
        nik: '5108060503750002',
        noKk: '5108061901080021',
        pbpNo: '51080605037500',
        waktu: 'Hari ini, 09:55 WITA',
        jenis: 'PERWAKILAN (1 KK)',
        imageUrl: 'assets/images/contoh_penerima_beras.jpg',
        ktpPhotoUrl: 'assets/images/contoh_ktp.jpg',
        lokasi: 'Banjar Dinas Bale Agung, RT 02, Banjar Bali',
        isSynced: true,
        representativeName: 'NI KETUT SARI (Istri — 1 KK)',
        verificationNote:
            'Diterima perwakilan keluarga dalam 1 KK. Terverifikasi melalui Foto KTP Pengambil + KK Asli serta Foto Perwakilan memegang beras 10 Kg.',
        isDummy: true,
      ),

      // 3. Fitur Perwakilan (Beda KK)
      BastRecord(
        id: 'dummy-bedakk-03',
        bastNo: 'BAST-202507231012003',
        nama: 'NI WAYAN SUARTINI',
        nik: '5108064408690004',
        noKk: '5108061203090044',
        pbpNo: '51080644086900',
        waktu: 'Hari ini, 10:12 WITA',
        jenis: 'PERWAKILAN (BEDA KK)',
        imageUrl: 'assets/images/contoh_penerima_beras.jpg',
        ktpPhotoUrl: 'assets/images/contoh_ktp.jpg',
        lokasi: 'Banjar Bali, RT 03 / RW 02, Buleleng',
        isSynced: true,
        representativeName: 'I KOMANG BUDIARTA (Kerabat — Surat Kuasa RT/Desa)',
        verificationNote:
            'Diterima perwakilan beda KK karena PBP berhalangan sementara. Terverifikasi Foto KTP Perwakilan + Surat Kuasa resmi RT/Desa dan Foto Beras 10 Kg.',
        isDummy: true,
      ),

      // 4. Fitur Pengganti (SPTJM Desa)
      BastRecord(
        id: 'dummy-sptjm-04',
        bastNo: 'BAST-202507231030004',
        nama: 'LUH SUMANTRI ARYANI',
        nik: '5108065209840002',
        noKk: '5108061204090011',
        pbpNo: '51080652098400',
        waktu: 'Hari ini, 10:30 WITA',
        jenis: 'ALUR PENGGANTI (SPTJM)',
        imageUrl: 'assets/images/contoh_penerima_beras.jpg',
        ktpPhotoUrl: 'assets/images/contoh_ktp.jpg',
        lokasi: 'Banjar Dinas Bale Agung, RT 02 / RW 01, Banjar Bali',
        isSynced: true,
        replacedName: 'I Gede Suardika (Alm — SPTJM Desa)',
        verificationNote:
            'Penggantian PBP disahkan melalui Form SPTJM Desa (No. SPTJM-510806-2024-008). Terverifikasi Foto KTP Penerima Pengganti + Foto Serah Terima Beras 10 Kg.',
        isDummy: true,
      ),

      // 5. Fitur Kolektif Daerah 3T
      BastRecord(
        id: 'dummy-kolektif-05',
        bastNo: 'BAST-202507231048005',
        nama: 'I PUTU WIRAWAN (KOLEKTIF 3T)',
        nik: '5108061507800009',
        noKk: '5108061507080088',
        pbpNo: '51080615078000',
        waktu: 'Hari ini, 10:48 WITA',
        jenis: 'KOLEKTIF DAERAH 3T',
        imageUrl: 'assets/images/contoh_penerima_beras.jpg',
        ktpPhotoUrl: 'assets/images/contoh_ktp.jpg',
        kolektifVerificationPhotoUrl:
            'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?q=80&w=600',
        lokasi: 'Dusun Pelosok Banjar Atas (Wilayah 3T), Buleleng',
        isSynced: true,
        representativeName: 'I GEDE DHARMA PUTRA (Kepala Dusun — Kolektif 3T)',
        verificationNote:
            'Penyaluran kolektif daerah 3T melalui Kepala Dusun. Terverifikasi menggunakan Kamera Verifikasi Kolektif + Berita Acara Kolektif BULOG (tanpa TTD).',
        isDummy: true,
      ),
    ]);
  }

  List<BastRecord> get records => List.unmodifiable(_records);
  List<KpmModel> get allPbp => List.unmodifiable(_pbpList);
  List<KpmModel> get pendingPbp => _pbpList.where((k) => !k.isDiserahkan).toList();
  List<KpmModel> get deliveredPbp => _pbpList.where((k) => k.isDiserahkan).toList();

  int get distributedCount => _records.length;
  int get remainingCount => (totalQuota - distributedCount).clamp(0, totalQuota);
  double get percentage => totalQuota > 0 ? (distributedCount / totalQuota) * 100 : 0.0;
  int get totalKg => distributedCount * 10;
  int get totalTargetKg => totalQuota * 10;

  // Hitungan Kategori
  int get normalCount => _records.where((r) => r.jenis.contains('NORMAL')).length;
  int get replacementCount => _records.where((r) => r.jenis.contains('PENGGANTI')).length;
  int get representativeCount => _records.where((r) => r.jenis.contains('PERWAKILAN')).length;
  int get kolektifCount =>
      _records.where((r) => r.jenis.contains('KOLEKTIF') || r.jenis.contains('3T')).length;

  /// Tambah data BAST baru ke database in-memory & perbarui status master PBP
  void addRecord(BastRecord record) {
    _records.insert(0, record); // Muncul paling atas di laporan & riwayat

    // Sinkronkan ke daftar master PBP
    final index = _pbpList.indexWhere(
      (k) => k.nik == record.nik || k.nama.toLowerCase() == record.nama.toLowerCase(),
    );

    if (index != -1) {
      _pbpList[index] = _pbpList[index].copyWith(
        isDiserahkan: true,
        status: 'SUDAH_DITERIMA',
        nomorBast: record.bastNo,
        waktuSerah: record.waktu,
        isSptjm: record.jenis.contains('PENGGANTI'),
        namaPengganti: record.replacedName,
      );
    } else {
      // Jika KPM baru (pengganti atau input manual yang belum ada di daftar awal), tambahkan ke master PBP
      _pbpList.insert(
        0,
        KpmModel(
          nik: record.nik,
          noKk: record.noKk,
          nama: record.nama,
          alamat: record.lokasi,
          dusun: 'Desa Banjar Bali',
          isDiserahkan: true,
          status: 'SUDAH_DITERIMA',
          nomorBast: record.bastNo,
          waktuSerah: record.waktu,
          isSptjm: record.jenis.contains('PENGGANTI'),
          namaPengganti: record.replacedName,
        ),
      );
    }

    notifyListeners();
  }

  /// Update catatan atau jadwal KPM
  void updatePbpNote(String nik, String note) {
    final index = _pbpList.indexWhere((k) => k.nik == nik);
    if (index != -1) {
      _pbpList[index] = _pbpList[index].copyWith(note: note);
      notifyListeners();
    }
  }

  /// Melengkapi foto verifikasi kolektif pada data BAST yang sebelumnya disimpan sementara
  void updateKolektifVerificationPhoto(String recordId, String photoPath) {
    final index = _records.indexWhere((r) => r.id == recordId || r.bastNo == recordId);
    if (index != -1) {
      _records[index] = _records[index].copyWith(
        kolektifVerificationPhotoUrl: photoPath,
        isSynced: true,
        verificationNote:
            'Penyaluran kolektif daerah 3T terverifikasi melalui Kamera Verifikasi Kolektif & GPS Geotag (tanpa TTD).',
      );
      notifyListeners();
    }
  }

  /// Muat ulang data dummy bawaan 5 fitur penyaluran
  void resetToDummySamples() {
    _initPbpData();
    _initDummyRecords();
    notifyListeners();
  }

  /// Reset manual database kembali kosong
  void clear() {
    _records.clear();
    _initPbpData();
    notifyListeners();
  }
}
