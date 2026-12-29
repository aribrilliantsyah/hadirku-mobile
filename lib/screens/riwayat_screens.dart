import 'package:flutter/material.dart';
import '../models/dashboard_models.dart';
import '../theme/hadirku_theme.dart';
import '../widgets/hadirku_components.dart';
import '../widgets/lucide_icons.dart';

enum _RiwayatFilter {
  semua,
  terlambat,
  izin,
  lembur,
}

/// `07 Riwayat` screen in design/hadirku-mobile.figcraft.
class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({
    super.key,
    required this.periods,
  });

  final List<AttendancePeriodData> periods;

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  int _periodIndex = 0;
  _RiwayatFilter _filter = _RiwayatFilter.semua;

  AttendancePeriodData? get _activePeriod => widget.periods.isEmpty
      ? null
      : widget.periods[_periodIndex.clamp(0, widget.periods.length - 1)];

  List<AttendanceRecord> get _filteredRecords {
    final period = _activePeriod;
    if (period == null) return const [];
    return period.records.where((record) {
      return switch (_filter) {
        _RiwayatFilter.semua => true,
        _RiwayatFilter.terlambat => record.isLate,
        _RiwayatFilter.izin => record.isLeave,
        _RiwayatFilter.lembur => record.hasOvertime,
      };
    }).toList();
  }

  Future<void> _selectPeriod() async {
    if (widget.periods.isEmpty) return;
    final chosen = await showHadirkuPickerSheet<int>(
      context: context,
      title: 'Pilih periode cut-off',
      subtitle: 'Menampilkan catatan presensi per periode bulanan',
      selectedValue: _periodIndex,
      options: [
        for (var i = 0; i < widget.periods.length; i++)
          HadirkuPickerOption<int>(
            value: i,
            label: widget.periods[i].label,
            subtitle: widget.periods[i].rangeSubtitle,
            icon: HadirkuIconType.calendar,
            badgeLabel: i == 0 ? 'Aktif' : null,
          ),
      ],
    );
    if (chosen != null && mounted) {
      setState(() {
        _periodIndex = chosen;
        _filter = _RiwayatFilter.semua;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final period = _activePeriod;
    final records = period?.records ?? const <AttendanceRecord>[];
    final lateCount = records.where((r) => r.isLate).length;
    final leaveCount = records.where((r) => r.isLeave).length;
    final overtimeCount = records.where((r) => r.hasOvertime).length;
    final items = _filteredRecords;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HadirkuMetrics.screenHorizontal,
        HadirkuMetrics.screenTop,
        HadirkuMetrics.screenHorizontal,
        HadirkuMetrics.screenBottom,
      ),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Riwayat',
                style: TextStyle(
                  fontSize: 22,
                  height: 26 / 22,
                  fontWeight: FontWeight.w700,
                  color: HadirkuColors.ink,
                ),
              ),
            ),
            if (period != null)
              Material(
                color: HadirkuColors.white,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: _selectPeriod,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: HadirkuColors.line, width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          period.label,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 17 / 14,
                            fontWeight: FontWeight.w600,
                            color: HadirkuColors.ink,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const HadirkuIcon(
                          HadirkuIconType.chevronDown,
                          color: HadirkuColors.muted,
                          size: 14,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          period?.rangeSubtitle ?? 'Periode presensi belum tersedia',
          style: const TextStyle(
            fontSize: 12,
            height: 14 / 12,
            fontWeight: FontWeight.w400,
            color: HadirkuColors.muted,
          ),
        ),
        const SizedBox(height: 16),
        HadirkuCard(
          child: Row(
            children: [
              Expanded(
                child: _SummaryCol(
                  label: 'Hadir',
                  value: period?.presentSummary ?? '0 hari',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryCol(
                  label: 'Terlambat',
                  value: period?.lateSummary ?? '0 kali',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryCol(
                  label: 'Lembur',
                  value: period?.overtimeSummary ?? '0 jam',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              HadirkuFilterChip(
                label: 'Semua',
                selected: _filter == _RiwayatFilter.semua,
                horizontalPadding: 10,
                onTap: () => setState(() => _filter = _RiwayatFilter.semua),
              ),
              const SizedBox(width: 6),
              HadirkuFilterChip(
                label: 'Terlambat',
                count: lateCount,
                selected: _filter == _RiwayatFilter.terlambat,
                horizontalPadding: 10,
                onTap: () => setState(() => _filter = _RiwayatFilter.terlambat),
              ),
              const SizedBox(width: 6),
              HadirkuFilterChip(
                label: 'Izin',
                count: leaveCount,
                selected: _filter == _RiwayatFilter.izin,
                horizontalPadding: 10,
                onTap: () => setState(() => _filter = _RiwayatFilter.izin),
              ),
              const SizedBox(width: 6),
              HadirkuFilterChip(
                label: 'Lembur',
                count: overtimeCount,
                selected: _filter == _RiwayatFilter.lembur,
                horizontalPadding: 10,
                onTap: () => setState(() => _filter = _RiwayatFilter.lembur),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        HadirkuCard(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: items.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    records.isEmpty
                        ? 'Belum ada data riwayat presensi.'
                        : 'Tidak ada data presensi pada saringan ini.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: HadirkuColors.muted,
                    ),
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      HadirkuCardRow(
                        showTopBorder: false,
                        showBottomBorder: i < items.length - 1,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  DetailPresensiScreen(record: items[i]),
                            ),
                          );
                        },
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 28,
                              child: Column(
                                children: [
                                  Text(
                                    items[i].dayNumber,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      height: 22 / 18,
                                      fontWeight: FontWeight.w700,
                                      color: HadirkuColors.ink,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    items[i].dayShort,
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
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    items[i].title,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      height: 17 / 14,
                                      fontWeight: FontWeight.w600,
                                      color: HadirkuColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    items[i].subtitle,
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
                            HadirkuBadge(
                              label: items[i].statusLabel,
                              tone: items[i].tone,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _SummaryCol extends StatelessWidget {
  const _SummaryCol({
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
            fontSize: 18,
            height: 22 / 18,
            fontWeight: FontWeight.w700,
            color: HadirkuColors.ink,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// `07a Detail presensi` screen in design/hadirku-mobile.figcraft.
class DetailPresensiScreen extends StatelessWidget {
  const DetailPresensiScreen({
    super.key,
    required this.record,
  });

  final AttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HadirkuColors.mist,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            HadirkuMetrics.screenHorizontal,
            HadirkuMetrics.screenTop,
            HadirkuMetrics.screenHorizontal,
            HadirkuMetrics.screenBottom,
          ),
          children: [
            HadirkuSubHeader(
              title: 'Detail presensi',
              trailing: HadirkuBadge(
                label: record.statusLabel,
                tone: record.tone,
              ),
            ),
            const SizedBox(height: 16),
            HadirkuCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.fullDateLabel,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 19 / 16,
                      fontWeight: FontWeight.w700,
                      color: HadirkuColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    record.modeDetailLabel,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 16 / 13,
                      fontWeight: FontWeight.w400,
                      color: HadirkuColors.muted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _DetailMetric(
                          label: 'Masuk',
                          value: record.checkInLabel,
                          color: HadirkuColors.ink,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _DetailMetric(
                          label: 'Pulang',
                          value: record.checkOutLabel,
                          color: HadirkuColors.ink,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _DetailMetric(
                          label: 'Durasi kerja',
                          value: record.durationLabel,
                          color: HadirkuColors.blue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  WorkHoursBar(progress: record.progress, showMarker: false),
                ],
              ),
            ),
            const SizedBox(height: 16),
            HadirkuKvCard(
              header: const Text(
                'Rincian catatan',
                style: TextStyle(
                  fontSize: 14,
                  height: 17 / 14,
                  fontWeight: FontWeight.w600,
                  color: HadirkuColors.ink,
                ),
              ),
              entries: [
                HadirkuKvEntry(
                  label: 'Jadwal kerja',
                  value: record.scheduleLabel,
                ),
                HadirkuKvEntry(
                  label: 'Keterlambatan',
                  value: record.lateDurationLabel,
                  valueColor:
                      record.isLate ? HadirkuColors.late : HadirkuColors.ink,
                ),
                HadirkuKvEntry(
                  label: 'Jarak saat masuk',
                  value: record.checkInDistanceLabel,
                ),
                HadirkuKvEntry(
                  label: 'Jarak saat pulang',
                  value: record.checkOutDistanceLabel,
                ),
              ],
            ),
            if (record.overtimeRangeLabel != null) ...[
              const SizedBox(height: 16),
              HadirkuKvCard(
                header: Row(
                  children: [
                    const HadirkuIcon(
                      HadirkuIconType.timer,
                      color: HadirkuColors.ink,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Lembur tercatat',
                        style: TextStyle(
                          fontSize: 14,
                          height: 17 / 14,
                          fontWeight: FontWeight.w600,
                          color: HadirkuColors.ink,
                        ),
                      ),
                    ),
                    HadirkuBadge(
                      label: record.overtimeStatusLabel ?? 'Disetujui',
                      tone: BadgeTone.approved,
                    ),
                  ],
                ),
                entries: [
                  HadirkuKvEntry(
                    label: 'Waktu lembur',
                    value: record.overtimeRangeLabel!,
                  ),
                  HadirkuKvEntry(
                    label: 'Total durasi',
                    value: record.overtimeDurationLabel ?? '-',
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'Data presensi direkam berdasarkan waktu server dan tidak dapat diubah secara mandiri. Hubungi HRD bila terdapat kendala.',
              style: TextStyle(
                fontSize: 12,
                height: 15 / 12,
                fontWeight: FontWeight.w400,
                color: HadirkuColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailMetric extends StatelessWidget {
  const _DetailMetric({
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
            fontSize: 22,
            height: 26 / 22,
            fontWeight: FontWeight.w700,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
