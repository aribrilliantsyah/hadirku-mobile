import 'dart:async';
import 'package:flutter/material.dart';
import '../models/dashboard_models.dart';
import '../theme/hadirku_theme.dart';
import '../widgets/hadirku_components.dart';
import '../widgets/lucide_icons.dart';
import 'auth_screens.dart';
import 'beranda_karyawan_screen.dart';
import 'beranda_tim_screen.dart';
import 'check_in_flow_screens.dart';
import 'lembur_tim_screens.dart';
import 'pengajuan_screens.dart';
import 'persetujuan_screens.dart';
import 'profil_screens.dart';
import 'riwayat_screens.dart';

/// Main interactive shell hosting all Hadirku mobile tabs and screen flows
/// with live dummy datasets for end-to-end testing.
class DashboardShell extends StatefulWidget {
  const DashboardShell({
    super.key,
    this.initialPreset = DashboardPreset.karyawanBelumAbsen,
    this.startLoggedOut = false,
  });

  final DashboardPreset initialPreset;
  final bool startLoggedOut;

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  late DashboardState _state;
  late bool _isLoggedIn;
  HadirkuTab _currentTab = HadirkuTab.beranda;
  Timer? _postCheckOutResetTimer;

  @override
  void initState() {
    super.initState();
    _state = DashboardState.fromPreset(widget.initialPreset);
    _isLoggedIn = !widget.startLoggedOut;
  }

  @override
  void dispose() {
    _postCheckOutResetTimer?.cancel();
    dismissHadirkuTopNotification();
    super.dispose();
  }

  List<HadirkuTab> get _visibleTabs {
    if (_state.isManager) {
      return const [
        HadirkuTab.beranda,
        HadirkuTab.riwayat,
        HadirkuTab.pengajuan,
        HadirkuTab.persetujuan,
        HadirkuTab.profil,
      ];
    }
    return const [
      HadirkuTab.beranda,
      HadirkuTab.riwayat,
      HadirkuTab.pengajuan,
      HadirkuTab.profil,
    ];
  }

  void _selectPreset(DashboardPreset preset) {
    _postCheckOutResetTimer?.cancel();
    final base = DashboardState.fromPreset(preset);
    setState(() {
      _isLoggedIn = true;
      // Preserve live dummy submissions & approvals across role switches so users
      // can submit leave as Karyawan and immediately approve it as Atasan.
      _state = base.copyWith(
        submissions: _state.submissions,
        attendancePeriods: _state.attendancePeriods,
        pendingApprovals: _state.pendingApprovals,
        decidedApprovals: _state.decidedApprovals,
        totalPendingApprovalsCount: _state.totalPendingApprovalsCount,
        totalDecidedApprovalsCount: _state.totalDecidedApprovalsCount,
        remainingLeaveDays: _state.remainingLeaveDays,
        hasProfilePhoto: _state.hasProfilePhoto,
        profilePhotoBytes: () => _state.profilePhotoBytes,
      );
      if (!_visibleTabs.contains(_currentTab)) {
        _currentTab = HadirkuTab.beranda;
      }
    });
  }

  void _showNotification({
    required String title,
    String? subtitle,
    String? badgeLabel,
    HadirkuIconType icon = HadirkuIconType.circleCheck,
    HadirkuNotificationTone tone = HadirkuNotificationTone.success,
  }) {
    showHadirkuTopNotification(
      context,
      title: title,
      subtitle: subtitle,
      badgeLabel: badgeLabel,
      icon: icon,
      tone: tone,
    );
  }

  List<AttendancePeriodData> _updateTodayAttendance({
    required String title,
    required String subtitle,
    required String modeDetailLabel,
    required String checkInLabel,
    required String checkOutLabel,
    required String durationLabel,
    required double progress,
    bool? hasOvertime,
  }) {
    final now = DateTime.now();
    const shortDays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final todayId = 'att-${now.year}-${now.month}-${now.day}';
    final distanceText = _state.officeName == '-'
        ? '-'
        : '${_state.distanceMeters} m, dalam radius';
    final todayRecord = AttendanceRecord(
      id: todayId,
      dayNumber: now.day.toString().padLeft(2, '0'),
      dayShort: shortDays[(now.weekday - 1).clamp(0, 6)],
      fullDateLabel: DashboardState.formatIndonesianDate(now),
      title: title,
      subtitle: subtitle,
      statusLabel: checkOutLabel != '--:--' ? 'Hadir' : 'Masuk',
      tone: BadgeTone.approved,
      checkInLabel: checkInLabel,
      checkOutLabel: checkOutLabel,
      durationLabel: durationLabel,
      progress: progress,
      modeDetailLabel: modeDetailLabel,
      scheduleLabel: _state.workScheduleShort,
      lateDurationLabel: _state.isLate ? 'Terlambat' : 'Tepat waktu',
      checkInDistanceLabel: distanceText,
      checkOutDistanceLabel: checkOutLabel != '--:--' ? distanceText : '-',
      hasOvertime: hasOvertime ?? false,
    );

    final periods = List<AttendancePeriodData>.from(_state.attendancePeriods);
    if (periods.isEmpty) {
      final monthYear = DashboardState.formatMonthYear(now);
      return [
        AttendancePeriodData(
          label: monthYear,
          rangeSubtitle: 'Periode $monthYear',
          presentSummary: '1 hari',
          lateSummary: '0 kali',
          overtimeSummary: (hasOvertime ?? false) ? '1 kali' : '0 jam',
          records: [todayRecord],
        ),
      ];
    }

    final current = periods.first;
    final hasToday = current.records.any((r) => r.id == todayId);
    final updatedRecords = hasToday
        ? current.records.map((record) {
            if (record.id != todayId) return record;
            return record.copyWith(
              title: title,
              subtitle: subtitle,
              modeDetailLabel: modeDetailLabel,
              checkInLabel: checkInLabel,
              checkOutLabel: checkOutLabel,
              durationLabel: durationLabel,
              progress: progress,
              hasOvertime: hasOvertime,
            );
          }).toList()
        : [todayRecord, ...current.records];
    periods[0] = current.copyWith(records: updatedRecords);
    return periods;
  }

  void _openCheckInConfirmation() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KonfirmasiAbsenMasukScreen(
          state: _state,
          onConfirmCheckIn: (mode) {
            final nowLabel = DashboardState.formatTime(DateTime.now());
            setState(() {
              _state = _state.copyWith(
                preset: DashboardPreset.karyawanSudahMasuk,
                workMode: mode,
                currentTimeLabel: nowLabel,
                checkInTimeLabel: () => nowLabel,
                checkOutTimeLabel: () => null,
                workDurationLabel: '0:01',
                workProgress: 0.15,
                attendancePeriods: _updateTodayAttendance(
                  title: '$nowLabel sampai sekarang',
                  subtitle: mode.label,
                  modeDetailLabel: mode == WorkMode.wfo
                      ? (_state.officeName == '-'
                          ? 'Kantor (WFO)'
                          : 'Kantor (WFO) di ${_state.officeName}')
                      : 'Rumah (WFH)',
                  checkInLabel: nowLabel,
                  checkOutLabel: '--:--',
                  durationLabel: '0:01',
                  progress: 0.15,
                ),
              );
            });
          },
          onOpenLeaveForm: _openLeaveFormFromAnywhere,
        ),
      ),
    );
  }

  Future<void> _openLeaveFormFromAnywhere() async {
    final created = await Navigator.of(context).push<SubmissionItem>(
      MaterialPageRoute<SubmissionItem>(
        builder: (_) => AjukanIzinScreen(
          remainingLeaveDays: _state.remainingLeaveDays,
        ),
      ),
    );
    if (created != null && mounted) {
      _addSubmission(created);
    }
  }

  Future<void> _handleCheckOut() async {
    if (_state.hasCheckedOut) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KonfirmasiAbsenPulangScreen(
          state: _state,
          onConfirmCheckOut: () {
            final nowLabel = DashboardState.formatTime(DateTime.now());
            final inLabel = _state.checkInTimeLabel ?? nowLabel;
            setState(() {
              _state = _state.copyWith(
                checkOutTimeLabel: () => nowLabel,
                workDurationLabel: _state.workDurationLabel,
                workProgress: 1.0,
                attendancePeriods: _updateTodayAttendance(
                  title: '$inLabel sampai $nowLabel',
                  subtitle: _state.workMode.label,
                  modeDetailLabel: _state.workMode == WorkMode.wfo
                      ? (_state.officeName == '-'
                          ? 'Kantor (WFO)'
                          : 'Kantor (WFO) di ${_state.officeName}')
                      : 'Rumah (WFH)',
                  checkInLabel: inLabel,
                  checkOutLabel: nowLabel,
                  durationLabel: _state.workDurationLabel,
                  progress: 1.0,
                ),
              );
            });
            _showNotification(
              title: 'Absen pulang tercatat',
              subtitle: 'Pukul $nowLabel WIB',
              badgeLabel: 'Selesai',
              icon: HadirkuIconType.circleCheck,
            );
            _postCheckOutResetTimer?.cancel();
            _postCheckOutResetTimer = Timer(const Duration(seconds: 3), () {
              if (!mounted ||
                  !_isLoggedIn ||
                  !_state.hasCheckedOut ||
                  _state.overtimeStarted) {
                return;
              }
              _selectPreset(DashboardPreset.karyawanBelumAbsen);
            });
          },
        ),
      ),
    );
  }

  void _handleOvertimeAction() {
    _postCheckOutResetTimer?.cancel();
    if (!_state.overtimeStarted) {
      setState(() {
        _state = _state.copyWith(overtimeStarted: true);
      });
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LemburBerlangsungScreen(
          state: _state,
          onFinishOvertime: () {
            final nowLabel = DashboardState.formatTime(DateTime.now());
            final inLabel = _state.checkInTimeLabel ?? '--:--';
            final outLabel = _state.checkOutTimeLabel ?? nowLabel;
            setState(() {
              _state = _state.copyWith(
                overtimeStarted: false,
                attendancePeriods: _updateTodayAttendance(
                  title: '$inLabel sampai $outLabel',
                  subtitle: '${_state.workMode.label} • Lembur selesai',
                  modeDetailLabel: _state.officeName == '-'
                      ? _state.workMode.label
                      : '${_state.workMode.label} di ${_state.officeName}',
                  checkInLabel: inLabel,
                  checkOutLabel: outLabel,
                  durationLabel: _state.workDurationLabel,
                  progress: 1.0,
                  hasOvertime: true,
                ),
              );
            });
            _showNotification(
              title: 'Lembur selesai dicatat',
              subtitle: 'Durasi lembur masuk ke rekap bulanan.',
              badgeLabel: 'Tercatat',
              icon: HadirkuIconType.timer,
            );
          },
        ),
      ),
    );
  }

  void _addSubmission(SubmissionItem created) {
    final employeeLabel = _state.employeeName.isEmpty
        ? 'Karyawan'
        : _state.employeeName;
    final approvalCounterpart = ApprovalQueueItem(
      id: 'apr-${created.id}',
      employeeInitials: _state.employeeInitials,
      employeeName: employeeLabel,
      shortEmployeeLabel: employeeLabel,
      title: '${created.typeTitle}, $employeeLabel',
      cardTitle: created.title,
      detailTitle: '${created.typeTitle}, $employeeLabel',
      subtitle: '${created.dateLabel}. Menunggu persetujuan',
      stageSubtitle: 'Tahap 1, baru diajukan',
      reason: created.reason,
      dateLabel: created.dateLabel,
      requestedBy: employeeLabel,
      category: created.category,
      icon: created.icon,
      statusLabel: 'Menunggu',
      tone: BadgeTone.late,
      approvalSteps: created.approvalSteps,
    );

    setState(() {
      final isAnnualLeave = created.typeTitle == 'Cuti tahunan';
      _state = _state.copyWith(
        submissions: [created, ..._state.submissions],
        pendingApprovals: [approvalCounterpart, ..._state.pendingApprovals],
        totalPendingApprovalsCount: _state.totalPendingApprovalsCount + 1,
        remainingLeaveDays: isAnnualLeave
            ? (_state.remainingLeaveDays - 1).clamp(0, _state.totalLeaveDays)
            : _state.remainingLeaveDays,
      );
      _currentTab = HadirkuTab.pengajuan;
    });
    _showNotification(
      title: 'Pengajuan berhasil dikirim',
      subtitle: '${created.title} menunggu persetujuan.',
      badgeLabel: 'Terkirim',
    );
  }

  void _cancelSubmission(String id) {
    final target = _state.submissions.where((s) => s.id == id).firstOrNull;
    final restoreQuota =
        target != null && target.typeTitle == 'Cuti tahunan' && target.canCancel;

    setState(() {
      final updated = _state.submissions.map((item) {
        if (item.id != id) return item;
        return item.copyWith(
          statusLabel: 'Dibatalkan',
          tone: BadgeTone.neutral,
          subtitle: 'Dibatalkan oleh Anda',
          homeSubtitle: 'Dibatalkan oleh Anda',
          canCancel: false,
        );
      }).toList();
      final filteredApprovals = _state.pendingApprovals
          .where((a) => a.id != 'apr-$id')
          .toList();
      final removedFromQueue =
          filteredApprovals.length != _state.pendingApprovals.length;
      _state = _state.copyWith(
        submissions: updated,
        pendingApprovals: filteredApprovals,
        totalPendingApprovalsCount: removedFromQueue
            ? (_state.totalPendingApprovalsCount - 1).clamp(0, 9999)
            : _state.totalPendingApprovalsCount,
        remainingLeaveDays: restoreQuota
            ? (_state.remainingLeaveDays + 1).clamp(0, _state.totalLeaveDays)
            : _state.remainingLeaveDays,
      );
    });
    _showNotification(
      title: 'Pengajuan dibatalkan',
      subtitle: 'Status pengajuan telah diperbarui.',
      icon: HadirkuIconType.circleExclamation,
      tone: HadirkuNotificationTone.warning,
    );
  }

  void _openSubmissionDetail(SubmissionItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailPengajuanScreen(
          item: item,
          onCancel: () => _cancelSubmission(item.id),
        ),
      ),
    );
  }

  void _openTeamOvertimeForm() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AjukanLemburScreen(
          teamDirectory: _state.teamDirectory,
          onSubmitted: (payload) {
            final now = DateTime.now().millisecondsSinceEpoch;
            final newDecidedEntries = payload.members.take(5).map((member) {
              final initials = member.username.length >= 2
                  ? member.username
                      .substring(member.username.length - 2)
                      .toUpperCase()
                  : 'TM';
              return ApprovalQueueItem(
                id: 'ot-$now-${member.id}',
                employeeInitials: initials,
                employeeName: member.name,
                shortEmployeeLabel: member.username,
                title: 'Lembur, ${payload.dateLabel}',
                cardTitle: 'Lembur, ${payload.dateLabel}',
                detailTitle: 'Lembur, ${member.name}',
                subtitle: '${payload.hoursLabel}, ${payload.reason}',
                stageSubtitle: 'Diajukan baru saja',
                reason: '${payload.hoursLabel}, ${payload.reason}',
                dateLabel: '${payload.dateLabel} 2026',
                overtimeRangeLabel: payload.hoursLabel,
                requestedBy: _state.employeeName,
                category: SubmissionCategory.lembur,
                icon: HadirkuIconType.timer,
                statusLabel: 'Disetujui',
                tone: BadgeTone.approved,
                isPending: false,
                decidedAtLabel:
                    'Diajukan hari ini, ${DashboardState.formatTime(DateTime.now())}',
                forwardingLabel: 'Diteruskan ke tahap persetujuan berikutnya',
                forwardingHighlight: true,
                approvalSteps: [
                  ApprovalStep(
                    name: _state.employeeName.isEmpty
                        ? 'Atasan'
                        : _state.employeeName,
                    role: 'Yang mengajukan',
                    statusText: 'Tidak perlu menyetujui lagi',
                    state: ApprovalStepState.submitted,
                  ),
                  const ApprovalStep(
                    name: 'HRD',
                    role: 'Tahap akhir',
                    statusText: 'Menunggu persetujuan',
                    state: ApprovalStepState.waiting,
                  ),
                ],
              );
            }).toList();

            setState(() {
              _state = _state.copyWith(
                decidedApprovals: [
                  ...newDecidedEntries,
                  ..._state.decidedApprovals,
                ],
                totalDecidedApprovalsCount:
                    _state.totalDecidedApprovalsCount + payload.members.length,
              );
            });
            _showNotification(
              title: 'Pengajuan lembur dikirim',
              subtitle:
                  'Untuk ${payload.members.length} anggota tim berhasil dikirim.',
              badgeLabel: 'Terkirim',
              icon: HadirkuIconType.timer,
            );
          },
        ),
      ),
    );
  }

  void _openTeamMemberDetail(TeamMemberItem member) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: HadirkuColors.white,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC4CDD9),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  HadirkuAvatar(
                    initials: member.initials,
                    size: 44,
                    fontSize: 16,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: HadirkuColors.ink,
                          ),
                        ),
                        Text(
                          '${member.username}, ${member.role}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: HadirkuColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  HadirkuBadge(label: member.statusLabel, tone: member.tone),
                ],
              ),
              const SizedBox(height: 16),
              HadirkuKvCard(
                entries: [
                  HadirkuKvEntry(label: 'Status hari ini', value: member.subtitle),
                  HadirkuKvEntry(label: 'Mode kerja', value: member.workModeLabel),
                  HadirkuKvEntry(
                    label: 'Jatah cuti tersisa',
                    value: '${member.remainingLeaveDays} hari',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              HadirkuButton(
                label: 'Ajukan lembur untuk tim',
                icon: HadirkuIconType.timer,
                onPressed: () {
                  Navigator.of(context).pop();
                  _openTeamOvertimeForm();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _decideApproval(ApprovalQueueItem item, bool approved, String? note) {
    final decided = item.decide(approved: approved, note: note);
    setState(() {
      _state = _state.copyWith(
        pendingApprovals:
            _state.pendingApprovals.where((a) => a.id != item.id).toList(),
        decidedApprovals: [decided, ..._state.decidedApprovals],
        totalPendingApprovalsCount:
            (_state.totalPendingApprovalsCount - 1).clamp(0, 9999),
        totalDecidedApprovalsCount: _state.totalDecidedApprovalsCount + 1,
      );
    });
    _showNotification(
      title: approved ? 'Pengajuan disetujui' : 'Pengajuan ditolak',
      subtitle: approved
          ? '${item.title} diteruskan ke tahap berikutnya.'
          : '${item.title} telah ditolak.',
      badgeLabel: approved ? 'Disetujui' : 'Ditolak',
      icon: approved
          ? HadirkuIconType.circleCheck
          : HadirkuIconType.circleExclamation,
      tone: approved
          ? HadirkuNotificationTone.success
          : HadirkuNotificationTone.error,
    );
  }

  void _openApprovalDetail(ApprovalQueueItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailPersetujuanScreen(
          item: item,
          onDecide: (approved, note) => _decideApproval(item, approved, note),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoggedIn) {
      return MasukScreen(
        onLoginSuccess: (preset) {
          _selectPreset(preset);
          setState(() => _currentTab = HadirkuTab.beranda);
        },
      );
    }

    final Widget body = switch (_currentTab) {
      HadirkuTab.beranda => _state.isManager
          ? BerandaTimScreen(
              state: _state,
              onRequestTeamOvertime: _openTeamOvertimeForm,
              onSeeAllApprovals: () =>
                  setState(() => _currentTab = HadirkuTab.persetujuan),
              onTapTeamMember: _openTeamMemberDetail,
              onTapApproval: _openApprovalDetail,
              onTapStatusBadge: () =>
                  _selectPreset(DashboardPreset.karyawanSudahMasuk),
            )
          : BerandaKaryawanScreen(
              state: _state,
              onCheckIn: _openCheckInConfirmation,
              onCheckOut: _handleCheckOut,
              onToggleOvertime: _handleOvertimeAction,
              onTapSubmission: _openSubmissionDetail,
              onTapAvatar: () => setState(() => _currentTab = HadirkuTab.profil),
            ),
      HadirkuTab.riwayat => RiwayatScreen(periods: _state.attendancePeriods),
      HadirkuTab.pengajuan => PengajuanScreen(
          submissions: _state.submissions,
          remainingLeaveDays: _state.remainingLeaveDays,
          onCreateSubmission: _addSubmission,
          onCancelSubmission: _cancelSubmission,
        ),
      HadirkuTab.persetujuan => PersetujuanScreen(
          pendingApprovals: _state.pendingApprovals,
          decidedApprovals: _state.decidedApprovals,
          totalPendingCount: _state.totalPendingApprovalsCount,
          totalDecidedCount: _state.totalDecidedApprovalsCount,
          onDecide: _decideApproval,
        ),
      HadirkuTab.profil => ProfilScreen(
          state: _state,
          onProfilePhotoChanged: (hasPhoto, photoBytes) {
            setState(() {
              _state = _state.copyWith(
                hasProfilePhoto: hasPhoto,
                profilePhotoBytes: () => photoBytes,
              );
            });
          },
          onLogout: () {
            _postCheckOutResetTimer?.cancel();
            dismissHadirkuTopNotification();
            setState(() => _isLoggedIn = false);
          },
        ),
    };

    return Scaffold(
      backgroundColor: HadirkuColors.mist,
      body: SafeArea(
        bottom: false,
        child: body,
      ),
      bottomNavigationBar: HadirkuBottomNav(
        tabs: _visibleTabs,
        currentTab: _currentTab,
        onSelectTab: (tab) {
          dismissHadirkuTopNotification();
          setState(() => _currentTab = tab);
        },
      ),
    );
  }
}
