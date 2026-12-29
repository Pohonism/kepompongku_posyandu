/// Konstanta seluruh path rute aplikasi KepompongKu Posyandu.
abstract final class AppRoutes {
  // Umum & Auth (Layar #1, #2, #3 + Registrasi 2 Role F1)
  static const String welcome = '/welcome';
  static const String parentLogin = '/login/orang-tua';
  static const String cadreLogin = '/login/kader';
  static const String register = '/register';

  // Sisi Orang Tua — StatefulShellRoute (Layar #4, #5)
  static const String parentHome = '/orang-tua/beranda';
  static const String childGrowth = '/orang-tua/perkembangan';

  // Sisi Kader — StatefulShellRoute (Layar #6, #8, #9)
  static const String cadreQueue = '/kader/antrean';
  static const String cadreSchedule = '/kader/jadwal';
  static const String cadreHistory = '/kader/riwayat';

  // Sisi Kader — Stack Routes (Layar #7, #10, #11)
  static const String childExaminationPattern =
      '/kader/pemeriksaan/:queueEntryId';
  static String childExamination(String queueEntryId) =>
      '/kader/pemeriksaan/$queueEntryId';

  static const String cadreAccount = '/kader/akun';
  static const String parentRegistration = '/kader/daftar-orang-tua';
  static const String familyManagement = '/kader/kelola-keluarga';

  // Galeri Internal Debug (Hanya kDebugMode)
  static const String devGallery = '/dev/gallery';
}
