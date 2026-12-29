import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../theme/hadirku_theme.dart';
import '../widgets/lucide_icons.dart';

/// Quick demo presets matching the 3 dashboard states in design/hadirku-mobile.figcraft.
enum DashboardPreset {
  karyawanBelumAbsen,
  karyawanSudahMasuk,
  atasanTim,
}

/// Visual tone for status badges across cards and lists.
enum BadgeTone {
  error,
  late,
  approved,
  neutral,
  whiteOnBlue,
}

extension BadgeToneStyle on BadgeTone {
  Color get background => switch (this) {
    BadgeTone.error => HadirkuColors.errorSoft,
    BadgeTone.late => HadirkuColors.lateSoft,
    BadgeTone.approved => HadirkuColors.blueSoft,
    BadgeTone.neutral => HadirkuColors.track,
    BadgeTone.whiteOnBlue => HadirkuColors.white,
  };

  Color get foreground => switch (this) {
    BadgeTone.error => HadirkuColors.error,
    BadgeTone.late => HadirkuColors.late,
    BadgeTone.approved => HadirkuColors.blueInk,
    BadgeTone.neutral => HadirkuColors.neutralText,
    BadgeTone.whiteOnBlue => HadirkuColors.blueInk,
  };
}

enum WorkMode {
  wfo,
  wfh,
}

extension WorkModeMeta on WorkMode {
  String get label => switch (this) {
    WorkMode.wfo => 'Kantor (WFO)',
    WorkMode.wfh => 'Rumah (WFH)',
  };

  String get shortLabel => switch (this) {
    WorkMode.wfo => 'WFO',
    WorkMode.wfh => 'WFH',
  };
}

enum LeaveType {
  sakit,
  cutiTahunan,
  acaraKeluarga,
}

extension LeaveTypeMeta on LeaveType {
  String get title => switch (this) {
    LeaveType.sakit => 'Sakit',
    LeaveType.cutiTahunan => 'Cuti tahunan',
    LeaveType.acaraKeluarga => 'Acara keluarga',
  };

  String subtitle(int remainingLeaveDays) => switch (this) {
    LeaveType.sakit => 'Tidak memotong jatah cuti',
    LeaveType.cutiTahunan => 'Memotong jatah cuti, sisa $remainingLeaveDays hari',
    LeaveType.acaraKeluarga => 'Tidak memotong jatah cuti',
  };

  HadirkuIconType get icon => switch (this) {
    LeaveType.sakit => HadirkuIconType.paperclip,
    LeaveType.cutiTahunan => HadirkuIconType.calendar,
    LeaveType.acaraKeluarga => HadirkuIconType.calendar,
  };
}

enum SubmissionCategory {
  izin,
  lembur,
}

enum ApprovalStepState {
  submitted,
  waiting,
  approved,
  rejected,
  pending,
}

class ApprovalStep {
  const ApprovalStep({
    required this.name,
    required this.role,
    required this.statusText,
    required this.state,
  });

  final String name;
  final String role;
  final String statusText;
  final ApprovalStepState state;
}

class SubmissionItem {
  const SubmissionItem({
    required this.id,
    required this.typeTitle,
    required this.title,
    required this.subtitle,
    required this.homeSubtitle,
    required this.dateLabel,
    required this.reason,
    required this.submittedAt,
    required this.category,
    required this.icon,
    required this.statusLabel,
    required this.tone,
    this.leaveBalanceAfterLabel,
    this.approvalSteps = const [],
    this.canCancel = false,
  });

  final String id;
  final String typeTitle;
  final String title;
  final String subtitle;
  final String homeSubtitle;
  final String dateLabel;
  final String reason;
  final String submittedAt;
  final SubmissionCategory category;
  final HadirkuIconType icon;
  final String statusLabel;
  final BadgeTone tone;
  final String? leaveBalanceAfterLabel;
  final List<ApprovalStep> approvalSteps;
  final bool canCancel;

  bool get isWaiting => statusLabel == 'Menunggu';

  SubmissionItem copyWith({
    String? statusLabel,
    BadgeTone? tone,
    String? subtitle,
    String? homeSubtitle,
    bool? canCancel,
  }) {
    return SubmissionItem(
      id: id,
      typeTitle: typeTitle,
      title: title,
      subtitle: subtitle ?? this.subtitle,
      homeSubtitle: homeSubtitle ?? this.homeSubtitle,
      dateLabel: dateLabel,
      reason: reason,
      submittedAt: submittedAt,
      category: category,
      icon: icon,
      statusLabel: statusLabel ?? this.statusLabel,
      tone: tone ?? this.tone,
      leaveBalanceAfterLabel: leaveBalanceAfterLabel,
      approvalSteps: approvalSteps,
      canCancel: canCancel ?? this.canCancel,
    );
  }
}

class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.dayNumber,
    required this.dayShort,
    required this.fullDateLabel,
    required this.title,
    required this.subtitle,
    required this.modeDetailLabel,
    required this.statusLabel,
    required this.tone,
    required this.checkInLabel,
    required this.checkOutLabel,
    required this.durationLabel,
    required this.progress,
    required this.scheduleLabel,
    required this.lateDurationLabel,
    required this.checkInDistanceLabel,
    required this.checkOutDistanceLabel,
    this.isLate = false,
    this.isLeave = false,
    this.hasOvertime = false,
    this.overtimeRangeLabel,
    this.overtimeDurationLabel,
    this.overtimeStatusLabel,
  });

  final String id;
  final String dayNumber;
  final String dayShort;
  final String fullDateLabel;
  final String title;
  final String subtitle;
  final String modeDetailLabel;
  final String statusLabel;
  final BadgeTone tone;
  final String checkInLabel;
  final String checkOutLabel;
  final String durationLabel;
  final double progress;
  final String scheduleLabel;
  final String lateDurationLabel;
  final String checkInDistanceLabel;
  final String checkOutDistanceLabel;
  final bool isLate;
  final bool isLeave;
  final bool hasOvertime;
  final String? overtimeRangeLabel;
  final String? overtimeDurationLabel;
  final String? overtimeStatusLabel;

  AttendanceRecord copyWith({
    String? title,
    String? subtitle,
    String? modeDetailLabel,
    String? checkInLabel,
    String? checkOutLabel,
    String? durationLabel,
    double? progress,
    bool? hasOvertime,
    String? overtimeRangeLabel,
    String? overtimeDurationLabel,
    String? overtimeStatusLabel,
  }) {
    return AttendanceRecord(
      id: id,
      dayNumber: dayNumber,
      dayShort: dayShort,
      fullDateLabel: fullDateLabel,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      modeDetailLabel: modeDetailLabel ?? this.modeDetailLabel,
      statusLabel: statusLabel,
      tone: tone,
      checkInLabel: checkInLabel ?? this.checkInLabel,
      checkOutLabel: checkOutLabel ?? this.checkOutLabel,
      durationLabel: durationLabel ?? this.durationLabel,
      progress: progress ?? this.progress,
      scheduleLabel: scheduleLabel,
      lateDurationLabel: lateDurationLabel,
      checkInDistanceLabel: checkInDistanceLabel,
      checkOutDistanceLabel: checkOutDistanceLabel,
      isLate: isLate,
      isLeave: isLeave,
      hasOvertime: hasOvertime ?? this.hasOvertime,
      overtimeRangeLabel: overtimeRangeLabel ?? this.overtimeRangeLabel,
      overtimeDurationLabel:
          overtimeDurationLabel ?? this.overtimeDurationLabel,
      overtimeStatusLabel: overtimeStatusLabel ?? this.overtimeStatusLabel,
    );
  }
}

/// Dummy cut-off period dataset for `07 Riwayat`.
class AttendancePeriodData {
  const AttendancePeriodData({
    required this.label,
    required this.rangeSubtitle,
    required this.presentSummary,
    required this.lateSummary,
    required this.overtimeSummary,
    required this.records,
  });

  final String label;
  final String rangeSubtitle;
  final String presentSummary;
  final String lateSummary;
  final String overtimeSummary;
  final List<AttendanceRecord> records;

  AttendancePeriodData copyWith({
    String? presentSummary,
    String? lateSummary,
    String? overtimeSummary,
    List<AttendanceRecord>? records,
  }) {
    return AttendancePeriodData(
      label: label,
      rangeSubtitle: rangeSubtitle,
      presentSummary: presentSummary ?? this.presentSummary,
      lateSummary: lateSummary ?? this.lateSummary,
      overtimeSummary: overtimeSummary ?? this.overtimeSummary,
      records: records ?? this.records,
    );
  }
}

class TeamMemberItem {
  const TeamMemberItem({
    required this.initials,
    required this.name,
    required this.username,
    required this.role,
    required this.subtitle,
    required this.statusLabel,
    required this.tone,
    required this.workModeLabel,
    required this.remainingLeaveDays,
  });

  final String initials;
  final String name;
  final String username;
  final String role;
  final String subtitle;
  final String statusLabel;
  final BadgeTone tone;
  final String workModeLabel;
  final int remainingLeaveDays;
}

enum TeamDirectoryState {
  hadir,
  belumAbsen,
  izin,
}

class TeamDirectoryMember {
  const TeamDirectoryMember({
    required this.id,
    required this.name,
    required this.username,
    required this.statusText,
    required this.state,
  });

  final String id;
  final String name;
  final String username;
  final String statusText;
  final TeamDirectoryState state;

  String get subtitle => '$username, $statusText';
}

class ApprovalQueueItem {
  const ApprovalQueueItem({
    required this.id,
    required this.employeeInitials,
    required this.employeeName,
    required this.shortEmployeeLabel,
    required this.title,
    required this.cardTitle,
    required this.detailTitle,
    required this.subtitle,
    required this.stageSubtitle,
    required this.reason,
    required this.dateLabel,
    required this.requestedBy,
    required this.category,
    required this.icon,
    required this.statusLabel,
    required this.tone,
    this.overtimeRangeLabel,
    this.isPending = true,
    this.decidedAtLabel,
    this.forwardingLabel,
    this.forwardingHighlight = false,
    this.approvalSteps = const [],
  });

  final String id;
  final String employeeInitials;
  final String employeeName;
  final String shortEmployeeLabel;
  final String title;
  final String cardTitle;
  final String detailTitle;
  final String subtitle;
  final String stageSubtitle;
  final String reason;
  final String dateLabel;
  final String requestedBy;
  final SubmissionCategory category;
  final HadirkuIconType icon;
  final String statusLabel;
  final BadgeTone tone;
  final String? overtimeRangeLabel;
  final bool isPending;
  final String? decidedAtLabel;
  final String? forwardingLabel;
  final bool forwardingHighlight;
  final List<ApprovalStep> approvalSteps;

  ApprovalQueueItem decide({
    required bool approved,
    String? note,
  }) {
    final trimmedNote = note?.trim() ?? '';
    return ApprovalQueueItem(
      id: id,
      employeeInitials: employeeInitials,
      employeeName: employeeName,
      shortEmployeeLabel: shortEmployeeLabel,
      title: title,
      cardTitle: cardTitle,
      detailTitle: detailTitle,
      subtitle: subtitle,
      stageSubtitle: stageSubtitle,
      reason: trimmedNote.isNotEmpty && !approved
          ? 'Catatan: $trimmedNote'
          : reason,
      dateLabel: dateLabel,
      requestedBy: requestedBy,
      category: category,
      icon: icon,
      statusLabel: approved ? 'Disetujui' : 'Ditolak',
      tone: approved ? BadgeTone.approved : BadgeTone.error,
      overtimeRangeLabel: overtimeRangeLabel,
      isPending: false,
      decidedAtLabel: 'Baru saja diputuskan',
      forwardingLabel:
          approved ? 'Diteruskan ke tahap persetujuan berikutnya' : null,
      forwardingHighlight: approved,
      approvalSteps: approvalSteps,
    );
  }
}

class MonthlyRecap {
  const MonthlyRecap({
    required this.periodLabel,
    required this.presentDays,
    required this.lateCount,
    required this.leaveCount,
    required this.overtimeLabel,
  });

  final String periodLabel;
  final int presentDays;
  final int lateCount;
  final int leaveCount;
  final String overtimeLabel;

  MonthlyRecap copyWith({
    int? presentDays,
    int? lateCount,
    int? leaveCount,
    String? overtimeLabel,
  }) {
    return MonthlyRecap(
      periodLabel: periodLabel,
      presentDays: presentDays ?? this.presentDays,
      lateCount: lateCount ?? this.lateCount,
      leaveCount: leaveCount ?? this.leaveCount,
      overtimeLabel: overtimeLabel ?? this.overtimeLabel,
    );
  }
}

/// Application state for Hadirku mobile, initialized empty until populated by API.
class DashboardState {
  const DashboardState({
    required this.preset,
    required this.dateLabel,
    required this.employeeName,
    required this.employeeUsername,
    required this.employeeRole,
    required this.employeeInitials,
    required this.managerName,
    required this.officeName,
    required this.distanceMeters,
    required this.workScheduleLabel,
    required this.workScheduleShort,
    required this.wfhAllowed,
    required this.workMode,
    required this.currentTimeLabel,
    required this.checkInTimeLabel,
    required this.checkOutTimeLabel,
    required this.workDurationLabel,
    required this.workProgress,
    required this.earliestCheckOutLabel,
    required this.isLate,
    required this.lateNote,
    required this.overtimeApprovedToday,
    required this.overtimeStarted,
    required this.overtimeElapsedLabel,
    required this.overtimeStartLabel,
    required this.remainingLeaveDays,
    required this.totalLeaveDays,
    required this.hasProfilePhoto,
    this.profilePhotoBytes,
    required this.deviceName,
    required this.deviceOs,
    required this.deviceRegisteredAt,
    required this.submissions,
    required this.attendancePeriods,
    required this.monthlyRecap,
    required this.teamMembers,
    required this.teamDirectory,
    required this.pendingApprovals,
    required this.decidedApprovals,
    required this.totalPendingApprovalsCount,
    required this.totalDecidedApprovalsCount,
  });

  final DashboardPreset preset;
  final String dateLabel;
  final String employeeName;
  final String employeeUsername;
  final String employeeRole;
  final String employeeInitials;
  final String managerName;
  final String officeName;
  final int distanceMeters;
  final String workScheduleLabel;
  final String workScheduleShort;
  final bool wfhAllowed;
  final WorkMode workMode;
  final String currentTimeLabel;
  final String? checkInTimeLabel;
  final String? checkOutTimeLabel;
  final String workDurationLabel;
  final double workProgress;
  final String earliestCheckOutLabel;
  final bool isLate;
  final String lateNote;
  final bool overtimeApprovedToday;
  final bool overtimeStarted;
  final String overtimeElapsedLabel;
  final String overtimeStartLabel;
  final int remainingLeaveDays;
  final int totalLeaveDays;
  final bool hasProfilePhoto;
  final Uint8List? profilePhotoBytes;
  final String deviceName;
  final String deviceOs;
  final String deviceRegisteredAt;
  final List<SubmissionItem> submissions;
  final List<AttendancePeriodData> attendancePeriods;
  final MonthlyRecap monthlyRecap;
  final List<TeamMemberItem> teamMembers;
  final List<TeamDirectoryMember> teamDirectory;
  final List<ApprovalQueueItem> pendingApprovals;
  final List<ApprovalQueueItem> decidedApprovals;
  final int totalPendingApprovalsCount;
  final int totalDecidedApprovalsCount;

  bool get isManager => preset == DashboardPreset.atasanTim;
  bool get hasCheckedIn => checkInTimeLabel != null;
  bool get hasCheckedOut => checkOutTimeLabel != null;

  List<AttendanceRecord> get attendanceHistory =>
      attendancePeriods.isEmpty ? const [] : attendancePeriods.first.records;

  List<SubmissionItem> get recentSubmissions => submissions.take(2).toList();

  DashboardState copyWith({
    DashboardPreset? preset,
    bool? wfhAllowed,
    WorkMode? workMode,
    String? currentTimeLabel,
    String? Function()? checkInTimeLabel,
    String? Function()? checkOutTimeLabel,
    String? workDurationLabel,
    double? workProgress,
    bool? overtimeStarted,
    int? remainingLeaveDays,
    bool? hasProfilePhoto,
    Uint8List? Function()? profilePhotoBytes,
    List<SubmissionItem>? submissions,
    List<AttendancePeriodData>? attendancePeriods,
    MonthlyRecap? monthlyRecap,
    List<ApprovalQueueItem>? pendingApprovals,
    List<ApprovalQueueItem>? decidedApprovals,
    int? totalPendingApprovalsCount,
    int? totalDecidedApprovalsCount,
  }) {
    return DashboardState(
      preset: preset ?? this.preset,
      dateLabel: dateLabel,
      employeeName: employeeName,
      employeeUsername: employeeUsername,
      employeeRole: employeeRole,
      employeeInitials: employeeInitials,
      managerName: managerName,
      officeName: officeName,
      distanceMeters: distanceMeters,
      workScheduleLabel: workScheduleLabel,
      workScheduleShort: workScheduleShort,
      wfhAllowed: wfhAllowed ?? this.wfhAllowed,
      workMode: workMode ?? this.workMode,
      currentTimeLabel: currentTimeLabel ?? this.currentTimeLabel,
      checkInTimeLabel: checkInTimeLabel != null
          ? checkInTimeLabel()
          : this.checkInTimeLabel,
      checkOutTimeLabel: checkOutTimeLabel != null
          ? checkOutTimeLabel()
          : this.checkOutTimeLabel,
      workDurationLabel: workDurationLabel ?? this.workDurationLabel,
      workProgress: workProgress ?? this.workProgress,
      earliestCheckOutLabel: earliestCheckOutLabel,
      isLate: isLate,
      lateNote: lateNote,
      overtimeApprovedToday: overtimeApprovedToday,
      overtimeStarted: overtimeStarted ?? this.overtimeStarted,
      overtimeElapsedLabel: overtimeElapsedLabel,
      overtimeStartLabel: overtimeStartLabel,
      remainingLeaveDays: remainingLeaveDays ?? this.remainingLeaveDays,
      totalLeaveDays: totalLeaveDays,
      hasProfilePhoto: hasProfilePhoto ?? this.hasProfilePhoto,
      profilePhotoBytes: profilePhotoBytes != null
          ? profilePhotoBytes()
          : this.profilePhotoBytes,
      deviceName: deviceName,
      deviceOs: deviceOs,
      deviceRegisteredAt: deviceRegisteredAt,
      submissions: submissions ?? this.submissions,
      attendancePeriods: attendancePeriods ?? this.attendancePeriods,
      monthlyRecap: monthlyRecap ?? this.monthlyRecap,
      teamMembers: teamMembers,
      teamDirectory: teamDirectory,
      pendingApprovals: pendingApprovals ?? this.pendingApprovals,
      decidedApprovals: decidedApprovals ?? this.decidedApprovals,
      totalPendingApprovalsCount:
          totalPendingApprovalsCount ?? this.totalPendingApprovalsCount,
      totalDecidedApprovalsCount:
          totalDecidedApprovalsCount ?? this.totalDecidedApprovalsCount,
    );
  }


  static const _dayNames = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static String formatIndonesianDate(DateTime dt) {
    final dayName = _dayNames[(dt.weekday - 1).clamp(0, 6)];
    final monthName = _monthNames[(dt.month - 1).clamp(0, 11)];
    return '$dayName, ${dt.day} $monthName ${dt.year}';
  }

  static String formatMonthYear(DateTime dt) {
    final monthName = _monthNames[(dt.month - 1).clamp(0, 11)];
    return '$monthName ${dt.year}';
  }

  static String formatTime(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// Creates an empty initial state with no dummy records, ready for API data.
  factory DashboardState.empty({
    DashboardPreset preset = DashboardPreset.karyawanBelumAbsen,
    DateTime? now,
  }) {
    final dt = now ?? DateTime.now();
    final isManager = preset == DashboardPreset.atasanTim;
    return DashboardState(
      preset: preset,
      dateLabel: formatIndonesianDate(dt),
      employeeName: '',
      employeeUsername: '',
      employeeRole: isManager ? 'Atasan' : 'Karyawan',
      employeeInitials: '--',
      managerName: '-',
      officeName: '-',
      distanceMeters: 0,
      workScheduleLabel: 'Jam kerja belum diatur',
      workScheduleShort: '-',
      wfhAllowed: false,
      workMode: WorkMode.wfo,
      currentTimeLabel: formatTime(dt),
      checkInTimeLabel: null,
      checkOutTimeLabel: null,
      workDurationLabel: '0:00',
      workProgress: 0.0,
      earliestCheckOutLabel: '',
      isLate: false,
      lateNote: '',
      overtimeApprovedToday: false,
      overtimeStarted: false,
      overtimeElapsedLabel: '00:00',
      overtimeStartLabel: '--:--',
      remainingLeaveDays: 0,
      totalLeaveDays: 0,
      hasProfilePhoto: false,
      deviceName: '-',
      deviceOs: '-',
      deviceRegisteredAt: '-',
      submissions: const [],
      attendancePeriods: const [],
      monthlyRecap: MonthlyRecap(
        periodLabel: '${formatMonthYear(dt)}, sampai hari ini',
        presentDays: 0,
        lateCount: 0,
        leaveCount: 0,
        overtimeLabel: '0 jam',
      ),
      teamMembers: const [],
      teamDirectory: const [],
      pendingApprovals: const [],
      decidedApprovals: const [],
      totalPendingApprovalsCount: 0,
      totalDecidedApprovalsCount: 0,
    );
  }

  /// Factory returning an empty state for the requested role/preset (no dummy data).
  factory DashboardState.fromPreset(DashboardPreset preset) {
    return DashboardState.empty(preset: preset);
  }
}
