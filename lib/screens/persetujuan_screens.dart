import 'dart:async';
import 'package:flutter/material.dart';
import '../models/dashboard_models.dart';
import '../theme/hadirku_theme.dart';
import '../widgets/hadirku_components.dart';
import '../widgets/lucide_icons.dart';

enum _PendingFilter { semua, izin, lembur }

enum _DecidedFilter { semua, disetujui, ditolak }

/// `14 Persetujuan` and `14a Persetujuan, sudah diputuskan` in design/hadirku-mobile.figcraft.
class PersetujuanScreen extends StatefulWidget {
  const PersetujuanScreen({
    super.key,
    required this.pendingApprovals,
    required this.decidedApprovals,
    required this.totalPendingCount,
    required this.totalDecidedCount,
    required this.onDecide,
  });

  final List<ApprovalQueueItem> pendingApprovals;
  final List<ApprovalQueueItem> decidedApprovals;
  final int totalPendingCount;
  final int totalDecidedCount;
  final void Function(ApprovalQueueItem item, bool approved, String? note)
      onDecide;

  @override
  State<PersetujuanScreen> createState() => _PersetujuanScreenState();
}

class _PersetujuanScreenState extends State<PersetujuanScreen> {
  static const int _pageSize = 20;

  int _segmentIndex = 0; // 0 = Perlu persetujuan saya, 1 = Sudah diputuskan
  _PendingFilter _pendingFilter = _PendingFilter.semua;
  _DecidedFilter _decidedFilter = _DecidedFilter.semua;
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;
  String _query = '';
  int _loadedCount = _pageSize;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 160) {
      _loadMore();
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    setState(() {});
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        _query = value.trim().toLowerCase();
        _loadedCount = _pageSize;
      });
    });
  }

  List<ApprovalQueueItem> get _filteredItems {
    if (_segmentIndex == 0) {
      return widget.pendingApprovals.where((item) {
        final matchFilter = switch (_pendingFilter) {
          _PendingFilter.semua => true,
          _PendingFilter.izin => item.category == SubmissionCategory.izin,
          _PendingFilter.lembur => item.category == SubmissionCategory.lembur,
        };
        if (!matchFilter) return false;
        if (_query.isEmpty) return true;
        return item.employeeName.toLowerCase().contains(_query) ||
            item.cardTitle.toLowerCase().contains(_query) ||
            item.reason.toLowerCase().contains(_query);
      }).toList();
    }

    return widget.decidedApprovals.where((item) {
      final matchFilter = switch (_decidedFilter) {
        _DecidedFilter.semua => true,
        _DecidedFilter.disetujui => item.statusLabel == 'Disetujui',
        _DecidedFilter.ditolak => item.statusLabel == 'Ditolak',
      };
      if (!matchFilter) return false;
      if (_query.isEmpty) return true;
      return item.employeeName.toLowerCase().contains(_query) ||
          item.cardTitle.toLowerCase().contains(_query) ||
          item.reason.toLowerCase().contains(_query);
    }).toList();
  }

  void _loadMore() {
    final total = _filteredItems.length;
    if (_loadedCount >= total) return;
    setState(() {
      _loadedCount = (_loadedCount + _pageSize).clamp(0, total);
    });
  }

  void _openDetail(ApprovalQueueItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailPersetujuanScreen(
          item: item,
          onDecide: (approved, note) => widget.onDecide(item, approved, note),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPendingTab = _segmentIndex == 0;
    final filtered = _filteredItems;
    final visibleCount = _loadedCount.clamp(0, filtered.length);
    final visible = filtered.take(visibleCount).toList();
    final hasMore = visibleCount < filtered.length;

    final pendingLemburCount = widget.pendingApprovals
        .where((a) => a.category == SubmissionCategory.lembur)
        .length;
    final pendingIzinCount =
        (widget.totalPendingCount - pendingLemburCount).clamp(0, 9999);

    final decidedApprovedCount = widget.decidedApprovals
        .where((a) => a.statusLabel == 'Disetujui')
        .length;
    final decidedRejectedCount = widget.decidedApprovals
        .where((a) => a.statusLabel == 'Ditolak')
        .length;

    return ListView(
      controller: _scrollController,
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
                'Persetujuan',
                style: TextStyle(
                  fontSize: 22,
                  height: 26 / 22,
                  fontWeight: FontWeight.w700,
                  color: HadirkuColors.ink,
                ),
              ),
            ),
            Text(
              isPendingTab
                  ? '${widget.totalPendingCount} menunggu'
                  : '${widget.totalDecidedCount} bulan ini',
              style: TextStyle(
                fontSize: 14,
                height: 17 / 14,
                fontWeight: FontWeight.w600,
                color: isPendingTab ? HadirkuColors.late : HadirkuColors.muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        HadirkuSegmentedControl(
          leftLabel: 'Perlu persetujuan saya',
          rightLabel: 'Sudah diputuskan',
          selectedIndex: _segmentIndex,
          onChanged: (idx) => setState(() {
            _segmentIndex = idx;
            _loadedCount = _pageSize;
          }),
        ),
        const SizedBox(height: 14),
        HadirkuSearchField(
          controller: _searchController,
          hintText: 'Cari nama, alasan, atau jenis izin',
          onChanged: _onSearchChanged,
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: isPendingTab
                ? [
                    HadirkuFilterChip(
                      label: 'Semua',
                      count: widget.totalPendingCount,
                      selected: _pendingFilter == _PendingFilter.semua,
                      onTap: () => setState(() {
                        _pendingFilter = _PendingFilter.semua;
                        _loadedCount = _pageSize;
                      }),
                    ),
                    const SizedBox(width: 6),
                    HadirkuFilterChip(
                      label: 'Izin',
                      count: pendingIzinCount,
                      selected: _pendingFilter == _PendingFilter.izin,
                      onTap: () => setState(() {
                        _pendingFilter = _PendingFilter.izin;
                        _loadedCount = _pageSize;
                      }),
                    ),
                    const SizedBox(width: 6),
                    HadirkuFilterChip(
                      label: 'Lembur',
                      count: pendingLemburCount,
                      selected: _pendingFilter == _PendingFilter.lembur,
                      onTap: () => setState(() {
                        _pendingFilter = _PendingFilter.lembur;
                        _loadedCount = _pageSize;
                      }),
                    ),
                  ]
                : [
                    HadirkuFilterChip(
                      label: 'Semua',
                      count: widget.totalDecidedCount,
                      selected: _decidedFilter == _DecidedFilter.semua,
                      onTap: () => setState(() {
                        _decidedFilter = _DecidedFilter.semua;
                        _loadedCount = _pageSize;
                      }),
                    ),
                    const SizedBox(width: 6),
                    HadirkuFilterChip(
                      label: 'Disetujui',
                      count: decidedApprovedCount,
                      selected: _decidedFilter == _DecidedFilter.disetujui,
                      onTap: () => setState(() {
                        _decidedFilter = _DecidedFilter.disetujui;
                        _loadedCount = _pageSize;
                      }),
                    ),
                    const SizedBox(width: 6),
                    HadirkuFilterChip(
                      label: 'Ditolak',
                      count: decidedRejectedCount,
                      selected: _decidedFilter == _DecidedFilter.ditolak,
                      onTap: () => setState(() {
                        _decidedFilter = _DecidedFilter.ditolak;
                        _loadedCount = _pageSize;
                      }),
                    ),
                  ],
          ),
        ),
        const SizedBox(height: 16),
        if (visible.isEmpty)
          HadirkuCard(
            child: Text(
              isPendingTab
                  ? 'Belum ada pengajuan yang menunggu persetujuan.'
                  : 'Belum ada pengajuan yang sudah diputuskan.',
              style: const TextStyle(fontSize: 13, color: HadirkuColors.muted),
            ),
          )
        else
          for (final item in visible) ...[
            if (isPendingTab)
              _PendingApprovalCard(
                item: item,
                onTap: () => _openDetail(item),
                onReject: () => widget.onDecide(item, false, null),
                onApprove: () => widget.onDecide(item, true, null),
              )
            else
              _DecidedApprovalCard(
                item: item,
                onTap: () => _openDetail(item),
              ),
            const SizedBox(height: 14),
          ],
        HadirkuLoadMoreFooter(
          label: 'Memuat 20 berikutnya…',
          hasMore: hasMore,
          onTap: _loadMore,
        ),
        if (isPendingTab) ...[
          const SizedBox(height: 8),
          const Text(
            'Setelah Anda setujui, pengajuan diteruskan ke tahap persetujuan berikutnya.',
            style: TextStyle(
              fontSize: 12,
              height: 14 / 12,
              fontWeight: FontWeight.w400,
              color: HadirkuColors.muted,
            ),
          ),
        ],
      ],
    );
  }
}

class _PendingApprovalCard extends StatelessWidget {
  const _PendingApprovalCard({
    required this.item,
    required this.onTap,
    required this.onReject,
    required this.onApprove,
  });

  final ApprovalQueueItem item;
  final VoidCallback onTap;
  final VoidCallback onReject;
  final VoidCallback onApprove;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: HadirkuColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: HadirkuColors.line, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  HadirkuAvatar(
                    initials: item.employeeInitials,
                    size: 28,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.employeeName,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 17 / 14,
                            fontWeight: FontWeight.w600,
                            color: HadirkuColors.ink,
                          ),
                        ),
                        Text(
                          item.stageSubtitle,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 14 / 12,
                            fontWeight: FontWeight.w400,
                            color: HadirkuColors.late,
                          ),
                        ),
                      ],
                    ),
                  ),
                  HadirkuIcon(
                    item.icon,
                    color: HadirkuColors.neutralText,
                    size: 20,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                item.cardTitle,
                style: const TextStyle(
                  fontSize: 18,
                  height: 22 / 18,
                  fontWeight: FontWeight.w700,
                  color: HadirkuColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.reason,
                style: const TextStyle(
                  fontSize: 14,
                  height: 17 / 14,
                  fontWeight: FontWeight.w400,
                  color: HadirkuColors.muted,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: HadirkuButton(
                      label: 'Tolak',
                      kind: HadirkuButtonKind.danger,
                      onPressed: onReject,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: HadirkuButton(
                      label: 'Setujui',
                      kind: HadirkuButtonKind.primary,
                      onPressed: onApprove,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DecidedApprovalCard extends StatelessWidget {
  const _DecidedApprovalCard({
    required this.item,
    required this.onTap,
  });

  final ApprovalQueueItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: HadirkuColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: HadirkuColors.line, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  HadirkuAvatar(
                    initials: item.employeeInitials,
                    size: 28,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.employeeName,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 17 / 14,
                            fontWeight: FontWeight.w600,
                            color: HadirkuColors.ink,
                          ),
                        ),
                        Text(
                          item.decidedAtLabel ?? item.stageSubtitle,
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
                  const SizedBox(width: 8),
                  HadirkuBadge(label: item.statusLabel, tone: item.tone),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                item.cardTitle,
                style: const TextStyle(
                  fontSize: 16,
                  height: 19 / 16,
                  fontWeight: FontWeight.w700,
                  color: HadirkuColors.ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                item.reason,
                style: const TextStyle(
                  fontSize: 13,
                  height: 16 / 13,
                  fontWeight: FontWeight.w400,
                  color: HadirkuColors.muted,
                ),
              ),
              if (item.forwardingLabel != null) ...[
                const SizedBox(height: 3),
                Text(
                  item.forwardingLabel!,
                  style: TextStyle(
                    fontSize: 12,
                    height: 14 / 12,
                    fontWeight: item.forwardingHighlight
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: item.forwardingHighlight
                        ? HadirkuColors.blueInk
                        : HadirkuColors.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// `15 Detail persetujuan` screen in design/hadirku-mobile.figcraft.
class DetailPersetujuanScreen extends StatefulWidget {
  const DetailPersetujuanScreen({
    super.key,
    required this.item,
    required this.onDecide,
  });

  final ApprovalQueueItem item;
  final void Function(bool approved, String? note) onDecide;

  @override
  State<DetailPersetujuanScreen> createState() =>
      _DetailPersetujuanScreenState();
}

class _DetailPersetujuanScreenState extends State<DetailPersetujuanScreen> {
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _decide(bool approved) {
    widget.onDecide(approved, _noteController.text.trim());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final entries = <HadirkuKvEntry>[
      HadirkuKvEntry(label: 'Untuk', value: item.employeeName),
      HadirkuKvEntry(label: 'Diajukan oleh', value: item.requestedBy),
      HadirkuKvEntry(label: 'Tanggal', value: item.dateLabel),
      if (item.overtimeRangeLabel != null)
        HadirkuKvEntry(label: 'Jam lembur', value: item.overtimeRangeLabel!),
      HadirkuKvEntry(label: 'Alasan', value: item.reason),
    ];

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
                    title: item.detailTitle,
                    trailing: HadirkuBadge(
                      label: item.statusLabel,
                      tone: item.tone,
                    ),
                  ),
                  const SizedBox(height: 16),
                  HadirkuKvCard(entries: entries),
                  const SizedBox(height: 16),
                  const Text(
                    'Tahap persetujuan',
                    style: TextStyle(
                      fontSize: 14,
                      height: 17 / 14,
                      fontWeight: FontWeight.w600,
                      color: HadirkuColors.neutralText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  HadirkuTimelineStepper(steps: item.approvalSteps),
                  if (item.isPending) ...[
                    const SizedBox(height: 16),
                    HadirkuTextField(
                      label: 'Catatan (opsional)',
                      controller: _noteController,
                      hintText: 'Tulis catatan',
                    ),
                  ],
                ],
              ),
            ),
            if (item.isPending)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  HadirkuMetrics.screenHorizontal,
                  8,
                  HadirkuMetrics.screenHorizontal,
                  HadirkuMetrics.screenBottom,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: HadirkuButton(
                        label: 'Tolak',
                        kind: HadirkuButtonKind.danger,
                        onPressed: () => _decide(false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: HadirkuButton(
                        label: 'Setujui',
                        kind: HadirkuButtonKind.primary,
                        onPressed: () => _decide(true),
                      ),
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
