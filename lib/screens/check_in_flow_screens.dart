import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/dashboard_models.dart';
import '../theme/hadirku_theme.dart';
import '../utils/sound_effects.dart';
import '../widgets/hadirku_components.dart';
import '../widgets/lucide_icons.dart';

/// `03 Konfirmasi absen masuk` screen in design/hadirku-mobile.figcraft.
class KonfirmasiAbsenMasukScreen extends StatefulWidget {
  const KonfirmasiAbsenMasukScreen({
    super.key,
    required this.state,
    required this.onConfirmCheckIn,
    required this.onOpenLeaveForm,
  });

  final DashboardState state;
  final ValueChanged<WorkMode> onConfirmCheckIn;
  final VoidCallback onOpenLeaveForm;

  @override
  State<KonfirmasiAbsenMasukScreen> createState() =>
      _KonfirmasiAbsenMasukScreenState();
}

class _KonfirmasiAbsenMasukScreenState
    extends State<KonfirmasiAbsenMasukScreen> {
  WorkMode _mode = WorkMode.wfo;

  void _openOutsideRadiusDemo() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DiLuarRadiusScreen(
          onLocationRefreshed: () => Navigator.of(context).pop(),
          onRequestLeave: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
            widget.onOpenLeaveForm();
          },
        ),
      ),
    );
  }

  void _confirm() {
    playAttendanceSound(AttendanceSoundKind.checkIn);
    HapticFeedback.lightImpact();
    widget.onConfirmCheckIn(_mode);
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, _, _) => AbsenMasukTercatatScreen(
          officeName: widget.state.officeName,
          checkInTimeLabel: DashboardState.formatTime(DateTime.now()),
          mode: _mode,
          statusLabel: widget.state.isLate ? 'Terlambat' : 'Tepat waktu',
          isLate: widget.state.isLate,
          earliestCheckOut: '-',
        ),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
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
                  HadirkuSubHeader(
                    title: 'Absen masuk',
                    trailing: s.distanceMeters > 50
                        ? const HadirkuBadge(
                            label: 'Di luar radius',
                            tone: BadgeTone.error,
                          )
                        : null,
                  ),
                  const SizedBox(height: 16),
                  OfficeRadiusMap(
                    insideRadius: true,
                    onTap: _openOutsideRadiusDemo,
                  ),
                  const SizedBox(height: 16),
                  HadirkuKvCard(
                    entries: [
                      HadirkuKvEntry(label: 'Lokasi', value: s.officeName),
                      HadirkuKvEntry(
                        label: 'Jarak',
                        value: '${s.distanceMeters} m, dalam radius',
                        valueColor: HadirkuColors.blue,
                      ),
                      HadirkuKvEntry(
                        label: 'Waktu server',
                        value: '${s.currentTimeLabel} WIB',
                      ),
                      HadirkuKvEntry(
                        label: 'Status',
                        value: s.isLate ? 'Terlambat' : 'Tepat waktu',
                        valueColor:
                            s.isLate ? HadirkuColors.late : HadirkuColors.ink,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Mode kerja',
                    style: TextStyle(
                      fontSize: 14,
                      height: 17 / 14,
                      fontWeight: FontWeight.w600,
                      color: HadirkuColors.neutralText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  HadirkuSegmentedControl(
                    leftLabel: 'Kantor (WFO)',
                    rightLabel: 'Rumah (WFH)',
                    selectedIndex: _mode == WorkMode.wfo ? 0 : 1,
                    onChanged: (idx) {
                      if (idx == 1 && !s.wfhAllowed) {
                        showHadirkuTopNotification(
                          context,
                          title: 'WFH belum tersedia',
                          subtitle: 'WFH belum diizinkan HRD untuk akun Anda.',
                          icon: HadirkuIconType.circleExclamation,
                          tone: HadirkuNotificationTone.warning,
                        );
                        return;
                      }
                      setState(() {
                        _mode = idx == 0 ? WorkMode.wfo : WorkMode.wfh;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'WFH hanya bisa dipilih bila HRD mengizinkannya untuk akun Anda.',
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
                label: 'Konfirmasi absen masuk',
                onPressed: _confirm,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `04 Absen masuk tercatat` screen in design/hadirku-mobile.figcraft
/// with choreographed check-in confirmation motion.
class AbsenMasukTercatatScreen extends StatefulWidget {
  const AbsenMasukTercatatScreen({
    super.key,
    required this.officeName,
    required this.checkInTimeLabel,
    required this.mode,
    required this.statusLabel,
    required this.isLate,
    required this.earliestCheckOut,
  });

  final String officeName;
  final String checkInTimeLabel;
  final WorkMode mode;
  final String statusLabel;
  final bool isLate;
  final String earliestCheckOut;

  @override
  State<AbsenMasukTercatatScreen> createState() =>
      _AbsenMasukTercatatScreenState();
}

class _AbsenMasukTercatatScreenState extends State<AbsenMasukTercatatScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _staggered({
    required double begin,
    required double end,
    required Widget child,
  }) {
    return AnimatedBuilder(
      animation: _controller,
      child: child,
      builder: (context, staticChild) {
        final t = Curves.easeOutCubic.transform(
          ((_controller.value - begin) / (end - begin)).clamp(0.0, 1.0),
        );
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - t)),
            child: staticChild,
          ),
        );
      },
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
                  children: [
                    const Spacer(),
                    Center(
                      child: GestureDetector(
                        onTap: () => _controller.forward(from: 0),
                        child: AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) {
                            return CheckInSuccessIllustration(
                              progress: _controller.value,
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _staggered(
                      begin: 0.30,
                      end: 0.64,
                      child: Column(
                        children: [
                          const Text(
                            'Absen masuk tercatat',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              height: 29 / 24,
                              fontWeight: FontWeight.w700,
                              color: HadirkuColors.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.officeName.isEmpty ||
                                    widget.officeName == '-'
                                ? 'Pukul ${widget.checkInTimeLabel} WIB.'
                                : 'Pukul ${widget.checkInTimeLabel} WIB di ${widget.officeName}.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 17 / 14,
                              fontWeight: FontWeight.w400,
                              color: HadirkuColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _staggered(
                      begin: 0.44,
                      end: 0.78,
                      child: HadirkuKvCard(
                        entries: [
                          HadirkuKvEntry(
                            label: 'Mode',
                            value: widget.mode.label,
                          ),
                          HadirkuKvEntry(
                            label: 'Status',
                            value: widget.statusLabel,
                            valueColor: widget.isLate
                                ? HadirkuColors.late
                                : HadirkuColors.ink,
                          ),
                          HadirkuKvEntry(
                            label: 'Pulang paling cepat',
                            value: widget.earliestCheckOut,
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(height: 16),
                    _staggered(
                      begin: 0.56,
                      end: 0.92,
                      child: HadirkuButton(
                        label: 'Kembali ke beranda',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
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

/// `05 Di luar radius` screen in design/hadirku-mobile.figcraft.
class DiLuarRadiusScreen extends StatelessWidget {
  const DiLuarRadiusScreen({
    super.key,
    required this.onLocationRefreshed,
    required this.onRequestLeave,
  });

  final VoidCallback onLocationRefreshed;
  final VoidCallback onRequestLeave;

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
                  const HadirkuSubHeader(
                    title: 'Absen masuk',
                    trailing: HadirkuBadge(
                      label: 'Di luar radius',
                      tone: BadgeTone.error,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const OfficeRadiusMap(insideRadius: false),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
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
                        SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Anda di luar radius kantor',
                                style: TextStyle(
                                  fontSize: 16,
                                  height: 19 / 16,
                                  fontWeight: FontWeight.w700,
                                  color: HadirkuColors.error,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Absen WFO hanya bisa dalam jarak 50 m. Mendekat ke kantor lalu perbarui lokasi, atau ajukan izin bila tidak masuk.',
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
                  const SizedBox(height: 16),
                  HadirkuKvCard(
                    entries: [
                      const HadirkuKvEntry(label: 'Akurasi GPS', value: '-'),
                      HadirkuKvEntry(
                        label: 'Lokasi diperbarui',
                        value: '${DashboardState.formatTime(DateTime.now())} WIB',
                      ),
                    ],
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
                    label: 'Perbarui lokasi',
                    onPressed: () {
                      showHadirkuTopNotification(
                        context,
                        title: 'Lokasi diperbarui',
                        subtitle: 'Berada di dalam radius kantor.',
                        badgeLabel: 'Dalam radius',
                        icon: HadirkuIconType.mapPin,
                      );
                      onLocationRefreshed();
                    },
                  ),
                  const SizedBox(height: 12),
                  HadirkuButton(
                    label: 'Ajukan izin',
                    kind: HadirkuButtonKind.secondaryBlue,
                    onPressed: onRequestLeave,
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

/// `06a Konfirmasi absen pulang` screen in design/hadirku-mobile.figcraft.
class KonfirmasiAbsenPulangScreen extends StatelessWidget {
  const KonfirmasiAbsenPulangScreen({
    super.key,
    required this.state,
    required this.onConfirmCheckOut,
  });

  final DashboardState state;
  final VoidCallback onConfirmCheckOut;

  @override
  Widget build(BuildContext context) {
    final nowLabel = DashboardState.formatTime(DateTime.now());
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
                  const HadirkuSubHeader(title: 'Absen pulang'),
                  const SizedBox(height: 16),
                  HadirkuCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Hari ini, ${state.workMode.shortLabel}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 14 / 12,
                                  fontWeight: FontWeight.w400,
                                  color: HadirkuColors.muted,
                                ),
                              ),
                            ),
                            const HadirkuBadge(
                              label: 'Hadir',
                              tone: BadgeTone.approved,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _CompactMetric(
                                label: 'Masuk',
                                value: state.checkInTimeLabel ?? '--:--',
                                color: HadirkuColors.ink,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _CompactMetric(
                                label: 'Pulang',
                                value: nowLabel,
                                color: HadirkuColors.ink,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _CompactMetric(
                                label: 'Durasi kerja',
                                value: state.workDurationLabel,
                                color: HadirkuColors.blue,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const WorkHoursBar(progress: 1.0, showMarker: false),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  HadirkuKvCard(
                    entries: [
                      HadirkuKvEntry(label: 'Lokasi', value: state.officeName),
                      HadirkuKvEntry(
                        label: 'Jarak',
                        value: state.officeName == '-'
                            ? '-'
                            : '${state.distanceMeters} m, dalam radius',
                      ),
                      HadirkuKvEntry(
                        label: 'Waktu server',
                        value: '$nowLabel WIB',
                      ),
                      if (state.overtimeApprovedToday)
                        const HadirkuKvEntry(
                          label: 'Lembur disetujui',
                          value: 'Tersedia hari ini',
                        ),
                    ],
                  ),
                  if (state.overtimeApprovedToday) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: HadirkuColors.blueSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          HadirkuIcon(
                            HadirkuIconType.timer,
                            color: HadirkuColors.ink,
                            size: 18,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Lembur hari ini dapat dimulai dari Beranda segera setelah absen pulang tercatat.',
                              style: TextStyle(
                                fontSize: 12,
                                height: 14 / 12,
                                fontWeight: FontWeight.w400,
                                color: HadirkuColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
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
                label: 'Konfirmasi absen pulang',
                onPressed: () {
                  playAttendanceSound(AttendanceSoundKind.checkOut);
                  HapticFeedback.lightImpact();
                  onConfirmCheckOut();
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactMetric extends StatelessWidget {
  const _CompactMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            height: 14 / 12,
            fontWeight: FontWeight.w400,
            color: HadirkuColors.muted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            height: 29 / 24,
            fontWeight: FontWeight.w700,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// `06c Lembur berlangsung` screen in design/hadirku-mobile.figcraft.
class LemburBerlangsungScreen extends StatelessWidget {
  const LemburBerlangsungScreen({
    super.key,
    required this.state,
    required this.onFinishOvertime,
  });

  final DashboardState state;
  final VoidCallback onFinishOvertime;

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
                  const HadirkuSubHeader(title: 'Lembur'),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: HadirkuColors.blue,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Durasi lembur berjalan',
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 16 / 13,
                                  fontWeight: FontWeight.w600,
                                  color: HadirkuColors.blueSoft,
                                ),
                              ),
                            ),
                            HadirkuBadge(
                              label: 'Berlangsung',
                              tone: BadgeTone.whiteOnBlue,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          state.overtimeElapsedLabel,
                          style: const TextStyle(
                            fontSize: 48,
                            height: 58 / 48,
                            fontWeight: FontWeight.w700,
                            color: HadirkuColors.white,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Mulai pukul ${state.overtimeStartLabel} WIB di ${state.officeName}',
                          style: const TextStyle(
                            fontSize: 13,
                            height: 16 / 13,
                            fontWeight: FontWeight.w400,
                            color: HadirkuColors.blueSoft,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const HadirkuProgressBar(
                          fraction: 0.58,
                          trackColor: HadirkuColors.blueInk,
                          fillColor: HadirkuColors.white,
                        ),
                        const SizedBox(height: 12),
                        const Row(
                          children: [
                            Text(
                              '17.00',
                              style: TextStyle(
                                fontSize: 12,
                                height: 14 / 12,
                                color: HadirkuColors.blueSoft,
                              ),
                            ),
                            Spacer(),
                            Text(
                              '20.00',
                              style: TextStyle(
                                fontSize: 12,
                                height: 14 / 12,
                                color: HadirkuColors.blueSoft,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  HadirkuKvCard(
                    entries: [
                      const HadirkuKvEntry(
                        label: 'Jadwal lembur',
                        value: '-',
                      ),
                      HadirkuKvEntry(
                        label: 'Diajukan oleh',
                        value: state.managerName,
                      ),
                      const HadirkuKvEntry(
                        label: 'Alasan',
                        value: '-',
                      ),
                      HadirkuKvEntry(
                        label: 'Mode kerja',
                        value: state.workMode.label,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Tekan Selesai lembur saat pekerjaan berakhir agar durasi tercatat pada rekap bulanan.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 16 / 12,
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
                label: 'Selesai lembur',
                onPressed: () {
                  onFinishOvertime();
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
