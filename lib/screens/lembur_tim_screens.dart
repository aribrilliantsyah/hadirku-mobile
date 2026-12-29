import 'dart:async';
import 'package:flutter/material.dart';
import '../models/dashboard_models.dart';
import '../theme/hadirku_theme.dart';
import '../widgets/hadirku_components.dart';
import '../widgets/lucide_icons.dart';

/// Payload returned when submitting team overtime in `13 Ajukan lembur`.
class TeamOvertimeSubmission {
  const TeamOvertimeSubmission({
    required this.members,
    required this.dateLabel,
    required this.hoursLabel,
    required this.reason,
  });

  final List<TeamDirectoryMember> members;
  final String dateLabel;
  final String hoursLabel;
  final String reason;
}

/// `13 Ajukan lembur` screen in design/hadirku-mobile.figcraft.
class AjukanLemburScreen extends StatefulWidget {
  const AjukanLemburScreen({
    super.key,
    required this.teamDirectory,
    required this.onSubmitted,
  });

  final List<TeamDirectoryMember> teamDirectory;
  final ValueChanged<TeamOvertimeSubmission> onSubmitted;

  @override
  State<AjukanLemburScreen> createState() => _AjukanLemburScreenState();
}

class _AjukanLemburScreenState extends State<AjukanLemburScreen> {
  late Set<String> _selectedIds;
  final _dateController = TextEditingController();
  final _hoursController = TextEditingController();
  final _reasonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedIds = <String>{};
  }

  @override
  void dispose() {
    _dateController.dispose();
    _hoursController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  List<TeamDirectoryMember> get _selectedMembers => widget.teamDirectory
      .where((m) => _selectedIds.contains(m.id))
      .toList();

  Future<void> _openMemberPicker() async {
    final result = await Navigator.of(context).push<Set<String>>(
      MaterialPageRoute<Set<String>>(
        builder: (_) => PilihAnggotaScreen(
          teamDirectory: widget.teamDirectory,
          initialSelectedIds: _selectedIds,
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() => _selectedIds = result);
    }
  }

  Future<void> _pickOption({
    required String title,
    required String subtitle,
    required List<HadirkuPickerOption<String>> options,
    required TextEditingController controller,
  }) async {
    final chosen = await showHadirkuPickerSheet<String>(
      context: context,
      title: title,
      subtitle: subtitle,
      options: options,
      selectedValue: controller.text,
    );
    if (chosen != null && mounted) {
      setState(() => controller.text = chosen);
    }
  }

  void _submit() {
    if (_selectedIds.isEmpty) {
      showHadirkuTopNotification(
        context,
        title: 'Anggota belum dipilih',
        subtitle: 'Pilih minimal satu anggota tim terlebih dahulu.',
        icon: HadirkuIconType.circleExclamation,
        tone: HadirkuNotificationTone.warning,
      );
      return;
    }
    if (_dateController.text.trim().isEmpty ||
        _hoursController.text.trim().isEmpty) {
      showHadirkuTopNotification(
        context,
        title: 'Jadwal lembur belum lengkap',
        subtitle: 'Pilih tanggal dan jam lembur terlebih dahulu.',
        icon: HadirkuIconType.clock,
        tone: HadirkuNotificationTone.warning,
      );
      return;
    }
    widget.onSubmitted(
      TeamOvertimeSubmission(
        members: _selectedMembers,
        dateLabel: _dateController.text.trim(),
        hoursLabel: _hoursController.text.trim(),
        reason: _reasonController.text.trim().isEmpty
            ? 'Lembur operasional tim'
            : _reasonController.text.trim(),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedMembers;
    final visibleChips = selected.take(8).toList();
    final overflowCount = selected.length - visibleChips.length;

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
                  const HadirkuSubHeader(title: 'Ajukan lembur'),
                  const SizedBox(height: 16),
                  const Text(
                    'Untuk siapa',
                    style: TextStyle(
                      fontSize: 14,
                      height: 17 / 14,
                      fontWeight: FontWeight.w600,
                      color: HadirkuColors.neutralText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: HadirkuColors.white,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: _openMemberPicker,
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${selected.length} anggota dipilih',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          height: 19 / 16,
                                          fontWeight: FontWeight.w600,
                                          color: HadirkuColors.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Dari ${widget.teamDirectory.length} anggota tim langsung',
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
                                const HadirkuIcon(
                                  HadirkuIconType.chevronRight,
                                  color: HadirkuColors.ink,
                                  size: 20,
                                ),
                              ],
                            ),
                            if (selected.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (final member in visibleChips)
                                    _SelectedMemberChip(
                                      label: member.name,
                                      onRemove: () {
                                        setState(() {
                                          _selectedIds = {..._selectedIds}
                                            ..remove(member.id);
                                        });
                                      },
                                    ),
                                  if (overflowCount > 0)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: HadirkuColors.track,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '+$overflowCount lainnya',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          height: 16 / 13,
                                          fontWeight: FontWeight.w600,
                                          color: HadirkuColors.neutralText,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: HadirkuTextField(
                          label: 'Tanggal',
                          controller: _dateController,
                          readOnly: true,
                          onTap: () => _pickOption(
                            title: 'Pilih tanggal lembur',
                            subtitle: 'Tentukan hari pelaksanaan lembur tim',
                            options: const [
                              HadirkuPickerOption(
                                value: 'Selasa, 22 Des',
                                label: 'Selasa, 22 Des',
                                subtitle: '22 Desember 2026 • Hari kerja',
                                icon: HadirkuIconType.calendar,
                                badgeLabel: 'Hari ini',
                              ),
                              HadirkuPickerOption(
                                value: 'Rabu, 23 Des',
                                label: 'Rabu, 23 Des',
                                subtitle: '23 Desember 2026 • Besok',
                                icon: HadirkuIconType.calendar,
                              ),
                              HadirkuPickerOption(
                                value: 'Kamis, 24 Des',
                                label: 'Kamis, 24 Des',
                                subtitle: '24 Desember 2026 • Hari kerja',
                                icon: HadirkuIconType.calendar,
                              ),
                              HadirkuPickerOption(
                                value: 'Sabtu, 26 Des',
                                label: 'Sabtu, 26 Des',
                                subtitle: '26 Desember 2026 • Hari libur',
                                icon: HadirkuIconType.calendar,
                                badgeLabel: 'Akhir pekan',
                                badgeTone: BadgeTone.neutral,
                              ),
                            ],
                            controller: _dateController,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: HadirkuTextField(
                          label: 'Jam lembur',
                          controller: _hoursController,
                          readOnly: true,
                          onTap: () => _pickOption(
                            title: 'Pilih jam lembur',
                            subtitle: 'Jadwal dihitung setelah jam kerja selesai',
                            options: const [
                              HadirkuPickerOption(
                                value: '17.00 sampai 20.00',
                                label: '17.00 sampai 20.00',
                                subtitle: 'Durasi 3 jam • Setelah jam kerja',
                                icon: HadirkuIconType.timer,
                              ),
                              HadirkuPickerOption(
                                value: '17.30 sampai 19.30',
                                label: '17.30 sampai 19.30',
                                subtitle: 'Durasi 2 jam • Setelah jam kerja',
                                icon: HadirkuIconType.timer,
                              ),
                              HadirkuPickerOption(
                                value: '18.00 sampai 21.00',
                                label: '18.00 sampai 21.00',
                                subtitle: 'Durasi 3 jam • Sesi malam',
                                icon: HadirkuIconType.timer,
                              ),
                              HadirkuPickerOption(
                                value: '09.00 sampai 14.00',
                                label: '09.00 sampai 14.00',
                                subtitle: 'Durasi 5 jam • Lembur akhir pekan',
                                icon: HadirkuIconType.timer,
                              ),
                            ],
                            controller: _hoursController,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  HadirkuTextField(
                    label: 'Alasan',
                    controller: _reasonController,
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
                        SizedBox(height: 12),
                        Text(
                          'Anda tidak perlu menyetujui lagi karena Anda yang mengajukan.',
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
                label: 'Ajukan lembur untuk ${selected.length} orang',
                onPressed: selected.isEmpty ? null : _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedMemberChip extends StatelessWidget {
  const _SelectedMemberChip({
    required this.label,
    required this.onRemove,
  });

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 4, 6, 4),
      decoration: BoxDecoration(
        color: HadirkuColors.blueSoft,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              height: 16 / 13,
              fontWeight: FontWeight.w600,
              color: HadirkuColors.blueInk,
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onRemove,
            borderRadius: BorderRadius.circular(4),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: HadirkuIcon(
                HadirkuIconType.x,
                color: HadirkuColors.ink,
                size: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _MemberFilter {
  semua,
  belumAbsen,
  izin,
}

/// `13a Pilih anggota` screen in design/hadirku-mobile.figcraft.
class PilihAnggotaScreen extends StatefulWidget {
  const PilihAnggotaScreen({
    super.key,
    required this.teamDirectory,
    required this.initialSelectedIds,
  });

  final List<TeamDirectoryMember> teamDirectory;
  final Set<String> initialSelectedIds;

  @override
  State<PilihAnggotaScreen> createState() => _PilihAnggotaScreenState();
}

class _PilihAnggotaScreenState extends State<PilihAnggotaScreen> {
  static const int _pageSize = 20;

  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;
  String _query = '';
  _MemberFilter _filter = _MemberFilter.semua;
  late Set<String> _selectedIds;
  int _loadedCount = _pageSize;

  @override
  void initState() {
    super.initState();
    _selectedIds = {...widget.initialSelectedIds};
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
        _scrollController.position.maxScrollExtent - 180) {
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

  List<TeamDirectoryMember> get _filtered {
    return widget.teamDirectory.where((member) {
      final matchesFilter = switch (_filter) {
        _MemberFilter.semua => true,
        _MemberFilter.belumAbsen =>
          member.state == TeamDirectoryState.belumAbsen,
        _MemberFilter.izin => member.state == TeamDirectoryState.izin,
      };
      if (!matchesFilter) return false;
      if (_query.isEmpty) return true;
      return member.name.toLowerCase().contains(_query) ||
          member.username.toLowerCase().contains(_query);
    }).toList();
  }

  void _loadMore() {
    final total = _filtered.length;
    if (_loadedCount >= total) return;
    setState(() {
      _loadedCount = (_loadedCount + _pageSize).clamp(0, total);
    });
  }

  void _toggleMember(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _selectAllFiltered() {
    setState(() {
      _selectedIds.addAll(_filtered.map((m) => m.id));
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalAll = widget.teamDirectory.length;
    final belumCount = widget.teamDirectory
        .where((m) => m.state == TeamDirectoryState.belumAbsen)
        .length;
    final izinCount = widget.teamDirectory
        .where((m) => m.state == TeamDirectoryState.izin)
        .length;

    final filtered = _filtered;
    final visibleCount = _loadedCount.clamp(0, filtered.length);
    final visible = filtered.take(visibleCount).toList();
    final hasMore = visibleCount < filtered.length;

    return Scaffold(
      backgroundColor: HadirkuColors.mist,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(
                  HadirkuMetrics.screenHorizontal,
                  HadirkuMetrics.screenTop,
                  HadirkuMetrics.screenHorizontal,
                  HadirkuMetrics.sectionGap,
                ),
                children: [
                  HadirkuSubHeader(
                    title: 'Pilih anggota',
                    trailing: InkWell(
                      onTap: () => setState(() => _selectedIds.clear()),
                      borderRadius: BorderRadius.circular(6),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                        child: Text(
                          'Kosongkan',
                          style: TextStyle(
                            fontSize: 14,
                            height: 17 / 14,
                            fontWeight: FontWeight.w600,
                            color: HadirkuColors.blue,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  HadirkuSearchField(
                    controller: _searchController,
                    hintText: 'Cari nama atau username',
                    onChanged: _onSearchChanged,
                  ),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        HadirkuFilterChip(
                          label: 'Semua',
                          count: totalAll,
                          selected: _filter == _MemberFilter.semua,
                          onTap: () => setState(() {
                            _filter = _MemberFilter.semua;
                            _loadedCount = _pageSize;
                          }),
                        ),
                        const SizedBox(width: 6),
                        HadirkuFilterChip(
                          label: 'Belum absen',
                          count: belumCount,
                          selected: _filter == _MemberFilter.belumAbsen,
                          onTap: () => setState(() {
                            _filter = _MemberFilter.belumAbsen;
                            _loadedCount = _pageSize;
                          }),
                        ),
                        const SizedBox(width: 6),
                        HadirkuFilterChip(
                          label: 'Izin',
                          count: izinCount,
                          selected: _filter == _MemberFilter.izin,
                          onTap: () => setState(() {
                            _filter = _MemberFilter.izin;
                            _loadedCount = _pageSize;
                          }),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$visibleCount dari ${filtered.length} dimuat, ${_selectedIds.length} dipilih',
                          style: const TextStyle(
                            fontSize: 13,
                            height: 16 / 13,
                            fontWeight: FontWeight.w400,
                            color: HadirkuColors.muted,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: _selectAllFiltered,
                        borderRadius: BorderRadius.circular(6),
                        child: Text(
                          'Pilih semua ${filtered.length}',
                          style: const TextStyle(
                            fontSize: 14,
                            height: 17 / 14,
                            fontWeight: FontWeight.w600,
                            color: HadirkuColors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  HadirkuCard(
                    bordered: false,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: visible.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Text(
                              'Tidak ada anggota tim yang cocok.',
                              style: TextStyle(
                                fontSize: 13,
                                color: HadirkuColors.muted,
                              ),
                            ),
                          )
                        : Column(
                            children: [
                              for (final member in visible)
                                HadirkuCardRow(
                                  showTopBorder: false,
                                  showBottomBorder: true,
                                  borderColor: HadirkuColors.subtleLine,
                                  onTap: () => _toggleMember(member.id),
                                  child: Row(
                                    children: [
                                      _CheckSquare(
                                        checked:
                                            _selectedIds.contains(member.id),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              member.name,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                height: 19 / 16,
                                                fontWeight: FontWeight.w600,
                                                color: HadirkuColors.ink,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              member.subtitle,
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
                                    ],
                                  ),
                                ),
                              HadirkuLoadMoreFooter(
                                label: 'Memuat 20 berikutnya…',
                                hasMore: hasMore,
                                onTap: _loadMore,
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: HadirkuColors.white,
                border: Border(
                  top: BorderSide(color: HadirkuColors.line, width: 1),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                  child: HadirkuButton(
                    label: 'Pakai ${_selectedIds.length} anggota',
                    onPressed: () => Navigator.of(context).pop(_selectedIds),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckSquare extends StatelessWidget {
  const _CheckSquare({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: checked ? HadirkuColors.blue : HadirkuColors.white,
        borderRadius: BorderRadius.circular(6),
        border: checked
            ? null
            : Border.all(color: HadirkuColors.checkboxBorder, width: 1.5),
      ),
      child: checked
          ? const HadirkuIcon(
              HadirkuIconType.check,
              color: HadirkuColors.white,
              size: 14,
              strokeWidth: 2.3,
            )
          : null,
    );
  }
}
