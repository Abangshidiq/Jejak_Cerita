// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'Jejak Cerita';

  @override
  String get home => 'Beranda';

  @override
  String get story => 'Cerita';

  @override
  String get stories => 'Cerita';

  @override
  String get album => 'Album';

  @override
  String get albums => 'Album';

  @override
  String get profile => 'Profil';

  @override
  String get favorite => 'Favorit';

  @override
  String get settings => 'Pengaturan';

  @override
  String get language => 'Bahasa';

  @override
  String get login => 'Masuk';

  @override
  String get logout => 'Keluar';

  @override
  String get register => 'Daftar';

  @override
  String get signUp => 'Daftar';

  @override
  String get google => 'Google';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Lupa Password?';

  @override
  String get alreadyHaveAccount => 'Sudah punya akun?';

  @override
  String get dontHaveAccount => 'Belum punya akun?';

  @override
  String get welcomeBack => 'Selamat datang kembali!';

  @override
  String get loginContinue => 'Masuk untuk melanjutkan.';

  @override
  String get orSignInWith => 'Atau masuk dengan';

  @override
  String get orSignUpWith => 'Atau daftar dengan';

  @override
  String get halo => 'Halo!';

  @override
  String haloName(Object name) {
    return 'Halo, $name!';
  }

  @override
  String get search => 'Cari';

  @override
  String get searchAlbum => 'Cari album...';

  @override
  String get searchStory => 'Cari cerita...';

  @override
  String get searchLocation => 'Cari lokasi...';

  @override
  String get searchAll => 'Cari album, cerita, atau lokasi...';

  @override
  String get title => 'Judul';

  @override
  String get description => 'Deskripsi';

  @override
  String get location => 'Lokasi';

  @override
  String get pickLocation => 'Pilih Lokasi';

  @override
  String get chooseLocation => 'Pilih lokasi';

  @override
  String get save => 'Simpan';

  @override
  String get saveStory => 'Simpan Cerita';

  @override
  String get add => 'Tambah';

  @override
  String get addStory => 'Tambah Cerita';

  @override
  String get addPhoto => 'Tambah Foto';

  @override
  String get createStory => 'Buat Cerita';

  @override
  String get createAlbum => 'Buat Album';

  @override
  String get edit => 'Ubah';

  @override
  String get editStory => 'Ubah Cerita';

  @override
  String get editAlbum => 'Ubah Album';

  @override
  String get editPhoto => 'Ubah Foto';

  @override
  String get changePhoto => 'Ubah Foto';

  @override
  String get changeName => 'Ganti Nama';

  @override
  String get delete => 'Hapus';

  @override
  String get deleteStory => 'Hapus Cerita';

  @override
  String get deleteAlbum => 'Hapus Album';

  @override
  String get cancel => 'Batal';

  @override
  String get yes => 'Ya';

  @override
  String get no => 'Tidak';

  @override
  String get warning => 'Peringatan';

  @override
  String get lastWarning => 'Peringatan Terakhir';

  @override
  String get deleteAlbumQuestion => 'Hapus album?';

  @override
  String get deleteAlbumConfirm => 'Yakin ingin menghapus album ini?';

  @override
  String get deleteStoryConfirm =>
      'Apakah kamu yakin ingin menghapus cerita ini?';

  @override
  String get deleteStoryWarning =>
      'Cerita yang sudah dihapus akan hilang permanen, masih yakin ingin menghapus cerita ini?';

  @override
  String get stillDeleteStory => 'Tetap ingin menghapus cerita?';

  @override
  String get storySaved => 'Cerita berhasil disimpan';

  @override
  String get storyUpdated => 'Cerita berhasil diperbarui';

  @override
  String get storyDeleted => 'Cerita berhasil dihapus';

  @override
  String get albumCreated => 'Album berhasil dibuat';

  @override
  String get profilePhotoUpdated => 'Foto profil berhasil diubah';

  @override
  String get nameUpdated => 'Nama berhasil diubah';

  @override
  String get loginGoogleSuccess => 'Login Google berhasil';

  @override
  String get registerSuccess => 'Pendaftaran berhasil';

  @override
  String get emptyAlbum => 'Belum ada album';

  @override
  String get emptyStory => 'Belum ada cerita';

  @override
  String get emptyStoryAlbum => 'Belum ada cerita di album';

  @override
  String get emptyLocation => 'Belum ada lokasi';

  @override
  String get latestStory => 'Cerita Terbaru';

  @override
  String storyCount(Object count) {
    return '$count cerita';
  }

  @override
  String get albumName => 'Nama album';

  @override
  String get enterAlbumTitle => 'Masukkan judul album';

  @override
  String get enterNewName => 'Masukkan nama baru';

  @override
  String get emptyField => 'Semua field harus diisi';

  @override
  String get titleRequired => 'Judul album wajib diisi';

  @override
  String get titleContentRequired => 'Judul dan isi wajib diisi';

  @override
  String get passwordNotMatch => 'Password tidak sama';

  @override
  String get albumNotFound => 'Album dengan nama tersebut belum ada';

  @override
  String get allStoryAdded => 'Semua cerita sudah ada di album';

  @override
  String get withoutAlbum => 'Kosongkan jika tanpa album';

  @override
  String get copyIdSuccess => 'ID berhasil disalin';

  @override
  String get changeNameLimit => 'Nama hanya bisa diganti setiap 14 hari';

  @override
  String get joinJejakCerita => 'Gabung Jejak Cerita!';

  @override
  String errorTakePhoto(Object error) {
    return 'Gagal mengambil foto: $error';
  }

  @override
  String errorChangeName(Object error) {
    return 'Gagal mengganti nama: $error';
  }

  @override
  String errorSaveStory(Object error) {
    return 'Gagal menyimpan cerita: $error';
  }

  @override
  String errorUpdate(Object error) {
    return 'Gagal memperbarui: $error';
  }

  @override
  String errorUploadPhoto(Object error) {
    return 'Gagal mengunggah foto: $error';
  }

  @override
  String googleLoginError(Object error) {
    return 'Login Google gagal: $error';
  }

  @override
  String generalError(Object error) {
    return 'Error: $error';
  }

  @override
  String get id => 'ID';

  @override
  String get locationPermissionsDenied => 'Izin lokasi ditolak';
}
