import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/dashboard_models.dart';
import '../theme/hadirku_theme.dart';
import '../utils/camera_photo_picker.dart';
import '../widgets/hadirku_components.dart';
import '../widgets/lucide_icons.dart';

/// `11 Profil` screen in design/hadirku-mobile.figcraft.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({
    super.key,
    required this.state,
    required this.onProfilePhotoChanged,
    required this.onLogout,
  });

  final DashboardState state;
  final void Function(bool hasPhoto, Uint8List? photoBytes)
      onProfilePhotoChanged;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HadirkuMetrics.screenHorizontal,
        HadirkuMetrics.screenTop,
        HadirkuMetrics.screenHorizontal,
        HadirkuMetrics.screenBottom,
      ),
      children: [
        const Text(
          'Profil',
          style: TextStyle(
            fontSize: 22,
            height: 26 / 22,
            fontWeight: FontWeight.w700,
            color: HadirkuColors.ink,
          ),
        ),
        const SizedBox(height: 16),
        HadirkuCard(
          child: Row(
            children: [
              HadirkuAvatar(
                initials: state.employeeInitials,
                size: 56,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                photoBytes: state.profilePhotoBytes,
                backgroundColor: state.hasProfilePhoto
                    ? HadirkuColors.blue
                    : HadirkuColors.blueSoft,
                foregroundColor: state.hasProfilePhoto
                    ? HadirkuColors.white
                    : HadirkuColors.blueInk,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.employeeName.isEmpty ? 'Karyawan' : state.employeeName,
                      style: const TextStyle(
                        fontSize: 18,
                        height: 22 / 18,
                        fontWeight: FontWeight.w700,
                        color: HadirkuColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      state.employeeUsername.isEmpty
                          ? state.employeeRole
                          : '${state.employeeUsername}, ${state.employeeRole}',
                      style: const TextStyle(
                        fontSize: 12,
                        height: 14 / 12,
                        fontWeight: FontWeight.w400,
                        color: HadirkuColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        HadirkuKvCard(
          entries: [
            HadirkuKvEntry(label: 'Atasan langsung', value: state.managerName),
            HadirkuKvEntry(label: 'Kantor', value: state.officeName),
            HadirkuKvEntry(label: 'Jam kerja', value: state.workScheduleShort),
            HadirkuKvEntry(
              label: 'WFH',
              value: state.wfhAllowed ? 'Diizinkan' : 'Tidak diizinkan',
            ),
            HadirkuKvEntry(
              label: 'Jatah cuti',
              value: '${state.remainingLeaveDays} hari',
            ),
          ],
        ),
        const SizedBox(height: 16),
        HadirkuCard(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              _ProfileMenuRow(
                icon: HadirkuIconType.keyRound,
                label: 'Ganti sandi',
                showBottomBorder: true,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const GantiSandiScreen(),
                    ),
                  );
                },
              ),
              _ProfileMenuRow(
                icon: HadirkuIconType.smartphone,
                label: 'Perangkat terdaftar',
                showBottomBorder: true,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PerangkatTerdaftarScreen(state: state),
                    ),
                  );
                },
              ),
              _ProfileMenuRow(
                icon: HadirkuIconType.circleUserRound,
                label: 'Foto profil',
                showBottomBorder: false,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => FotoProfilScreen(
                        state: state,
                        onPhotoChanged: onProfilePhotoChanged,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Material(
          color: HadirkuColors.white,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onLogout,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: HadirkuColors.line, width: 1),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  HadirkuIcon(
                    HadirkuIconType.logOut,
                    color: HadirkuColors.error,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Keluar',
                    style: TextStyle(
                      fontSize: 14,
                      height: 17 / 14,
                      fontWeight: FontWeight.w600,
                      color: HadirkuColors.error,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileMenuRow extends StatelessWidget {
  const _ProfileMenuRow({
    required this.icon,
    required this.label,
    required this.showBottomBorder,
    required this.onTap,
  });

  final HadirkuIconType icon;
  final String label;
  final bool showBottomBorder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HadirkuCardRow(
      showTopBorder: false,
      showBottomBorder: showBottomBorder,
      onTap: onTap,
      child: Row(
        children: [
          HadirkuIcon(icon, color: HadirkuColors.neutralText, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                height: 18 / 15,
                fontWeight: FontWeight.w400,
                color: HadirkuColors.ink,
              ),
            ),
          ),
          const HadirkuIcon(
            HadirkuIconType.chevronRight,
            color: HadirkuColors.muted,
            size: 18,
          ),
        ],
      ),
    );
  }
}

/// `11a Ganti sandi` screen in design/hadirku-mobile.figcraft.
class GantiSandiScreen extends StatefulWidget {
  const GantiSandiScreen({super.key});

  @override
  State<GantiSandiScreen> createState() => _GantiSandiScreenState();
}

class _GantiSandiScreenState extends State<GantiSandiScreen> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  bool get _hasValidLength =>
      _newCtrl.text.length >= 8 && _newCtrl.text.length <= 20;
  bool get _hasLettersAndNumbers =>
      RegExp(r'[A-Za-z]').hasMatch(_newCtrl.text) &&
      RegExp(r'[0-9]').hasMatch(_newCtrl.text);
  bool get _isDifferent =>
      _currentCtrl.text.isNotEmpty &&
      _newCtrl.text.isNotEmpty &&
      _newCtrl.text != _currentCtrl.text;

  void _savePassword() {
    if (!_hasValidLength || !_hasLettersAndNumbers || !_isDifferent) {
      showHadirkuTopNotification(
        context,
        title: 'Ketentuan sandi belum terpenuhi',
        subtitle: 'Pastikan semua ketentuan sandi baru terpenuhi.',
        icon: HadirkuIconType.keyRound,
        tone: HadirkuNotificationTone.warning,
      );
      return;
    }
    if (_newCtrl.text != _confirmCtrl.text) {
      showHadirkuTopNotification(
        context,
        title: 'Konfirmasi sandi berbeda',
        subtitle: 'Konfirmasi sandi baru belum sama.',
        icon: HadirkuIconType.keyRound,
        tone: HadirkuNotificationTone.error,
      );
      return;
    }
    showHadirkuTopNotification(
      context,
      title: 'Sandi diperbarui',
      subtitle: 'Sandi baru berhasil disimpan.',
      badgeLabel: 'Tersimpan',
      icon: HadirkuIconType.keyRound,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HadirkuColors.mist,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  HadirkuMetrics.screenHorizontal,
                  HadirkuMetrics.screenTop,
                  HadirkuMetrics.screenHorizontal,
                  HadirkuMetrics.sectionGap,
                ),
                children: [
                  const HadirkuSubHeader(title: 'Ganti sandi'),
                  const SizedBox(height: 16),
                  HadirkuTextField(
                    label: 'Sandi saat ini',
                    controller: _currentCtrl,
                    hintText: 'Masukkan sandi saat ini',
                    obscureText: true,
                    showPasswordToggle: true,
                    maxLength: 20,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  HadirkuTextField(
                    label: 'Sandi baru',
                    controller: _newCtrl,
                    hintText: 'Masukkan sandi baru',
                    obscureText: true,
                    showPasswordToggle: true,
                    maxLength: 20,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  HadirkuTextField(
                    label: 'Konfirmasi sandi baru',
                    controller: _confirmCtrl,
                    hintText: 'Ulangi sandi baru',
                    obscureText: true,
                    showPasswordToggle: true,
                    maxLength: 20,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  HadirkuCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ketentuan sandi',
                          style: TextStyle(
                            fontSize: 13,
                            height: 16 / 13,
                            fontWeight: FontWeight.w600,
                            color: HadirkuColors.ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _RuleCheckRow(
                          label: 'Minimal 8 karakter',
                          passed: _hasValidLength,
                        ),
                        const SizedBox(height: 10),
                        _RuleCheckRow(
                          label: 'Mengandung huruf dan angka',
                          passed: _hasLettersAndNumbers,
                        ),
                        const SizedBox(height: 10),
                        _RuleCheckRow(
                          label: 'Berbeda dari sandi saat ini',
                          passed: _isDifferent,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Setelah sandi diperbarui, sesi pada perangkat ini tetap aktif.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 14 / 12,
                      fontWeight: FontWeight.w400,
                      color: HadirkuColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                HadirkuMetrics.screenHorizontal,
                8,
                HadirkuMetrics.screenHorizontal,
                HadirkuMetrics.screenBottom,
              ),
              child: HadirkuButton(
                label: 'Simpan sandi baru',
                onPressed: _savePassword,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RuleCheckRow extends StatelessWidget {
  const _RuleCheckRow({
    required this.label,
    required this.passed,
  });

  final String label;
  final bool passed;

  @override
  Widget build(BuildContext context) {
    final textColor = passed ? HadirkuColors.blueInk : HadirkuColors.muted;
    final iconColor =
        passed ? HadirkuColors.blue : HadirkuColors.checkboxBorder;
    return Row(
      children: [
        HadirkuIcon(
          HadirkuIconType.circleCheck,
          color: iconColor,
          size: 16,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              height: 16 / 13,
              fontWeight: passed ? FontWeight.w600 : FontWeight.w400,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}

/// `11b Perangkat terdaftar` screen in design/hadirku-mobile.figcraft.
class PerangkatTerdaftarScreen extends StatelessWidget {
  const PerangkatTerdaftarScreen({
    super.key,
    required this.state,
  });

  final DashboardState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HadirkuColors.mist,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  HadirkuMetrics.screenHorizontal,
                  HadirkuMetrics.screenTop,
                  HadirkuMetrics.screenHorizontal,
                  HadirkuMetrics.sectionGap,
                ),
                children: [
                  const HadirkuSubHeader(title: 'Perangkat terdaftar'),
                  const SizedBox(height: 16),
                  HadirkuKvCard(
                    header: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: HadirkuColors.blueSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const HadirkuIcon(
                                HadirkuIconType.smartphone,
                                color: HadirkuColors.ink,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    state.deviceName,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      height: 18 / 15,
                                      fontWeight: FontWeight.w700,
                                      color: HadirkuColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'Perangkat aktif saat ini',
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 14 / 12,
                                      fontWeight: FontWeight.w400,
                                      color: HadirkuColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const HadirkuBadge(
                              label: 'Terdaftar',
                              tone: BadgeTone.approved,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: HadirkuColors.line,
                        ),
                      ],
                    ),
                    entries: [
                      HadirkuKvEntry(label: 'Sistem', value: state.deviceOs),
                      HadirkuKvEntry(
                        label: 'Terdaftar sejak',
                        value: state.deviceRegisteredAt,
                      ),
                      HadirkuKvEntry(
                        label: 'Aktivitas terakhir',
                        value: state.checkInTimeLabel != null
                            ? 'Hari ini, ${state.checkInTimeLabel} WIB'
                            : '-',
                      ),
                      HadirkuKvEntry(
                        label: 'Akun',
                        value: state.employeeUsername.isEmpty
                            ? '-'
                            : state.employeeUsername,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: HadirkuColors.blueSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ingin berganti ponsel?',
                          style: TextStyle(
                            fontSize: 14,
                            height: 17 / 14,
                            fontWeight: FontWeight.w600,
                            color: HadirkuColors.blueInk,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Satu akun hanya dapat digunakan di satu ponsel. Ajukan reset perangkat sebelum masuk dari ponsel baru, atau hubungi tim IT.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 16 / 13,
                            fontWeight: FontWeight.w400,
                            color: HadirkuColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                HadirkuMetrics.screenHorizontal,
                8,
                HadirkuMetrics.screenHorizontal,
                HadirkuMetrics.screenBottom,
              ),
              child: HadirkuButton(
                label: 'Ajukan reset perangkat',
                onPressed: () {
                  showHadirkuTopNotification(
                    context,
                    title: 'Reset perangkat diajukan',
                    subtitle:
                        'Permintaan reset perangkat telah dikirim ke tim IT.',
                    badgeLabel: 'Terkirim',
                    icon: HadirkuIconType.smartphone,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `11c Foto profil` screen in design/hadirku-mobile.figcraft.
class FotoProfilScreen extends StatefulWidget {
  const FotoProfilScreen({
    super.key,
    required this.state,
    required this.onPhotoChanged,
  });

  final DashboardState state;
  final void Function(bool hasPhoto, Uint8List? photoBytes) onPhotoChanged;

  @override
  State<FotoProfilScreen> createState() => _FotoProfilScreenState();
}

class _FotoProfilScreenState extends State<FotoProfilScreen> {
  late bool _hasPhoto;
  String? _selectedSource;
  Uint8List? _photoBytes;

  @override
  void initState() {
    super.initState();
    _hasPhoto = widget.state.hasProfilePhoto;
    _photoBytes = widget.state.profilePhotoBytes;
  }

  Future<void> _selectPhoto({required bool fromCamera}) async {
    try {
      final picked = await pickProfilePhoto(fromCamera: fromCamera);
      if (picked == null || !mounted) return;
      setState(() {
        _hasPhoto = true;
        _selectedSource = picked.name;
        _photoBytes = picked.bytes;
      });
    } catch (_) {
      if (!mounted) return;
      showHadirkuTopNotification(
        context,
        title: fromCamera ? 'Kamera tidak tersedia' : 'Galeri tidak tersedia',
        subtitle: fromCamera
            ? 'Kamera tidak dapat dibuka pada perangkat ini.'
            : 'Galeri tidak dapat dibuka pada perangkat ini.',
        icon: HadirkuIconType.circleExclamation,
        tone: HadirkuNotificationTone.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return Scaffold(
      backgroundColor: HadirkuColors.mist,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  HadirkuMetrics.screenHorizontal,
                  HadirkuMetrics.screenTop,
                  HadirkuMetrics.screenHorizontal,
                  HadirkuMetrics.sectionGap,
                ),
                children: [
                  const HadirkuSubHeader(title: 'Foto profil'),
                  const SizedBox(height: 16),
                  HadirkuCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        _photoBytes != null
                            ? Container(
                                width: 104,
                                height: 104,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: HadirkuColors.line,
                                    width: 1,
                                  ),
                                  image: DecorationImage(
                                    image: ResizeImage(
                                      MemoryImage(_photoBytes!),
                                      width: 312,
                                    ),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              )
                            : HadirkuAvatar(
                                initials: s.employeeInitials,
                                size: 104,
                                fontSize: 36,
                                fontWeight: FontWeight.w700,
                                backgroundColor: _hasPhoto
                                    ? HadirkuColors.blue
                                    : HadirkuColors.blueSoft,
                                foregroundColor: _hasPhoto
                                    ? HadirkuColors.white
                                    : HadirkuColors.blueInk,
                                borderColor: HadirkuColors.line,
                              ),
                        const SizedBox(height: 8),
                        Text(
                          s.employeeName.isEmpty ? 'Karyawan' : s.employeeName,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 19 / 16,
                            fontWeight: FontWeight.w700,
                            color: HadirkuColors.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _hasPhoto
                              ? (_selectedSource ?? 'Foto profil terpasang')
                              : 'Belum ada foto profil terpasang',
                          style: const TextStyle(
                            fontSize: 13,
                            height: 16 / 13,
                            fontWeight: FontWeight.w400,
                            color: HadirkuColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  HadirkuCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        _PhotoOptionRow(
                          icon: HadirkuIconType.circleUserRound,
                          label: 'Pilih dari galeri',
                          showBottomBorder: true,
                          onTap: () => _selectPhoto(fromCamera: false),
                        ),
                        _PhotoOptionRow(
                          icon: HadirkuIconType.smartphone,
                          label: 'Ambil foto dari kamera',
                          showBottomBorder: false,
                          onTap: () => _selectPhoto(fromCamera: true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Gunakan foto wajah yang jelas. Format JPG atau PNG dengan ukuran maksimal 2 MB.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 14 / 12,
                      fontWeight: FontWeight.w400,
                      color: HadirkuColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                HadirkuMetrics.screenHorizontal,
                8,
                HadirkuMetrics.screenHorizontal,
                HadirkuMetrics.screenBottom,
              ),
              child: Column(
                children: [
                  HadirkuButton(
                    label: 'Simpan foto',
                    onPressed: () {
                      widget.onPhotoChanged(_hasPhoto, _photoBytes);
                      showHadirkuTopNotification(
                        context,
                        title: 'Foto profil diperbarui',
                        subtitle: 'Perubahan foto profil berhasil disimpan.',
                        badgeLabel: 'Tersimpan',
                      );
                      Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(height: 10),
                  HadirkuButton(
                    label: 'Hapus foto',
                    kind: HadirkuButtonKind.danger,
                    onPressed: () {
                      setState(() {
                        _hasPhoto = false;
                        _selectedSource = null;
                        _photoBytes = null;
                      });
                      widget.onPhotoChanged(false, null);
                      showHadirkuTopNotification(
                        context,
                        title: 'Foto profil dihapus',
                        subtitle: 'Avatar dikembalikan ke inisial akun.',
                        icon: HadirkuIconType.circleExclamation,
                        tone: HadirkuNotificationTone.warning,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoOptionRow extends StatelessWidget {
  const _PhotoOptionRow({
    required this.icon,
    required this.label,
    required this.showBottomBorder,
    required this.onTap,
  });

  final HadirkuIconType icon;
  final String label;
  final bool showBottomBorder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HadirkuCardRow(
      showTopBorder: false,
      showBottomBorder: showBottomBorder,
      onTap: onTap,
      child: Row(
        children: [
          HadirkuIcon(icon, color: HadirkuColors.ink, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                height: 18 / 15,
                fontWeight: FontWeight.w400,
                color: HadirkuColors.ink,
              ),
            ),
          ),
          const HadirkuIcon(
            HadirkuIconType.chevronRight,
            color: HadirkuColors.ink,
            size: 18,
          ),
        ],
      ),
    );
  }
}
