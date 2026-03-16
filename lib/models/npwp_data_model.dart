/// Model untuk menyimpan data NPWP yang telah diextract
class NpwpData {
  final String? npwp;

  NpwpData({
    this.npwp,
  });

  /// Merge ini dengan NpwpData lain (gunakan untuk perbandingan 2 scan)
  NpwpData merge(NpwpData other) {
    return NpwpData(
      npwp: (npwp?.isNotEmpty ?? false) ? npwp : other.npwp,
    );
  }

  /// Copy with replacement values
  NpwpData copyWith({
    String? npwp,
  }) {
    return NpwpData(
      npwp: npwp ?? this.npwp,
    );
  }

  @override
  String toString() {
    return 'NpwpData(npwp: $npwp)';
  }
}
