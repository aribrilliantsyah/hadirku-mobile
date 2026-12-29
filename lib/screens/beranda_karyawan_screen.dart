import 'package:flutter/material.dart';
import '../models/dashboard_models.dart';
import '../theme/hadirku_theme.dart';
import '../widgets/hadirku_components.dart';
import '../widgets/lucide_icons.dart';

/// Employee home dashboard implementing both FigCraft states:
/// - `02 Beranda, belum absen`
/// - `06 Beranda, sudah masuk`
class BerandaKaryawanScreen extends StatelessWidget {
  const BerandaKaryawanScreen({
    super.key,
    required this.state,
    required this.onCheckIn,
    required this.onCheckOut,
    required this.onToggleOvertime,
    required this.onTapSubmission,
    required this.onTapAvatar,
  });

  final DashboardState state;
  final VoidCallback onCheckIn;
  final VoidCallback onCheckOut;
  final VoidCallback onToggleOvertime;
  final ValueChanged<SubmissionItem> onTapSubmission;
  final VoidCallback onTapAvatar;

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
        DashboardHeader(
          dateLabel: state.dateLabel,
          title: state.employeeName.isEmpty || state.employeeName == '-'
              ? 'Halo'
              : 'Halo, ${state.employeeName}',
          trailing: HadirkuAvatar(
            initials: state.employeeInitials,
            photoBytes: state.profilePhotoBytes,
            onTap: onTapAvatar,
          ),
        ),
        const SizedBox(height: HadirkuMetrics.sectionGap),
        if (!state.hasCheckedIn) ...[
          _CheckInHeroCard(state: state, onCheckIn: onCheckIn),
          const SizedBox(height: HadirkuMetrics.sectionGap),
          _LeaveQuotaCard(
            remainingDays: state.remainingLeaveDays,
            totalDays: state.totalLeaveDays,
          ),
          const SizedBox(height: HadirkuMetrics.sectionGap),
          _RecentSubmissionsCard(
            items: state.recentSubmissions,
            onTapItem: onTapSubmission,
          ),
        ] else ...[
          _CheckedInCard(state: state, onCheckOut: onCheckOut),
          if (state.overtimeApprovedToday) ...[
            const SizedBox(height: HadirkuMetrics.sectionGap),
            _OvertimeApprovedBanner(
              started: state.overtimeStarted,
              onPressed: onToggleOvertime,
            ),
          ],
          const SizedBox(height: HadirkuMetrics.sectionGap),
          _MonthlyRecapCard(recap: state.monthlyRecap),
        ],
      ],
    );
  }
}

class _CheckInHeroCard extends StatelessWidget {
  const _CheckInHeroCard({
    required this.state,
    required this.onCheckIn,
  });

  final DashboardState state;
  final VoidCallback onCheckIn;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(HadirkuMetrics.heroPadding),
      decoration: BoxDecoration(
        color: HadirkuColors.blue,
        borderRadius: BorderRadius.circular(HadirkuMetrics.heroRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  state.workScheduleLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 14 / 12,
                    fontWeight: FontWeight.w400,
                    color: HadirkuColors.blueMutedText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const HadirkuBadge(
                label: 'Belum absen',
                tone: BadgeTone.error,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            state.currentTimeLabel,
            style: const TextStyle(
              fontSize: 48,
              height: 58 / 48,
              fontWeight: FontWeight.w700,
              color: HadirkuColors.white,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const HadirkuIcon(
                HadirkuIconType.mapPin,
                color: HadirkuColors.white,
                size: 14,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  state.officeName.isEmpty || state.officeName == '-'
                      ? 'Lokasi kantor belum dimuat'
                      : 'Dalam radius kantor, ${state.distanceMeters} m dari ${state.officeName}',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 16 / 13,
                    fontWeight: FontWeight.w400,
                    color: HadirkuColors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          HadirkuCtaButton(
            label: 'Absen masuk',
            icon: HadirkuIconType.logIn,
            backgroundColor: HadirkuColors.white,
            foregroundColor: HadirkuColors.blue,
            onPressed: onCheckIn,
          ),
          if (state.lateNote.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              state.lateNote,
              style: const TextStyle(
                fontSize: 12,
                height: 14 / 12,
                fontWeight: FontWeight.w400,
                color: HadirkuColors.blueMutedText,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LeaveQuotaCard extends StatelessWidget {
  const _LeaveQuotaCard({
    required this.remainingDays,
    required this.totalDays,
  });

  final int remainingDays;
  final int totalDays;

  @override
  Widget build(BuildContext context) {
    final ratio = totalDays > 0 ? remainingDays / totalDays : 0.0;
    return HadirkuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Jatah cuti tahunan',
                  style: TextStyle(
                    fontSize: 14,
                    height: 17 / 14,
                    fontWeight: FontWeight.w600,
                    color: HadirkuColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$remainingDays dari $totalDays hari',
                style: const TextStyle(
                  fontSize: 14,
                  height: 17 / 14,
                  fontWeight: FontWeight.w600,
                  color: HadirkuColors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          HadirkuProgressBar(fraction: ratio),
        ],
      ),
    );
  }
}

class _RecentSubmissionsCard extends StatelessWidget {
  const _RecentSubmissionsCard({
    required this.items,
    required this.onTapItem,
  });

  final List<SubmissionItem> items;
  final ValueChanged<SubmissionItem> onTapItem;

  @override
  Widget build(BuildContext context) {
    return HadirkuCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pengajuan terakhir',
            style: TextStyle(
              fontSize: 14,
              height: 17 / 14,
              fontWeight: FontWeight.w600,
              color: HadirkuColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            const HadirkuCardRow(
              child: Text(
                'Belum ada pengajuan.',
                style: TextStyle(
                  fontSize: 13,
                  color: HadirkuColors.muted,
                ),
              ),
            )
          else
            for (final item in items)
              HadirkuCardRow(
                onTap: () => onTapItem(item),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 17 / 14,
                              fontWeight: FontWeight.w600,
                              color: HadirkuColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.homeSubtitle,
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
                    const SizedBox(width: 12),
                    HadirkuBadge(label: item.statusLabel, tone: item.tone),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _CheckedInCard extends StatelessWidget {
  const _CheckedInCard({
    required this.state,
    required this.onCheckOut,
  });

  final DashboardState state;
  final VoidCallback onCheckOut;

  @override
  Widget build(BuildContext context) {
    final badgeLabel = state.hasCheckedOut
        ? 'Selesai'
        : (state.isLate ? 'Terlambat' : 'Hadir');
    final badgeTone = state.hasCheckedOut
        ? BadgeTone.approved
        : (state.isLate ? BadgeTone.late : BadgeTone.approved);

    return HadirkuCard(
      radius: HadirkuMetrics.attendanceCardRadius,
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
              const SizedBox(width: 8),
              HadirkuBadge(label: badgeLabel, tone: badgeTone),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _TimeMetric(
                  label: 'Masuk',
                  value: state.checkInTimeLabel ?? '--:--',
                  valueColor: HadirkuColors.ink,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _TimeMetric(
                  label: 'Pulang',
                  value: state.checkOutTimeLabel ?? '--:--',
                  valueColor: state.hasCheckedOut
                      ? HadirkuColors.ink
                      : HadirkuColors.muted,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _TimeMetric(
                  label: 'Durasi kerja',
                  value: state.workDurationLabel,
                  valueColor: HadirkuColors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          WorkHoursBar(progress: state.workProgress),
          if (state.hasCheckedOut || state.earliestCheckOutLabel.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              state.hasCheckedOut
                  ? 'Presensi hari ini telah dicatat lengkap.'
                  : state.earliestCheckOutLabel,
              style: const TextStyle(
                fontSize: 12,
                height: 14 / 12,
                fontWeight: FontWeight.w400,
                color: HadirkuColors.muted,
              ),
            ),
          ],
          const SizedBox(height: 10),
          HadirkuCtaButton(
            label: state.hasCheckedOut ? 'Sudah absen pulang' : 'Absen pulang',
            icon: state.hasCheckedOut
                ? HadirkuIconType.check
                : HadirkuIconType.logOut,
            backgroundColor: state.hasCheckedOut
                ? HadirkuColors.track
                : HadirkuColors.blue,
            foregroundColor: state.hasCheckedOut
                ? HadirkuColors.muted
                : HadirkuColors.white,
            onPressed: state.hasCheckedOut ? null : onCheckOut,
          ),
        ],
      ),
    );
  }
}

class _TimeMetric extends StatelessWidget {
  const _TimeMetric({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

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
        Text(
          value,
          style: TextStyle(
            fontSize: 28,
            height: 34 / 28,
            fontWeight: FontWeight.w700,
            color: valueColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _OvertimeApprovedBanner extends StatelessWidget {
  const _OvertimeApprovedBanner({
    required this.started,
    required this.onPressed,
  });

  final bool started;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: HadirkuColors.blueSoft,
      borderRadius: BorderRadius.circular(HadirkuMetrics.cardRadius),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(HadirkuMetrics.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const HadirkuIcon(
                HadirkuIconType.timer,
                color: HadirkuColors.blue,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      started ? 'Lembur sedang berjalan' : 'Lembur hari ini disetujui',
                      style: const TextStyle(
                        fontSize: 14,
                        height: 17 / 14,
                        fontWeight: FontWeight.w600,
                        color: HadirkuColors.blueInk,
                      ),
                    ),
                    Text(
                      started
                          ? 'Ketuk Selesai untuk mengakhiri lembur'
                          : 'Mulai setelah absen pulang',
                      style: const TextStyle(
                        fontSize: 12,
                        height: 14 / 12,
                        fontWeight: FontWeight.w400,
                        color: HadirkuColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                started ? 'Selesai' : 'Mulai',
                style: const TextStyle(
                  fontSize: 14,
                  height: 17 / 14,
                  fontWeight: FontWeight.w700,
                  color: HadirkuColors.blue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthlyRecapCard extends StatelessWidget {
  const _MonthlyRecapCard({required this.recap});

  final MonthlyRecap recap;

  @override
  Widget build(BuildContext context) {
    return HadirkuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            recap.periodLabel,
            style: const TextStyle(
              fontSize: 14,
              height: 17 / 14,
              fontWeight: FontWeight.w600,
              color: HadirkuColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _RecapStat(
                  label: 'Hadir',
                  value: '${recap.presentDays}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RecapStat(
                  label: 'Terlambat',
                  value: '${recap.lateCount}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RecapStat(
                  label: 'Izin',
                  value: '${recap.leaveCount}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _RecapStat(
                  label: 'Lembur',
                  value: recap.overtimeLabel,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecapStat extends StatelessWidget {
  const _RecapStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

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
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            height: 26 / 22,
            fontWeight: FontWeight.w700,
            color: HadirkuColors.ink,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
