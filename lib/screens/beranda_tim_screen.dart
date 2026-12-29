import 'package:flutter/material.dart';
import '../models/dashboard_models.dart';
import '../theme/hadirku_theme.dart';
import '../widgets/hadirku_components.dart';
import '../widgets/lucide_icons.dart';

/// Manager team dashboard implementing `12 Beranda tim` in design/hadirku-mobile.figcraft.
class BerandaTimScreen extends StatelessWidget {
  const BerandaTimScreen({
    super.key,
    required this.state,
    required this.onRequestTeamOvertime,
    required this.onSeeAllApprovals,
    required this.onTapTeamMember,
    required this.onTapApproval,
    required this.onTapStatusBadge,
  });

  final DashboardState state;
  final VoidCallback onRequestTeamOvertime;
  final VoidCallback onSeeAllApprovals;
  final ValueChanged<TeamMemberItem> onTapTeamMember;
  final ValueChanged<ApprovalQueueItem> onTapApproval;
  final VoidCallback onTapStatusBadge;

  @override
  Widget build(BuildContext context) {
    final presentCount =
        state.teamMembers.where((m) => m.statusLabel == 'Hadir').length;
    final leaveCount =
        state.teamMembers.where((m) => m.statusLabel == 'Izin').length;
    final previewApprovals = state.pendingApprovals.take(2).toList();
    final waitingCount = previewApprovals.length;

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
              ? 'Beranda tim'
              : 'Tim ${state.employeeName}',
          trailing: HadirkuBadge(
            label: 'Hadir',
            tone: BadgeTone.approved,
            onTap: onTapStatusBadge,
          ),
        ),
        const SizedBox(height: HadirkuMetrics.sectionGap),
        _TeamHeroCard(
          totalMembers: state.teamMembers.length,
          presentCount: presentCount,
          leaveCount: leaveCount,
          waitingCount: waitingCount,
          onRequestOvertime: onRequestTeamOvertime,
        ),
        const SizedBox(height: HadirkuMetrics.sectionGap),
        _TeamMembersCard(
          members: state.teamMembers,
          onTapMember: onTapTeamMember,
        ),
        const SizedBox(height: HadirkuMetrics.sectionGap),
        _PendingApprovalsCard(
          approvals: previewApprovals,
          onSeeAll: onSeeAllApprovals,
          onTapApproval: onTapApproval,
        ),
      ],
    );
  }
}

class _TeamHeroCard extends StatelessWidget {
  const _TeamHeroCard({
    required this.totalMembers,
    required this.presentCount,
    required this.leaveCount,
    required this.waitingCount,
    required this.onRequestOvertime,
  });

  final int totalMembers;
  final int presentCount;
  final int leaveCount;
  final int waitingCount;
  final VoidCallback onRequestOvertime;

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
              Expanded(child: _TeamStat(value: '$totalMembers', label: 'anggota')),
              const SizedBox(width: 8),
              Expanded(child: _TeamStat(value: '$presentCount', label: 'hadir')),
              const SizedBox(width: 8),
              Expanded(child: _TeamStat(value: '$leaveCount', label: 'izin')),
              const SizedBox(width: 8),
              Expanded(child: _TeamStat(value: '$waitingCount', label: 'menunggu')),
            ],
          ),
          const SizedBox(height: 16),
          HadirkuCtaButton(
            label: 'Ajukan lembur untuk tim',
            icon: HadirkuIconType.timer,
            backgroundColor: HadirkuColors.white,
            foregroundColor: HadirkuColors.blue,
            onPressed: onRequestOvertime,
          ),
        ],
      ),
    );
  }
}

class _TeamStat extends StatelessWidget {
  const _TeamStat({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 28,
            height: 34 / 28,
            fontWeight: FontWeight.w700,
            color: HadirkuColors.white,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            height: 14 / 12,
            fontWeight: FontWeight.w400,
            color: HadirkuColors.blueMutedText,
          ),
        ),
      ],
    );
  }
}

class _TeamMembersCard extends StatelessWidget {
  const _TeamMembersCard({
    required this.members,
    required this.onTapMember,
  });

  final List<TeamMemberItem> members;
  final ValueChanged<TeamMemberItem> onTapMember;

  @override
  Widget build(BuildContext context) {
    return HadirkuCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Anggota tim',
                  style: TextStyle(
                    fontSize: 14,
                    height: 17 / 14,
                    fontWeight: FontWeight.w600,
                    color: HadirkuColors.ink,
                  ),
                ),
              ),
              Text(
                '${members.length} orang',
                style: const TextStyle(
                  fontSize: 12,
                  height: 14 / 12,
                  fontWeight: FontWeight.w400,
                  color: HadirkuColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (members.isEmpty)
            const HadirkuCardRow(
              child: Text(
                'Belum ada anggota tim.',
                style: TextStyle(
                  fontSize: 13,
                  color: HadirkuColors.muted,
                ),
              ),
            )
          else
            for (final member in members)
              HadirkuCardRow(
                onTap: () => onTapMember(member),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    HadirkuAvatar(
                      initials: member.initials,
                      size: 28,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.name,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 17 / 14,
                              fontWeight: FontWeight.w600,
                              color: HadirkuColors.ink,
                            ),
                          ),
                          Text(
                            member.subtitle,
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
                    HadirkuBadge(label: member.statusLabel, tone: member.tone),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _PendingApprovalsCard extends StatelessWidget {
  const _PendingApprovalsCard({
    required this.approvals,
    required this.onSeeAll,
    required this.onTapApproval,
  });

  final List<ApprovalQueueItem> approvals;
  final VoidCallback onSeeAll;
  final ValueChanged<ApprovalQueueItem> onTapApproval;

  @override
  Widget build(BuildContext context) {
    return HadirkuCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Perlu persetujuan Anda',
                  style: TextStyle(
                    fontSize: 14,
                    height: 17 / 14,
                    fontWeight: FontWeight.w600,
                    color: HadirkuColors.ink,
                  ),
                ),
              ),
              InkWell(
                onTap: onSeeAll,
                borderRadius: BorderRadius.circular(6),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                  child: Text(
                    'Lihat semua',
                    style: TextStyle(
                      fontSize: 14,
                      height: 17 / 14,
                      fontWeight: FontWeight.w600,
                      color: HadirkuColors.blue,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (approvals.isEmpty)
            const HadirkuCardRow(
              child: Text(
                'Belum ada pengajuan yang perlu persetujuan.',
                style: TextStyle(
                  fontSize: 12,
                  color: HadirkuColors.muted,
                ),
              ),
            )
          else
            for (final item in approvals)
              HadirkuCardRow(
                onTap: () => onTapApproval(item),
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
                            item.subtitle,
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
