import 'package:flutter/material.dart';
import '../models/dashboard_models.dart';
import '../theme/hadirku_theme.dart';
import '../widgets/hadirku_components.dart';
import '../widgets/lucide_icons.dart';

/// `01 Masuk` screen in design/hadirku-mobile.figcraft.
class MasukScreen extends StatefulWidget {
  const MasukScreen({
    super.key,
    required this.onLoginSuccess,
  });

  final ValueChanged<DashboardPreset> onLoginSuccess;

  @override
  State<MasukScreen> createState() => _MasukScreenState();
}

class _MasukScreenState extends State<MasukScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    final username = _usernameController.text.trim().toLowerCase();
    if (username.isEmpty) {
      showHadirkuTopNotification(
        context,
        title: 'Username belum diisi',
        subtitle: 'Masukkan username terlebih dahulu.',
        icon: HadirkuIconType.circleExclamation,
        tone: HadirkuNotificationTone.warning,
      );
      return;
    }

    if (_passwordController.text.isEmpty) {
      showHadirkuTopNotification(
        context,
        title: 'Sandi belum diisi',
        subtitle: 'Masukkan sandi terlebih dahulu.',
        icon: HadirkuIconType.keyRound,
        tone: HadirkuNotificationTone.warning,
      );
      return;
    }

    widget.onLoginSuccess(DashboardPreset.karyawanBelumAbsen);
  }

  void _openForgotPassword() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LupaSandiScreen(
          initialUsername: _usernameController.text.trim(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HadirkuColors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                HadirkuMetrics.screenHorizontal,
                HadirkuMetrics.screenTop,
                HadirkuMetrics.screenHorizontal,
                HadirkuMetrics.screenBottom,
              ),
              sliver: SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 48),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/brand/hadirku.png',
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: HadirkuColors.blue,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'H',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: HadirkuColors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Masuk ke Hadirku',
                      style: TextStyle(
                        fontSize: 28,
                        height: 34 / 28,
                        fontWeight: FontWeight.w700,
                        color: HadirkuColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Pakai username dan sandi dari HRD.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 17 / 14,
                        fontWeight: FontWeight.w400,
                        color: HadirkuColors.muted,
                      ),
                    ),
                    const SizedBox(height: 16),
                    HadirkuTextField(
                      label: 'Username',
                      controller: _usernameController,
                      hintText: 'Masukkan username',
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    HadirkuTextField(
                      label: 'Sandi',
                      controller: _passwordController,
                      hintText: 'Masukkan sandi',
                      obscureText: true,
                      showPasswordToggle: true,
                      maxLength: 20,
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: 16),
                    HadirkuButton(
                      label: 'Masuk',
                      onPressed: _handleLogin,
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: _openForgotPassword,
                      borderRadius: BorderRadius.circular(6),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          'Lupa sandi',
                          style: TextStyle(
                            fontSize: 14,
                            height: 17 / 14,
                            fontWeight: FontWeight.w600,
                            color: HadirkuColors.blue,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(height: 32),
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: HadirkuIcon(
                            HadirkuIconType.smartphone,
                            color: HadirkuColors.muted,
                            size: 14,
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Akun hanya bisa dipakai di satu ponsel. Untuk ganti ponsel, hubungi IT.',
                            style: TextStyle(
                              fontSize: 12,
                              height: 14 / 12,
                              fontWeight: FontWeight.w400,
                              color: HadirkuColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `01a Lupa sandi` screen in design/hadirku-mobile.figcraft.
class LupaSandiScreen extends StatefulWidget {
  const LupaSandiScreen({
    super.key,
    this.initialUsername = '',
  });

  final String initialUsername;

  @override
  State<LupaSandiScreen> createState() => _LupaSandiScreenState();
}

class _LupaSandiScreenState extends State<LupaSandiScreen> {
  late final TextEditingController _usernameController;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.initialUsername);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  void _submitReset() {
    final user = _usernameController.text.trim();
    showHadirkuTopNotification(
      context,
      title: 'Permintaan reset sandi dikirim',
      subtitle:
          'Untuk ${user.isEmpty ? "akun Anda" : user} telah dikirim ke HRD/IT.',
      badgeLabel: 'Terkirim',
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
                  const HadirkuSubHeader(title: 'Lupa sandi'),
                  const SizedBox(height: 16),
                  const Text(
                    'Masukkan username Anda. Permintaan reset sandi akan diteruskan ke HRD atau tim IT.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 17 / 14,
                      fontWeight: FontWeight.w400,
                      color: HadirkuColors.muted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  HadirkuTextField(
                    label: 'Username',
                    controller: _usernameController,
                  ),
                  const SizedBox(height: 16),
                  const HadirkuCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cara kerja reset sandi',
                          style: TextStyle(
                            fontSize: 14,
                            height: 17 / 14,
                            fontWeight: FontWeight.w600,
                            color: HadirkuColors.ink,
                          ),
                        ),
                        SizedBox(height: 12),
                        _NumberedStepRow(
                          number: '1',
                          text:
                              'Permintaan dikirim ke HRD atau tim IT sesuai akun Anda.',
                        ),
                        SizedBox(height: 12),
                        _NumberedStepRow(
                          number: '2',
                          text:
                              'Anda akan menerima sandi sementara dari HRD/IT.',
                        ),
                        SizedBox(height: 12),
                        _NumberedStepRow(
                          number: '3',
                          text:
                              'Masuk kembali lalu buat sandi baru di menu Profil.',
                        ),
                      ],
                    ),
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
                          'Butuh bantuan segera?',
                          style: TextStyle(
                            fontSize: 13,
                            height: 16 / 13,
                            fontWeight: FontWeight.w600,
                            color: HadirkuColors.blueInk,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Hubungi HRD atau tim IT pada jam kerja 08.00 sampai 17.00 WIB.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 14 / 12,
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
              child: Column(
                children: [
                  HadirkuButton(
                    label: 'Kirim permintaan reset',
                    onPressed: _submitReset,
                  ),
                  const SizedBox(height: 10),
                  HadirkuButton(
                    label: 'Kembali ke Masuk',
                    kind: HadirkuButtonKind.secondaryBlue,
                    onPressed: () => Navigator.of(context).pop(),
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

class _NumberedStepRow extends StatelessWidget {
  const _NumberedStepRow({
    required this.number,
    required this.text,
  });

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: HadirkuColors.blueSoft,
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              fontSize: 12,
              height: 14 / 12,
              fontWeight: FontWeight.w700,
              color: HadirkuColors.blueInk,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              height: 16 / 13,
              fontWeight: FontWeight.w400,
              color: HadirkuColors.neutralText,
            ),
          ),
        ),
      ],
    );
  }
}

/// `01b Perangkat berbeda` screen in design/hadirku-mobile.figcraft.
class PerangkatBerbedaScreen extends StatelessWidget {
  const PerangkatBerbedaScreen({
    super.key,
    required this.username,
    required this.onSwitchAccount,
  });

  final String username;
  final VoidCallback onSwitchAccount;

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
                  const HadirkuSubHeader(title: 'Masuk'),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: HadirkuColors.errorSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HadirkuIcon(
                          HadirkuIconType.circleExclamation,
                          color: HadirkuColors.error,
                          size: 20,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Akun terdaftar di ponsel lain',
                                style: TextStyle(
                                  fontSize: 15,
                                  height: 18 / 15,
                                  fontWeight: FontWeight.w700,
                                  color: HadirkuColors.error,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Satu akun hanya bisa dipakai di satu ponsel. Ajukan reset perangkat ke tim IT jika Anda berganti ponsel.',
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
                  const SizedBox(height: 16),
                  HadirkuKvCard(
                    entries: [
                      HadirkuKvEntry(
                        label: 'Akun',
                        value: username.isEmpty ? '-' : username,
                      ),
                      const HadirkuKvEntry(
                        label: 'Perangkat terdaftar',
                        value: '-',
                      ),
                      const HadirkuKvEntry(
                        label: 'Terdaftar sejak',
                        value: '-',
                      ),
                      const HadirkuKvEntry(
                        label: 'Status',
                        value: 'Perlu reset perangkat',
                        valueColor: HadirkuColors.late,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const HadirkuCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Setelah reset disetujui IT',
                          style: TextStyle(
                            fontSize: 14,
                            height: 17 / 14,
                            fontWeight: FontWeight.w600,
                            color: HadirkuColors.ink,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Ponsel baru ini akan langsung terdaftar saat Anda masuk kembali. Riwayat presensi dan jatah cuti tidak berubah.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 16 / 13,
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
                    label: 'Ajukan reset perangkat',
                    onPressed: () {
                      showHadirkuTopNotification(
                        context,
                        title: 'Reset perangkat diajukan',
                        subtitle:
                            'Permintaan reset perangkat dikirim ke tim IT.',
                        badgeLabel: 'Terkirim',
                        icon: HadirkuIconType.smartphone,
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  HadirkuButton(
                    label: 'Ganti akun',
                    kind: HadirkuButtonKind.secondaryBlue,
                    onPressed: onSwitchAccount,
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
