/// Model untuk menyimpan data KTP yang telah diextract
class KtpData {
  final String? nik;
  final String? nama;
  final String? tempatLahir;
  final String? tanggalLahir;
  final String? jenisKelamin;
  final String? alamat;
  final String? rtRw;
  final String? kelDesa;
  final String? kecamatan;

  KtpData({
    this.nik,
    this.nama,
    this.tempatLahir,
    this.tanggalLahir,
    this.jenisKelamin,
    this.alamat,
    this.rtRw,
    this.kelDesa,
    this.kecamatan,
  });

  /// Merge ini dengan KtpData lain (gunakan untuk perbandingan 2 scan)
  KtpData merge(KtpData other) {
    return KtpData(
      nik: (nik?.isNotEmpty ?? false) ? nik : other.nik,
      nama: (nama?.isNotEmpty ?? false) ? nama : other.nama,
      tempatLahir:
          (tempatLahir?.isNotEmpty ?? false) ? tempatLahir : other.tempatLahir,
      tanggalLahir: (tanggalLahir?.isNotEmpty ?? false)
          ? tanggalLahir
          : other.tanggalLahir,
      jenisKelamin: (jenisKelamin?.isNotEmpty ?? false)
          ? jenisKelamin
          : other.jenisKelamin,
      alamat: (alamat?.isNotEmpty ?? false) ? alamat : other.alamat,
      rtRw: (rtRw?.isNotEmpty ?? false) ? rtRw : other.rtRw,
      kelDesa: (kelDesa?.isNotEmpty ?? false) ? kelDesa : other.kelDesa,
      kecamatan: (kecamatan?.isNotEmpty ?? false) ? kecamatan : other.kecamatan,
    );
  }

  /// Copy with replacement values
  KtpData copyWith({
    String? nik,
    String? nama,
    String? tempatLahir,
    String? tanggalLahir,
    String? jenisKelamin,
    String? alamat,
    String? rtRw,
    String? kelDesa,
    String? kecamatan,
  }) {
    return KtpData(
      nik: nik ?? this.nik,
      nama: nama ?? this.nama,
      tempatLahir: tempatLahir ?? this.tempatLahir,
      tanggalLahir: tanggalLahir ?? this.tanggalLahir,
      jenisKelamin: jenisKelamin ?? this.jenisKelamin,
      alamat: alamat ?? this.alamat,
      rtRw: rtRw ?? this.rtRw,
      kelDesa: kelDesa ?? this.kelDesa,
      kecamatan: kecamatan ?? this.kecamatan,
    );
  }

  /// Check if basic required fields are filled
  bool get isValid {
    return (nik?.isNotEmpty ?? false) &&
        (nama?.isNotEmpty ?? false) &&
        (alamat?.isNotEmpty ?? false);
  }

  /// Check if minimum required fields are filled (for capture/extraction)
  /// Only requires NIK and NAMA to be present
  bool get hasMinimumData {
    return (nik?.isNotEmpty ?? false) && (nama?.isNotEmpty ?? false);
  }

  @override
  String toString() {
    return 'KtpData(nik: $nik, nama: $nama, tglLahir: $tanggalLahir, alamat: $alamat)';
  }
}
