import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../models/dashboard_models.dart';
import '../theme/hadirku_theme.dart';
import '../widgets/hadirku_components.dart';
import '../widgets/lucide_icons.dart';

enum _PengajuanFilter {
  semua,
  izin,
  lembur,
  menunggu,
}

/// `08 Pengajuan` screen in design/hadirku-mobile.figcraft.
class PengajuanScreen extends StatefulWidget {
  const PengajuanScreen({
    super.key,
    required this.submissions,
    required this.remainingLeaveDays,
    required this.onCreateSubmission,
    required this.onCancelSubmission,
  });

  final List<SubmissionItem> submissions;
  final int remainingLeaveDays;
  final ValueChanged<SubmissionItem> onCreateSubmission;
  final ValueChanged<String> onCancelSubmission;

  @override
  State<PengajuanScreen> createState() => _PengajuanScreenState();
}

class _PengajuanScreenState extends State<PengajuanScreen> {
  static const int _pageSize = 20;

  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;
  String _query = '';
  _PengajuanFilter _filter = _PengajuanFilter.semua;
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

  List<SubmissionItem> get _orderedSubmissions {
    // Show Cuti tahunan, 29 Des first on Pengajuan screen matching FigCraft `08 Pengajuan`.
    final list = List<SubmissionItem>.from(widget.submissions);
    final cutiIdx = list.indexWhere((e) => e.id == 'sub-cuti-29');
    final lemburIdx = list.indexWhere((e) => e.id == 'sub-lembur-19');
    if (cutiIdx == 1 && lemburIdx == 0) {
      final cuti = list.removeAt(1);
      list.insert(0, cuti);
    }
    return list;
  }

  List<SubmissionItem> get _filtered {
    return _orderedSubmissions.where((item) {
      final matchesFilter = switch (_filter) {
        _PengajuanFilter.semua => true,
        _PengajuanFilter.izin => item.category == SubmissionCategory.izin,
        _PengajuanFilter.lembur => item.category == SubmissionCategory.lembur,
        _PengajuanFilter.menunggu => item.isWaiting,
      };
      if (!matchesFilter) return false;
      if (_query.isEmpty) return true;
      return item.title.toLowerCase().contains(_query) ||
          item.subtitle.toLowerCase().contains(_query) ||
          item.reason.toLowerCase().contains(_query);
    }).toList();
  }

  void _loadMore() {
    final total = _filtered.length;
    if (_loadedCount >= total) return;
    setState(() {
      _loadedCount = (_loadedCount + _pageSize).clamp(0, total);
    });
  }

  Future<void> _openCreateLeave() async {
    final created = await Navigator.of(context).push<SubmissionItem>(
      MaterialPageRoute<SubmissionItem>(
        builder: (_) => AjukanIzinScreen(
          remainingLeaveDays: widget.remainingLeaveDays,
        ),
      ),
    );
    if (created != null && mounted) {
      widget.onCreateSubmission(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final waitingCount = widget.submissions.where((s) => s.isWaiting).length;
    final filtered = _filtered;
    final visibleCount = _loadedCount.clamp(0, filtered.length);
    final visible = filtered.take(visibleCount).toList();
    final hasMore = visibleCount < filtered.length;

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
                'Pengajuan',
                style: TextStyle(
                  fontSize: 22,
                  height: 26 / 22,
                  fontWeight: FontWeight.w700,
                  color: HadirkuColors.ink,
                ),
              ),
            ),
            Material(
              color: HadirkuColors.blue,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                onTap: _openCreateLeave,
                borderRadius: BorderRadius.circular(10),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      HadirkuIcon(
                        HadirkuIconType.plus,
                        color: HadirkuColors.white,
                        size: 14,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Ajukan izin',
                        style: TextStyle(
                          fontSize: 14,
                          height: 17 / 14,
                          fontWeight: FontWeight.w600,
                          color: HadirkuColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        HadirkuSearchField(
          controller: _searchController,
          hintText: 'Cari alasan atau jenis izin',
          onChanged: _onSearchChanged,
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              HadirkuFilterChip(
                label: 'Semua',
                selected: _filter == _PengajuanFilter.semua,
                onTap: () => setState(() {
                  _filter = _PengajuanFilter.semua;
                  _loadedCount = _pageSize;
                }),
              ),
              const SizedBox(width: 6),
              HadirkuFilterChip(
                label: 'Izin',
                selected: _filter == _PengajuanFilter.izin,
                onTap: () => setState(() {
                  _filter = _PengajuanFilter.izin;
                  _loadedCount = _pageSize;
                }),
              ),
              const SizedBox(width: 6),
              HadirkuFilterChip(
                label: 'Lembur',
                selected: _filter == _PengajuanFilter.lembur,
                onTap: () => setState(() {
                  _filter = _PengajuanFilter.lembur;
                  _loadedCount = _pageSize;
                }),
              ),
              const SizedBox(width: 6),
              HadirkuFilterChip(
                label: 'Menunggu',
                count: waitingCount,
                selected: _filter == _PengajuanFilter.menunggu,
                onTap: () => setState(() {
                  _filter = _PengajuanFilter.menunggu;
                  _loadedCount = _pageSize;
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        HadirkuCard(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
          child: visible.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    widget.submissions.isEmpty
                        ? 'Belum ada pengajuan.'
                        : 'Tidak ada pengajuan yang cocok dengan pencarian.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: HadirkuColors.muted,
                    ),
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < visible.length; i++)
                      HadirkuCardRow(
                        showTopBorder: false,
                        showBottomBorder: i < visible.length - 1,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => DetailPengajuanScreen(
                                item: visible[i],
                                onCancel: () {
                                  widget.onCancelSubmission(visible[i].id);
                                },
                              ),
                            ),
                          );
                        },
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: HadirkuColors.mist,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: HadirkuIcon(
                                visible[i].icon,
                                color: HadirkuColors.neutralText,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    visible[i].title,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      height: 17 / 14,
                                      fontWeight: FontWeight.w600,
                                      color: HadirkuColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    visible[i].subtitle,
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
                              label: visible[i].statusLabel,
                              tone: visible[i].tone,
                            ),
                          ],
                        ),
                      ),
                    HadirkuLoadMoreFooter(
                      label: 'Memuat pengajuan sebelumnya…',
                      hasMore: hasMore,
                      onTap: _loadMore,
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Lembur diajukan oleh atasan langsung Anda. Gulir ke bawah untuk memuat 20 pengajuan berikutnya.',
          style: TextStyle(
            fontSize: 12,
            height: 14 / 12,
            fontWeight: FontWeight.w400,
            color: HadirkuColors.muted,
          ),
        ),
      ],
    );
  }
}

/// `09 Ajukan izin` screen in design/hadirku-mobile.figcraft.
class AjukanIzinScreen extends StatefulWidget {
  const AjukanIzinScreen({
    super.key,
    required this.remainingLeaveDays,
  });

  final int remainingLeaveDays;

  @override
  State<AjukanIzinScreen> createState() => _AjukanIzinScreenState();
}

class _AjukanIzinScreenState extends State<AjukanIzinScreen> {
  LeaveType _selectedType = LeaveType.cutiTahunan;
  final _dateController = TextEditingController();
  final _reasonController = TextEditingController();
  String? _attachmentName;
  String? _attachmentSizeLabel;

  @override
  void dispose() {
    _dateController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final options = [
      for (var offset = 0; offset < 5; offset++)
        () {
          final date = now.add(Duration(days: offset));
          final formatted = DashboardState.formatIndonesianDate(date);
          return HadirkuPickerOption<String>(
            value: formatted,
            label: formatted,
            subtitle: offset == 0 ? 'Hari ini' : 'H+$offset dari hari ini',
            icon: HadirkuIconType.calendar,
          );
        }(),
    ];
    final chosen = await showHadirkuPickerSheet<String>(
      context: context,
      title: 'Pilih tanggal izin',
      subtitle: 'Pilih tanggal pengajuan izin atau cuti Anda',
      selectedValue: _dateController.text,
      options: options,
    );
    if (chosen != null && mounted) {
      setState(() => _dateController.text = chosen);
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _pickAttachment() async {
    try {
      final picked = await FilePicker.pickFile(
        dialogTitle: 'Pilih foto atau PDF lampiran',
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp', 'pdf'],
      );
      if (picked == null || !mounted) return;
      int? sizeBytes;
      try {
        sizeBytes = await picked.length();
      } catch (_) {
        sizeBytes = null;
      }
      if (!mounted) return;
      setState(() {
        _attachmentName = picked.name;
        _attachmentSizeLabel =
            sizeBytes != null ? _formatFileSize(sizeBytes) : null;
      });
    } catch (_) {
      if (!mounted) return;
      showHadirkuTopNotification(
        context,
        title: 'Gagal membuka berkas',
        subtitle: 'Gagal membuka file media pada perangkat ini.',
        icon: HadirkuIconType.circleExclamation,
        tone: HadirkuNotificationTone.error,
      );
    }
  }

  void _removeAttachment() {
    setState(() {
      _attachmentName = null;
      _attachmentSizeLabel = null;
    });
  }

  void _submit() {
    final dateText = _dateController.text.trim();
    if (dateText.isEmpty) {
      showHadirkuTopNotification(
        context,
        title: 'Tanggal belum dipilih',
        subtitle: 'Pilih tanggal pengajuan izin terlebih dahulu.',
        icon: HadirkuIconType.calendar,
        tone: HadirkuNotificationTone.warning,
      );
      return;
    }

    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      showHadirkuTopNotification(
        context,
        title: 'Alasan belum diisi',
        subtitle: 'Isi alasan pengajuan terlebih dahulu.',
        icon: HadirkuIconType.circleExclamation,
        tone: HadirkuNotificationTone.warning,
      );
      return;
    }

    final shortDate = dateText.contains(',')
        ? dateText.split(',').last.trim()
        : dateText;
    final remainingAfter = _selectedType == LeaveType.cutiTahunan
        ? (widget.remainingLeaveDays - 1).clamp(0, 30)
        : null;
    final now = DateTime.now();

    final created = SubmissionItem(
      id: 'sub-new-${now.millisecondsSinceEpoch}',
      typeTitle: _selectedType.title,
      title: '${_selectedType.title}, $shortDate',
      subtitle: 'Menunggu persetujuan atasan langsung',
      homeSubtitle: 'Diajukan hari ini',
      dateLabel: dateText,
      reason: reason,
      submittedAt: 'Hari ini, ${DashboardState.formatTime(now)}',
      category: SubmissionCategory.izin,
      icon: _attachmentName != null
          ? HadirkuIconType.paperclip
          : _selectedType.icon,
      statusLabel: 'Menunggu',
      tone: BadgeTone.late,
      leaveBalanceAfterLabel:
          remainingAfter != null ? '$remainingAfter hari' : null,
      approvalSteps: const [
        ApprovalStep(
          name: 'Atasan langsung',
          role: 'Tahap 1',
          statusText: 'Menunggu persetujuan',
          state: ApprovalStepState.waiting,
        ),
        ApprovalStep(
          name: 'HRD',
          role: 'Tahap akhir',
          statusText: 'Setelah tahap 1 disetujui',
          state: ApprovalStepState.pending,
        ),
      ],
      canCancel: true,
    );

    Navigator.of(context).pop(created);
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
                  const HadirkuSubHeader(title: 'Ajukan izin'),
                  const SizedBox(height: 16),
                  const Text(
                    'Jenis izin',
                    style: TextStyle(
                      fontSize: 14,
                      height: 17 / 14,
                      fontWeight: FontWeight.w600,
                      color: HadirkuColors.neutralText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  HadirkuCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        for (var i = 0; i < LeaveType.values.length; i++)
                          _LeaveOptionRow(
                            type: LeaveType.values[i],
                            selected: _selectedType == LeaveType.values[i],
                            remainingLeaveDays: widget.remainingLeaveDays,
                            showBottomBorder: i < LeaveType.values.length - 1,
                            onTap: () => setState(
                              () => _selectedType = LeaveType.values[i],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  HadirkuTextField(
                    label: 'Tanggal',
                    controller: _dateController,
                    hintText: 'Pilih tanggal izin',
                    readOnly: true,
                    onTap: _pickDate,
                  ),
                  const SizedBox(height: 16),
                  HadirkuTextField(
                    label: 'Alasan',
                    controller: _reasonController,
                    hintText: 'Tulis alasan singkat',
                  ),
                  const SizedBox(height: 16),
                  HadirkuDashedBox(
                    onTap: _pickAttachment,
                    borderColor: _attachmentName != null
                        ? HadirkuColors.blue
                        : HadirkuColors.line,
                    child: Row(
                      children: [
                        HadirkuIcon(
                          HadirkuIconType.paperclip,
                          color: _attachmentName != null
                              ? HadirkuColors.blue
                              : HadirkuColors.muted,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _attachmentName ?? 'Lampiran (opsional)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 17 / 14,
                                  fontWeight: FontWeight.w600,
                                  color: HadirkuColors.ink,
                                ),
                              ),
                              Text(
                                _attachmentName != null
                                    ? (_attachmentSizeLabel != null
                                        ? '$_attachmentSizeLabel • Ketuk untuk ganti file'
                                        : 'Ketuk untuk ganti file')
                                    : 'Foto atau PDF, misalnya surat dokter',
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
                        if (_attachmentName != null) ...[
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: _removeAttachment,
                            borderRadius: BorderRadius.circular(14),
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: HadirkuIcon(
                                HadirkuIconType.x,
                                color: HadirkuColors.muted,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const HadirkuCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Urutan persetujuan',
                          style: TextStyle(
                            fontSize: 14,
                            height: 17 / 14,
                            fontWeight: FontWeight.w600,
                            color: HadirkuColors.ink,
                          ),
                        ),
                        SizedBox(height: 12),
                        HadirkuApprovalChain(steps: ['Atasan', 'HRD']),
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
                label: 'Kirim pengajuan',
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeaveOptionRow extends StatelessWidget {
  const _LeaveOptionRow({
    required this.type,
    required this.selected,
    required this.remainingLeaveDays,
    required this.showBottomBorder,
    required this.onTap,
  });

  final LeaveType type;
  final bool selected;
  final int remainingLeaveDays;
  final bool showBottomBorder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HadirkuCardRow(
      showTopBorder: false,
      showBottomBorder: showBottomBorder,
      verticalPadding: 10,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: HadirkuColors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? HadirkuColors.blue : HadirkuColors.line,
                width: selected ? 5 : 1.5,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type.title,
                  style: TextStyle(
                    fontSize: selected ? 14 : 15,
                    height: selected ? 17 / 14 : 18 / 15,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: HadirkuColors.ink,
                  ),
                ),
                Text(
                  type.subtitle(remainingLeaveDays),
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
    );
  }
}

/// `10 Detail pengajuan` screen in design/hadirku-mobile.figcraft.
class DetailPengajuanScreen extends StatelessWidget {
  const DetailPengajuanScreen({
    super.key,
    required this.item,
    required this.onCancel,
  });

  final SubmissionItem item;
  final VoidCallback onCancel;

  Future<void> _confirmCancel(BuildContext context) async {
    final confirmed = await showModalBottomSheet<bool>(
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
              const Text(
                'Batalkan pengajuan?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: HadirkuColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${item.title} akan dibatalkan dan tidak lagi diproses oleh atasan maupun HRD.',
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: HadirkuColors.muted,
                ),
              ),
              const SizedBox(height: 20),
              HadirkuButton(
                label: 'Ya, batalkan pengajuan',
                kind: HadirkuButtonKind.danger,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed == true && context.mounted) {
      onCancel();
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = <HadirkuKvEntry>[
      HadirkuKvEntry(label: 'Tanggal', value: item.dateLabel),
      HadirkuKvEntry(label: 'Alasan', value: item.reason),
      HadirkuKvEntry(label: 'Diajukan', value: item.submittedAt),
      if (item.leaveBalanceAfterLabel != null)
        HadirkuKvEntry(
          label: 'Jatah cuti setelah disetujui',
          value: item.leaveBalanceAfterLabel!,
          valueColor: HadirkuColors.blue,
        ),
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
                    title: item.typeTitle,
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
                  const SizedBox(height: 16),
                  const Text(
                    'Jika ditolak di tahap mana pun, pengajuan selesai. Anda bisa membatalkan selama masih menunggu.',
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
            if (item.canCancel)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  HadirkuMetrics.screenHorizontal,
                  8,
                  HadirkuMetrics.screenHorizontal,
                  HadirkuMetrics.screenBottom,
                ),
                child: HadirkuButton(
                  label: 'Batalkan pengajuan',
                  kind: HadirkuButtonKind.danger,
                  onPressed: () => _confirmCancel(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
