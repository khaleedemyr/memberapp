import 'package:flutter/material.dart';
import '../services/language_service.dart';

class AppLocalizations {
  final Locale locale;
  
  AppLocalizations(this.locale);
  
  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }
  
  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();
  
  static Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }
  
  // Common
  String get appName => locale.languageCode == 'id' ? 'Justus Group' : 'Justus Group';
  String get loading => locale.languageCode == 'id' ? 'Memuat...' : 'Loading...';
  String get error => locale.languageCode == 'id' ? 'Terjadi kesalahan' : 'An error occurred';
  String get retry => locale.languageCode == 'id' ? 'Coba Lagi' : 'Retry';
  String get cancel => locale.languageCode == 'id' ? 'Batal' : 'Cancel';
  String get save => locale.languageCode == 'id' ? 'Simpan' : 'Save';
  String get delete => locale.languageCode == 'id' ? 'Hapus' : 'Delete';
  String get edit => locale.languageCode == 'id' ? 'Edit' : 'Edit';
  String get back => locale.languageCode == 'id' ? 'Kembali' : 'Back';
  String get next => locale.languageCode == 'id' ? 'Selanjutnya' : 'Next';
  String get done => locale.languageCode == 'id' ? 'Selesai' : 'Done';
  String get close => locale.languageCode == 'id' ? 'Tutup' : 'Close';
  String get confirm => locale.languageCode == 'id' ? 'Konfirmasi' : 'Confirm';
  String get yes => locale.languageCode == 'id' ? 'Ya' : 'Yes';
  String get no => locale.languageCode == 'id' ? 'Tidak' : 'No';
  
  // Navigation
  String get home => locale.languageCode == 'id' ? 'BERANDA' : 'HOME';
  String get brand => locale.languageCode == 'id' ? 'BRAND' : 'BRAND';
  String get reward => locale.languageCode == 'id' ? 'REWARD' : 'REWARD';
  String get whatsOn => locale.languageCode == 'id' ? 'WHAT\'S ON' : 'WHAT\'S ON';
  String get notif => locale.languageCode == 'id' ? 'NOTIF' : 'NOTIF';
  
  // Settings
  String get settings => locale.languageCode == 'id' ? 'PENGATURAN' : 'SETTINGS';
  String get allowNotification => locale.languageCode == 'id' ? 'IZINKAN NOTIFIKASI' : 'ALLOW NOTIFICATION';
  String get allowNotificationDesc => locale.languageCode == 'id' 
      ? 'Untuk pengingat JUST-Points & voucher yang akan kedaluwarsa' 
      : 'For JUST-Points & vouchers expiration reminder';
  String get changePassword => locale.languageCode == 'id' ? 'UBAH PASSWORD' : 'CHANGE PASSWORD';
  String get changeMobileNumber => locale.languageCode == 'id' ? 'UBAH NOMOR HP' : 'CHANGE MOBILE NUMBER';
  String get termConditions => locale.languageCode == 'id' ? 'SYARAT & KETENTUAN' : 'TERM & CONDITIONS';
  String get contactUs => locale.languageCode == 'id' ? 'HUBUNGI KAMI' : 'CONTACT US';
  String get myFeedback => locale.languageCode == 'id' ? 'MASUKAN SAYA' : 'MY FEEDBACK';
  String get aboutUs => locale.languageCode == 'id' ? 'TENTANG KAMI' : 'ABOUT US';
  String get appVersion => locale.languageCode == 'id' ? 'INFO VERSI APLIKASI' : 'APP VERSION';
  String get updateAvailable => locale.languageCode == 'id' ? 'Pembaruan Tersedia' : 'Update Available';
  String get currentVersion => locale.languageCode == 'id' ? 'Versi Saat Ini' : 'Current Version';
  String get latestVersion => locale.languageCode == 'id' ? 'Versi Terbaru' : 'Latest Version';
  String get whatsNew => locale.languageCode == 'id' ? 'Yang Baru' : "What's New";
  String get later => locale.languageCode == 'id' ? 'Nanti' : 'Later';
  String get updateNow => locale.languageCode == 'id' ? 'Perbarui' : 'Update Now';
  String get logOut => locale.languageCode == 'id' ? 'KELUAR' : 'LOG OUT';
  String get language => locale.languageCode == 'id' ? 'BAHASA' : 'LANGUAGE';
  String get selectLanguage => locale.languageCode == 'id' ? 'Pilih Bahasa' : 'Select Language';
  String get indonesia => locale.languageCode == 'id' ? 'Indonesia' : 'Indonesia';
  String get english => locale.languageCode == 'id' ? 'English' : 'English';
  
  // Home Screen
  String get myJustPoints => locale.languageCode == 'id' ? 'MY JUST-POINTS' : 'MY JUST-POINTS';
  String get justPoint => locale.languageCode == 'id' ? 'JUST-POINT' : 'JUST-POINT';
  String get justReward => locale.languageCode == 'id' ? 'JUST REWARD' : 'JUST REWARD';
  String get seeAll => locale.languageCode == 'id' ? 'LIHAT SEMUA' : 'SEE ALL';
  String get challenges => locale.languageCode == 'id' ? 'CHALLENGES' : 'CHALLENGES';
  String get allRewards => locale.languageCode == 'id' ? 'SEMUA REWARD' : 'ALL REWARDS';
  String get noRewardsAvailable => locale.languageCode == 'id' ? 'Tidak ada reward tersedia' : 'No rewards available';
  String get noChallengesAvailable => locale.languageCode == 'id' ? 'Tidak ada challenge tersedia' : 'No challenges available';
  String get noBrandsAvailable => locale.languageCode == 'id' ? 'Tidak ada brand tersedia' : 'No brands available';
  
  // Rewards Screen
  String get browse => locale.languageCode == 'id' ? 'JELAJAHI' : 'BROWSE';
  String get myVouchers => locale.languageCode == 'id' ? 'VOUCHER SAYA' : 'MY VOUCHERS';
  String get allCategories => locale.languageCode == 'id' ? 'Semua Kategori' : 'All Categories';
  String get allBrands => locale.languageCode == 'id' ? 'Semua Brand' : 'All Brands';
  String get challengeRewards => locale.languageCode == 'id' ? 'Reward Challenge' : 'Challenge Rewards';
  String get redeemableRewards => locale.languageCode == 'id' ? 'Reward yang Dapat Ditebus' : 'Redeemable Rewards';
  String get allItem => locale.languageCode == 'id' ? 'SEMUA ITEM' : 'ALL ITEM';
  
  // Profile Screen
  String get profile => locale.languageCode == 'id' ? 'PROFIL' : 'PROFILE';
  String get editProfile => locale.languageCode == 'id' ? 'Edit Profil' : 'Edit Profile';
  String get pointHistory => locale.languageCode == 'id' ? 'Riwayat Point' : 'Point History';
  String get tierProgress => locale.languageCode == 'id' ? 'Progress Tier' : 'Tier Progress';
  String get pointsExpiringSoon => locale.languageCode == 'id' ? 'Point Akan Kedaluwarsa' : 'Points Expiring Soon';
  String get totalSpending1Year => locale.languageCode == 'id' ? 'Total Belanja (1 Tahun)' : 'Total Spending (1 Year)';
  String get remainingToNextTier => locale.languageCode == 'id' ? 'Sisa ke Tier Berikutnya' : 'Remaining to Next Tier';
  String get nextTier => locale.languageCode == 'id' ? 'Tier Berikutnya' : 'Next Tier';
  
  // Reward Detail
  String get canRedeem => locale.languageCode == 'id' ? 'DAPAT DITEBUS' : 'REDEEMABLE';
  String get notEnoughPoints => locale.languageCode == 'id' ? 'POINT TIDAK CUKUP' : 'NOT ENOUGH POINTS';
  String get free => locale.languageCode == 'id' ? 'GRATIS' : 'FREE';
  String get redeem => locale.languageCode == 'id' ? 'Tebus' : 'Redeem';
  String get serialCode => locale.languageCode == 'id' ? 'Kode Serial' : 'Serial Code';
  String get qrCode => locale.languageCode == 'id' ? 'Kode QR' : 'QR Code';
  String get showQRCode => locale.languageCode == 'id' ? 'Tampilkan QR Code' : 'Show QR Code';
  
  // Challenge
  String get challenge => locale.languageCode == 'id' ? 'Challenge' : 'Challenge';
  String get challengeDetail => locale.languageCode == 'id' ? 'Detail Challenge' : 'Challenge Detail';
  String get progress => locale.languageCode == 'id' ? 'Progress' : 'Progress';
  String get completed => locale.languageCode == 'id' ? 'Selesai' : 'Completed';
  String get claimReward => locale.languageCode == 'id' ? 'KLAIM REWARD' : 'CLAIM REWARD';
  String get rewardClaimed => locale.languageCode == 'id' ? 'Reward Diklaim' : 'Reward Claimed';
  
  // History
  String get history => locale.languageCode == 'id' ? 'RIWAYAT' : 'HISTORY';
  String get transactionDetail => locale.languageCode == 'id' ? 'Detail Transaksi' : 'Transaction Detail';
  String get transactionDate => locale.languageCode == 'id' ? 'Tanggal Transaksi' : 'Transaction Date';
  String get pointsEarned => locale.languageCode == 'id' ? 'Point Diperoleh' : 'Points Earned';
  String get pointsRedeemed => locale.languageCode == 'id' ? 'Point Ditebus' : 'Points Redeemed';
  String get orderItems => locale.languageCode == 'id' ? 'Item Pesanan' : 'Order Items';
  String get modifiers => locale.languageCode == 'id' ? 'Modifier' : 'Modifiers';
  
  // Login/Register
  String get login => locale.languageCode == 'id' ? 'MASUK' : 'LOGIN';
  String get register => locale.languageCode == 'id' ? 'DAFTAR' : 'REGISTER';
  String get email => locale.languageCode == 'id' ? 'Email' : 'Email';
  String get password => locale.languageCode == 'id' ? 'Password' : 'Password';
  String get forgotPassword => locale.languageCode == 'id' ? 'Lupa Password?' : 'Forgot Password?';
  String get dontHaveAccount => locale.languageCode == 'id' ? 'Belum punya akun?' : 'Don\'t have an account?';
  String get alreadyHaveAccount => locale.languageCode == 'id' ? 'Sudah punya akun?' : 'Already have an account?';
  String get fullName => locale.languageCode == 'id' ? 'Nama Lengkap' : 'Full Name';
  String get mobileNumber => locale.languageCode == 'id' ? 'Nomor HP' : 'Mobile Number';
  String get dateOfBirth => locale.languageCode == 'id' ? 'Tanggal Lahir' : 'Date of Birth';
  String get gender => locale.languageCode == 'id' ? 'Jenis Kelamin' : 'Gender';
  String get male => locale.languageCode == 'id' ? 'Laki-laki' : 'Male';
  String get female => locale.languageCode == 'id' ? 'Perempuan' : 'Female';
  String get welcomeBack => locale.languageCode == 'id' ? 'SELAMAT DATANG KEMBALI' : 'WELCOME BACK';
  String get emailOrMobileNumber => locale.languageCode == 'id' ? 'EMAIL ATAU NOMOR HP' : 'EMAIL OR MOBILE NUMBER';
  String get enterEmailOrMobile => locale.languageCode == 'id' ? 'Masukkan email atau nomor HP Anda' : 'Enter your email or mobile number';
  String get pleaseEnterEmailOrMobile => locale.languageCode == 'id' ? 'Silakan masukkan email atau nomor HP Anda' : 'Please enter your email or mobile number';
  String get enterYourPassword => locale.languageCode == 'id' ? 'Masukkan password Anda' : 'Enter your password';
  String get pleaseEnterPassword => locale.languageCode == 'id' ? 'Silakan masukkan password Anda' : 'Please enter your password';
  String get forgotPasswordTitle => locale.languageCode == 'id' ? 'LUPA PASSWORD' : 'FORGOT PASSWORD';
  String get resetPassword => locale.languageCode == 'id' ? 'Reset Password' : 'Reset Password';
  String get pleaseEnterEmail => locale.languageCode == 'id' ? 'Silakan masukkan alamat email' : 'Please enter your email address';
  String get pleaseEnterValidEmail => locale.languageCode == 'id' ? 'Silakan masukkan alamat email yang valid' : 'Please enter a valid email address';
  String get passwordResetLinkSent => locale.languageCode == 'id' ? 'Link reset password telah dikirim ke email Anda' : 'Password reset link has been sent to your email';
  String get failedToSendResetLink => locale.languageCode == 'id' ? 'Gagal mengirim link reset' : 'Failed to send reset link';
  
  // Messages
  String get loginSuccess => locale.languageCode == 'id' ? 'Login berhasil' : 'Login successful';
  String get loginFailed => locale.languageCode == 'id' ? 'Login gagal' : 'Login failed';
  String get registerSuccess => locale.languageCode == 'id' ? 'Registrasi berhasil' : 'Registration successful';
  String get registerFailed => locale.languageCode == 'id' ? 'Registrasi gagal' : 'Registration failed';
  String get updateSuccess => locale.languageCode == 'id' ? 'Berhasil diperbarui' : 'Updated successfully';
  String get updateFailed => locale.languageCode == 'id' ? 'Gagal memperbarui' : 'Update failed';
  String get logoutConfirm => locale.languageCode == 'id' ? 'Apakah Anda yakin ingin keluar?' : 'Are you sure you want to log out?';
  String get languageChanged => locale.languageCode == 'id' ? 'Bahasa berhasil diubah' : 'Language changed successfully';
  
  // Other common texts
  String get noData => locale.languageCode == 'id' ? 'Tidak ada data' : 'No data';
  String get search => locale.languageCode == 'id' ? 'Cari' : 'Search';
  String get filter => locale.languageCode == 'id' ? 'Filter' : 'Filter';
  String get sort => locale.languageCode == 'id' ? 'Urutkan' : 'Sort';
  String get viewAll => locale.languageCode == 'id' ? 'Lihat Semua' : 'View All';
  
  // Additional texts
  String get allChallenges => locale.languageCode == 'id' ? 'SEMUA CHALLENGE' : 'ALL CHALLENGES';
  String get noRewardsInCategory => locale.languageCode == 'id' ? 'Tidak ada reward dalam kategori ini' : 'No rewards available in this category';
  String get pleaseLoginToUpdate => locale.languageCode == 'id' ? 'Silakan login untuk memperbarui preferensi notifikasi' : 'Please login to update notification preference';
  String get notificationPreferenceUpdated => locale.languageCode == 'id' ? 'Preferensi notifikasi berhasil diperbarui' : 'Notification preference updated';
  String get failedToUpdate => locale.languageCode == 'id' ? 'Gagal memperbarui' : 'Failed to update';
  String get errorDuringLogout => locale.languageCode == 'id' ? 'Terjadi kesalahan saat logout' : 'Error during logout';
  String get welcome => locale.languageCode == 'id' ? 'Selamat Datang' : 'Welcome';
  String get getStarted => locale.languageCode == 'id' ? 'Mulai' : 'Get Started';
  String get loginToContinue => locale.languageCode == 'id' ? 'Masuk untuk melanjutkan' : 'Login to continue';
  String get createAccount => locale.languageCode == 'id' ? 'Buat Akun' : 'Create Account';
  String get or => locale.languageCode == 'id' ? 'atau' : 'or';
  String get loginWithEmail => locale.languageCode == 'id' ? 'Masuk dengan Email' : 'Login with Email';
  String get registerWithEmail => locale.languageCode == 'id' ? 'Daftar dengan Email' : 'Register with Email';
  String get enterEmail => locale.languageCode == 'id' ? 'Masukkan Email' : 'Enter Email';
  String get enterPassword => locale.languageCode == 'id' ? 'Masukkan Password' : 'Enter Password';
  String get enterFullName => locale.languageCode == 'id' ? 'Masukkan Nama Lengkap' : 'Enter Full Name';
  String get enterMobileNumber => locale.languageCode == 'id' ? 'Masukkan Nomor HP' : 'Enter Mobile Number';
  String get selectDateOfBirth => locale.languageCode == 'id' ? 'Pilih Tanggal Lahir' : 'Select Date of Birth';
  String get selectGender => locale.languageCode == 'id' ? 'Pilih Jenis Kelamin' : 'Select Gender';
  String get updateProfile => locale.languageCode == 'id' ? 'PERBARUI PROFIL' : 'UPDATE PROFILE';
  String get changePhoto => locale.languageCode == 'id' ? 'Ubah Foto' : 'Change Photo';
  String get camera => locale.languageCode == 'id' ? 'Kamera' : 'Camera';
  String get gallery => locale.languageCode == 'id' ? 'Galeri' : 'Gallery';
  String get currentPassword => locale.languageCode == 'id' ? 'Password Saat Ini' : 'Current Password';
  String get newPassword => locale.languageCode == 'id' ? 'Password Baru' : 'New Password';
  String get confirmPassword => locale.languageCode == 'id' ? 'Konfirmasi Password' : 'Confirm Password';
  String get enterCurrentPassword => locale.languageCode == 'id' ? 'Masukkan Password Saat Ini' : 'Enter Current Password';
  String get enterNewPassword => locale.languageCode == 'id' ? 'Masukkan Password Baru' : 'Enter New Password';
  String get enterConfirmPassword => locale.languageCode == 'id' ? 'Masukkan Konfirmasi Password' : 'Enter Confirm Password';
  String get enterNewMobileNumber => locale.languageCode == 'id' ? 'Masukkan Nomor HP Baru' : 'Enter New Mobile Number';
  String get passwordChanged => locale.languageCode == 'id' ? 'Password berhasil diubah' : 'Password changed successfully';
  String get mobileNumberChanged => locale.languageCode == 'id' ? 'Nomor HP berhasil diubah' : 'Mobile number changed successfully';
  String get profileUpdated => locale.languageCode == 'id' ? 'Profil berhasil diperbarui' : 'Profile updated successfully';
  String get giveFeedback => locale.languageCode == 'id' ? 'Berikan Masukan' : 'Give Feedback';
  String get feedbackSubject => locale.languageCode == 'id' ? 'Subjek Masukan' : 'Feedback Subject';
  String get feedbackMessage => locale.languageCode == 'id' ? 'Pesan Masukan' : 'Feedback Message';
  String get enterSubject => locale.languageCode == 'id' ? 'Masukkan Subjek' : 'Enter Subject';
  String get enterMessage => locale.languageCode == 'id' ? 'Masukkan Pesan' : 'Enter Message';
  String get submit => locale.languageCode == 'id' ? 'Kirim' : 'Submit';
  String get feedbackSubmitted => locale.languageCode == 'id' ? 'Masukan berhasil dikirim' : 'Feedback submitted successfully';
  String get pointsExpiring => locale.languageCode == 'id' ? 'Point Akan Kedaluwarsa' : 'Points Expiring';
  String get points => locale.languageCode == 'id' ? 'Point' : 'Points';
  String get expiresOn => locale.languageCode == 'id' ? 'Kedaluwarsa pada' : 'Expires on';
  String get tier => locale.languageCode == 'id' ? 'Tier' : 'Tier';
  String get currentTier => locale.languageCode == 'id' ? 'Tier Saat Ini' : 'Current Tier';
  String get bronze => locale.languageCode == 'id' ? 'Bronze' : 'Bronze';
  String get silver => locale.languageCode == 'id' ? 'Silver' : 'Silver';
  String get loyal => locale.languageCode == 'id' ? 'Loyal' : 'Loyal';
  String get elite => locale.languageCode == 'id' ? 'Elite' : 'Elite';
  String get location => locale.languageCode == 'id' ? 'Lokasi' : 'Location';
  String get unknownLocation => locale.languageCode == 'id' ? 'Lokasi Tidak Diketahui' : 'Unknown Location';
  String get availableAt => locale.languageCode == 'id' ? 'Tersedia di' : 'Available at';
  String get allOutlets => locale.languageCode == 'id' ? 'Semua Outlet' : 'All Outlets';
  String get transactionAmount => locale.languageCode == 'id' ? 'Jumlah Transaksi' : 'Transaction Amount';
  String get earningRate => locale.languageCode == 'id' ? 'Tingkat Perolehan' : 'Earning Rate';
  String get channel => locale.languageCode == 'id' ? 'Saluran' : 'Channel';
  String get description => locale.languageCode == 'id' ? 'Deskripsi' : 'Description';
  String get referenceId => locale.languageCode == 'id' ? 'ID Referensi' : 'Reference ID';
  String get itemName => locale.languageCode == 'id' ? 'Nama Item' : 'Item Name';
  String get quantity => locale.languageCode == 'id' ? 'Jumlah' : 'Quantity';
  String get price => locale.languageCode == 'id' ? 'Harga' : 'Price';
  String get subtotal => locale.languageCode == 'id' ? 'Subtotal' : 'Subtotal';
  String get notes => locale.languageCode == 'id' ? 'Catatan' : 'Notes';
  String get category => locale.languageCode == 'id' ? 'Kategori' : 'Category';
  String get brands => locale.languageCode == 'id' ? 'Brand' : 'Brands';
  String get brandDetail => locale.languageCode == 'id' ? 'Detail Brand' : 'Brand Detail';
  String get facilities => locale.languageCode == 'id' ? 'Fasilitas' : 'Facilities';
  String get map => locale.languageCode == 'id' ? 'Peta' : 'Map';
  String get menu => locale.languageCode == 'id' ? 'Menu' : 'Menu';
  String get whatsOnDetail => locale.languageCode == 'id' ? 'Detail What\'s On' : 'What\'s On Detail';
  String get readMore => locale.languageCode == 'id' ? 'Baca Selengkapnya' : 'Read More';
  String get readLess => locale.languageCode == 'id' ? 'Baca Lebih Sedikit' : 'Read Less';
  String get benefits => locale.languageCode == 'id' ? 'MANFAAT' : 'BENEFITS';
  String get faq => locale.languageCode == 'id' ? 'FAQ' : 'FAQ';
  String get frequentlyAskedQuestions => locale.languageCode == 'id' ? 'Pertanyaan yang Sering Diajukan' : 'Frequently Asked Questions';
  String get myVouchersDetail => locale.languageCode == 'id' ? 'Voucher Saya' : 'My Vouchers';
  String get noVouchers => locale.languageCode == 'id' ? 'Tidak ada voucher' : 'No vouchers';
  String get voucherCode => locale.languageCode == 'id' ? 'Kode Voucher' : 'Voucher Code';
  String get validUntil => locale.languageCode == 'id' ? 'Berlaku Hingga' : 'Valid Until';
  String get useVoucher => locale.languageCode == 'id' ? 'Gunakan Voucher' : 'Use Voucher';
  String get voucherUsed => locale.languageCode == 'id' ? 'Voucher Digunakan' : 'Voucher Used';
  String get voucherExpired => locale.languageCode == 'id' ? 'Voucher Kedaluwarsa' : 'Voucher Expired';
  
  // Profile Screen additional
  String get takePhoto => locale.languageCode == 'id' ? 'Ambil Foto' : 'Take Photo';
  String get chooseFromGallery => locale.languageCode == 'id' ? 'Pilih dari Galeri' : 'Choose from Gallery';
  String get noPointsExpiringSoon => locale.languageCode == 'id' ? 'Tidak ada point yang akan kedaluwarsa' : 'No points expiring soon';
  String get pointsWillExpire => locale.languageCode == 'id' ? 'JUST-Points akan kedaluwarsa' : 'JUST-Points will expire';
  String get today => locale.languageCode == 'id' ? 'hari ini' : 'today';
  String get tomorrow => locale.languageCode == 'id' ? 'besok' : 'tomorrow';
  String get days => locale.languageCode == 'id' ? 'hari' : 'days';
  String get willExpireIn => locale.languageCode == 'id' ? 'akan kedaluwarsa dalam' : 'will expire in';
  String get willExpireOn => locale.languageCode == 'id' ? 'akan kedaluwarsa pada' : 'will expire on';
  String get willExpireSoon => locale.languageCode == 'id' ? 'akan segera kedaluwarsa' : 'will expire soon';
  
  // Register Screen
  String get send => locale.languageCode == 'id' ? 'KIRIM' : 'SEND';
  String get signUp => locale.languageCode == 'id' ? 'DAFTAR' : 'SIGN UP';
  String get enterYourEmail => locale.languageCode == 'id' ? 'Masukkan email Anda' : 'Enter your email';
  String get pleaseEnterYourEmail => locale.languageCode == 'id' ? 'Silakan masukkan email Anda' : 'Please enter your email';
  String get enterYourFullName => locale.languageCode == 'id' ? 'Masukkan nama lengkap Anda' : 'Enter your full name';
  String get pleaseEnterYourFullName => locale.languageCode == 'id' ? 'Silakan masukkan nama lengkap Anda' : 'Please enter your full name';
  String get enterYourMobileNumber => locale.languageCode == 'id' ? 'Masukkan nomor HP Anda' : 'Enter your mobile number';
  String get pleaseEnterYourMobileNumber => locale.languageCode == 'id' ? 'Silakan masukkan nomor HP Anda' : 'Please enter your mobile number';
  String get selectDateOfBirthPlaceholder => locale.languageCode == 'id' ? 'Pilih tanggal lahir' : 'Select date of birth';
  String get mobilePhone => locale.languageCode == 'id' ? 'NOMOR HP' : 'MOBILE PHONE';
  String get enterEmailAndResetLink => locale.languageCode == 'id' ? 'Masukkan alamat email Anda dan kami akan mengirimkan link untuk mereset password Anda.' : 'Enter your email address and we will send you a link to reset your password.';
  
  // Brand Detail
  String get monthlyPromotion => locale.languageCode == 'id' ? 'PROMOSI BULANAN' : 'MONTHLY PROMOTION';
  String get monthlyPromotionPdfNotAvailable => locale.languageCode == 'id' ? 'PDF Promosi Bulanan tidak tersedia' : 'Monthly Promotion PDF is not available';
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();
  
  @override
  bool isSupported(Locale locale) => ['id', 'en'].contains(locale.languageCode);
  
  @override
  Future<AppLocalizations> load(Locale locale) => AppLocalizations.load(locale);
  
  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

