// Format tanggal & jam bahasa Indonesia (tanpa paket tambahan).

const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
];
const _bln = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

String _dua(int n) => n.toString().padLeft(2, '0');

String jam(DateTime t) => '${_dua(t.hour)}.${_dua(t.minute)}';

bool samaHari(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

DateTime awalHari(DateTime t) => DateTime(t.year, t.month, t.day);

/// "Selasa, 2 Des, 09.14"
String tglPendek(DateTime t) => '${_hari[t.weekday - 1]}, ${t.day} ${_bln[t.month - 1]}, ${jam(t)}';

/// "Senin, 30 November 2026"
String tglPanjang(DateTime t) =>
    '${_hari[t.weekday - 1]}, ${t.day} ${_bulan[t.month - 1]} ${t.year}';

/// "30 Nov 2026"
String tglNota(DateTime t) => '${t.day} ${_bln[t.month - 1]} ${t.year}';

/// "November 2026"
String bulanTahun(DateTime t) => '${_bulan[t.month - 1]} ${t.year}';

/// "Hari ini, 08.40" / "Kemarin, 15.30" / "Senin 23 Nov"
String tglRelatif(DateTime t, {bool denganJam = true}) {
  final kini = DateTime.now();
  if (samaHari(t, kini)) return denganJam ? 'Hari ini, ${jam(t)}' : 'Hari ini';
  if (samaHari(t, kini.subtract(const Duration(days: 1)))) {
    return denganJam ? 'Kemarin, ${jam(t)}' : 'Kemarin';
  }
  return '${_hari[t.weekday - 1]} ${t.day} ${_bln[t.month - 1]}';
}

/// "Sabtu, 5 Des"
String tglHari(DateTime t) => '${_hari[t.weekday - 1]}, ${t.day} ${_bln[t.month - 1]}';
