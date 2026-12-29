import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/dashboard_models.dart';
import '../theme/hadirku_theme.dart';
import 'lucide_icons.dart';

/// Compact status chip matching Badge component in design/hadirku-mobile.figcraft.
class HadirkuBadge extends StatelessWidget {
  const HadirkuBadge({
    super.key,
    required this.label,
    required this.tone,
    this.onTap,
  });

  final String label;
  final BadgeTone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(HadirkuMetrics.badgeRadius),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          height: 14 / 12,
          fontWeight: FontWeight.w600,
          color: tone.foreground,
        ),
      ),
    );

    if (onTap == null) return badge;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(HadirkuMetrics.badgeRadius),
        child: badge,
      ),
    );
  }
}

/// Circular initials avatar used across headers (32), lists (28), chains (26), profile (56), and photo preview (104).
class HadirkuAvatar extends StatelessWidget {
  const HadirkuAvatar({
    super.key,
    required this.initials,
    this.size = 32,
    this.fontSize = 14,
    this.fontWeight = FontWeight.w700,
    this.backgroundColor = HadirkuColors.blueSoft,
    this.foregroundColor = HadirkuColors.blueInk,
    this.borderColor,
    this.photoBytes,
    this.onTap,
  });

  final String initials;
  final double size;
  final double fontSize;
  final FontWeight fontWeight;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final Uint8List? photoBytes;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final circle = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: borderColor != null
            ? Border.all(color: borderColor!, width: 1)
            : null,
        image: photoBytes != null
            ? DecorationImage(
                image: ResizeImage(
                  MemoryImage(photoBytes!),
                  width: (size * 3).round(),
                ),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: photoBytes != null
          ? null
          : Text(
              initials,
              style: TextStyle(
                fontSize: fontSize,
                height: 1.0,
                fontWeight: fontWeight,
                color: foregroundColor,
              ),
            ),
    );

    if (onTap == null) return circle;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: circle,
      ),
    );
  }
}

/// White bordered card container matching `kartu` in design/DESIGN.md.
class HadirkuCard extends StatelessWidget {
  const HadirkuCard({
    super.key,
    required this.child,
    this.radius = HadirkuMetrics.cardRadius,
    this.padding = const EdgeInsets.all(HadirkuMetrics.cardPadding),
    this.bordered = true,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: HadirkuColors.white,
        borderRadius: BorderRadius.circular(radius),
        border: bordered ? Border.all(color: HadirkuColors.line, width: 1) : null,
      ),
      child: child,
    );
  }
}

/// List row inside cards with optional top or bottom divider.
class HadirkuCardRow extends StatelessWidget {
  const HadirkuCardRow({
    super.key,
    required this.child,
    this.onTap,
    this.showTopBorder = true,
    this.showBottomBorder = false,
    this.borderColor = HadirkuColors.line,
    this.verticalPadding = HadirkuMetrics.rowVerticalPadding,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool showTopBorder;
  final bool showBottomBorder;
  final Color borderColor;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      decoration: BoxDecoration(
        border: Border(
          top: showTopBorder
              ? BorderSide(color: borderColor, width: 1)
              : BorderSide.none,
          bottom: showBottomBorder
              ? BorderSide(color: borderColor, width: 1)
              : BorderSide.none,
        ),
      ),
      child: child,
    );

    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: content,
    );
  }
}

/// Standard key-value entry displayed in `HadirkuKvCard`.
class HadirkuKvEntry {
  const HadirkuKvEntry({
    required this.label,
    required this.value,
    this.valueColor = HadirkuColors.ink,
  });

  final String label;
  final String value;
  final Color valueColor;
}

/// Key-value detail card matching `kv/*` frames across FigCraft.
class HadirkuKvCard extends StatelessWidget {
  const HadirkuKvCard({
    super.key,
    required this.entries,
    this.header,
  });

  final List<HadirkuKvEntry> entries;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    return HadirkuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null) ...[
            header!,
            const SizedBox(height: 12),
          ],
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0) ...[
              const SizedBox(height: 12),
              const Divider(height: 1, thickness: 1, color: HadirkuColors.line),
              const SizedBox(height: 12),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entries[i].label,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 17 / 14,
                    fontWeight: FontWeight.w400,
                    color: HadirkuColors.muted,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    entries[i].value,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 14,
                      height: 17 / 14,
                      fontWeight: FontWeight.w600,
                      color: entries[i].valueColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Standard button variants matching `Button` component set in FigCraft.
enum HadirkuButtonKind {
  primary,
  secondary,
  secondaryBlue,
  danger,
  ink,
}

class HadirkuButton extends StatelessWidget {
  const HadirkuButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = HadirkuButtonKind.primary,
    this.icon,
    this.height = HadirkuMetrics.buttonHeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final HadirkuButtonKind kind;
  final HadirkuIconType? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final Color? border;
    switch (kind) {
      case HadirkuButtonKind.primary:
        bg = HadirkuColors.blue;
        fg = HadirkuColors.white;
        border = null;
      case HadirkuButtonKind.secondary:
        bg = HadirkuColors.white;
        fg = HadirkuColors.ink;
        border = HadirkuColors.line;
      case HadirkuButtonKind.secondaryBlue:
        bg = HadirkuColors.white;
        fg = HadirkuColors.blue;
        border = HadirkuColors.line;
      case HadirkuButtonKind.danger:
        bg = HadirkuColors.white;
        fg = HadirkuColors.error;
        border = HadirkuColors.line;
      case HadirkuButtonKind.ink:
        bg = HadirkuColors.ink;
        fg = HadirkuColors.white;
        border = null;
    }

    final disabled = onPressed == null;
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Material(
        color: disabled ? bg.withValues(alpha: 0.5) : bg,
        borderRadius: BorderRadius.circular(HadirkuMetrics.buttonRadius),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(HadirkuMetrics.buttonRadius),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(HadirkuMetrics.buttonRadius),
              border: border != null
                  ? Border.all(color: border, width: 1)
                  : null,
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  HadirkuIcon(icon!, color: fg, size: 18),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      height: 18 / 15,
                      fontWeight: FontWeight.w600,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Primary full-width CTA button inside hero/attendance cards.
class HadirkuCtaButton extends StatelessWidget {
  const HadirkuCtaButton({
    super.key,
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPressed,
  });

  final String label;
  final HadirkuIconType icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: HadirkuMetrics.heroButtonHeight,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(HadirkuMetrics.buttonRadius),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(HadirkuMetrics.buttonRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                HadirkuIcon(icon, color: foregroundColor, size: 18),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      height: 19 / 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                      color: foregroundColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Labeled text field matching `Field` component in FigCraft.
class HadirkuTextField extends StatefulWidget {
  const HadirkuTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.obscureText = false,
    this.showPasswordToggle = false,
    this.maxLength,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.highlighted = false,
    this.textInputAction,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final bool obscureText;
  final bool showPasswordToggle;
  final int? maxLength;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final bool highlighted;
  final TextInputAction? textInputAction;

  @override
  State<HadirkuTextField> createState() => _HadirkuTextFieldState();
}

class _HadirkuTextFieldState extends State<HadirkuTextField> {
  late bool _obscured;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
  }

  @override
  void didUpdateWidget(covariant HadirkuTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) {
      _obscured = widget.obscureText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final canToggleVisibility = widget.obscureText && widget.showPasswordToggle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 13,
            height: 16 / 13,
            fontWeight: FontWeight.w600,
            color: HadirkuColors.neutralText,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: widget.controller,
          obscureText: canToggleVisibility ? _obscured : widget.obscureText,
          readOnly: widget.readOnly,
          onTap: widget.onTap,
          onChanged: widget.onChanged,
          textInputAction: widget.textInputAction,
          textAlignVertical: TextAlignVertical.center,
          inputFormatters: widget.maxLength != null
              ? [LengthLimitingTextInputFormatter(widget.maxLength)]
              : null,
          style: const TextStyle(
            fontSize: 15,
            height: 18 / 15,
            fontWeight: FontWeight.w400,
            color: HadirkuColors.ink,
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: const TextStyle(
              fontSize: 15,
              color: HadirkuColors.muted,
            ),
            filled: true,
            fillColor: HadirkuColors.white,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            suffixIcon: canToggleVisibility
                ? IconButton(
                    tooltip: _obscured ? 'Lihat sandi' : 'Sembunyikan sandi',
                    onPressed: () => setState(() => _obscured = !_obscured),
                    icon: HadirkuIcon(
                      _obscured ? HadirkuIconType.eye : HadirkuIconType.eyeOff,
                      color: HadirkuColors.muted,
                      size: 18,
                    ),
                  )
                : null,
            suffixIconConstraints: const BoxConstraints(
              minWidth: 42,
              minHeight: 42,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(HadirkuMetrics.inputRadius),
              borderSide: BorderSide(
                color: widget.highlighted
                    ? HadirkuColors.blue
                    : HadirkuColors.line,
                width: widget.highlighted ? 1.5 : 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(HadirkuMetrics.inputRadius),
              borderSide: const BorderSide(
                color: HadirkuColors.blue,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Search field matching `cari` frame in `08 Pengajuan`, `13a Pilih anggota`, and `14 Persetujuan`.
class HadirkuSearchField extends StatelessWidget {
  const HadirkuSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    this.onClear,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textAlignVertical: TextAlignVertical.center,
      style: const TextStyle(
        fontSize: 15,
        height: 18 / 15,
        fontWeight: FontWeight.w400,
        color: HadirkuColors.ink,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          fontSize: 15,
          height: 18 / 15,
          fontWeight: FontWeight.w400,
          color: HadirkuColors.muted,
        ),
        filled: true,
        fillColor: HadirkuColors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        prefixIcon: const SizedBox(
          width: 42,
          height: 42,
          child: Padding(
            padding: EdgeInsets.only(left: 14, right: 10),
            child: Center(
              child: HadirkuIcon(
                HadirkuIconType.search,
                color: HadirkuColors.ink,
                size: 18,
              ),
            ),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 42,
          minHeight: 42,
        ),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                onPressed: () {
                  controller.clear();
                  onChanged('');
                  onClear?.call();
                },
                icon: const HadirkuIcon(
                  HadirkuIconType.x,
                  color: HadirkuColors.muted,
                  size: 16,
                ),
              )
            : null,
        suffixIconConstraints: const BoxConstraints(
          minWidth: 42,
          minHeight: 42,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(HadirkuMetrics.inputRadius),
          borderSide: const BorderSide(color: HadirkuColors.line, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(HadirkuMetrics.inputRadius),
          borderSide: const BorderSide(color: HadirkuColors.blue, width: 1.5),
        ),
      ),
    );
  }
}

/// Filter chip matching `filter/*` in `07 Riwayat`, `08 Pengajuan`, `13a Pilih anggota`, `14 Persetujuan`.
class HadirkuFilterChip extends StatelessWidget {
  const HadirkuFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.horizontalPadding = 12,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? HadirkuColors.blue : HadirkuColors.white,
      borderRadius: BorderRadius.circular(HadirkuMetrics.chipRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(HadirkuMetrics.chipRadius),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(HadirkuMetrics.chipRadius),
            border: selected
                ? null
                : Border.all(color: HadirkuColors.line, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  height: 16 / 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? HadirkuColors.white : HadirkuColors.ink,
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 6),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 13,
                    height: 16 / 13,
                    fontWeight: FontWeight.w400,
                    color: selected
                        ? HadirkuColors.white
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

/// Two-option segmented pill matching `pilihan` in `03 Konfirmasi absen masuk` and `14 Persetujuan`.
class HadirkuSegmentedControl extends StatelessWidget {
  const HadirkuSegmentedControl({
    super.key,
    required this.leftLabel,
    required this.rightLabel,
    required this.selectedIndex,
    required this.onChanged,
  });

  final String leftLabel;
  final String rightLabel;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: HadirkuColors.track,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentOption(
              label: leftLabel,
              selected: selectedIndex == 0,
              onTap: () => onChanged(0),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _SegmentOption(
              label: rightLabel,
              selected: selectedIndex == 1,
              onTap: () => onChanged(1),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentOption extends StatelessWidget {
  const _SegmentOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? HadirkuColors.white : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: selected ? 14 : 13,
              height: selected ? 17 / 14 : 16 / 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? HadirkuColors.ink : HadirkuColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}

/// Sub-screen header with back chevron + title + optional trailing badge or action.
class HadirkuSubHeader extends StatelessWidget {
  const HadirkuSubHeader({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Tooltip(
          message: MaterialLocalizations.of(context).backButtonTooltip,
          child: InkWell(
            onTap: onBack ?? () => Navigator.of(context).maybePop(),
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.fromLTRB(0, 4, 4, 4),
              child: HadirkuIcon(
                HadirkuIconType.chevronLeft,
                color: HadirkuColors.ink,
                size: 20,
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              height: 22 / 18,
              fontWeight: FontWeight.w700,
              color: HadirkuColors.ink,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );
  }
}

/// Simple pill progress bar used for annual leave quota and overtime progress.
class HadirkuProgressBar extends StatelessWidget {
  const HadirkuProgressBar({
    super.key,
    required this.fraction,
    this.trackColor = HadirkuColors.track,
    this.fillColor = HadirkuColors.blue,
  });

  final double fraction;
  final Color trackColor;
  final Color fillColor;

  @override
  Widget build(BuildContext context) {
    final clamped = fraction.clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: double.infinity,
          height: 6,
          decoration: BoxDecoration(
            color: trackColor,
            borderRadius: BorderRadius.circular(3),
          ),
          alignment: Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            width: constraints.maxWidth * clamped,
            height: 6,
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        );
      },
    );
  }
}

/// Brand motif from design/DESIGN.md: horizontal 08.00–17.00 pill with an optional current-time tick.
class WorkHoursBar extends StatelessWidget {
  const WorkHoursBar({
    super.key,
    required this.progress,
    this.showMarker = true,
  });

  final double progress;
  final bool showMarker;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final filledWidth = totalWidth * clamped;
        final markerLeft =
            (filledWidth - 1).clamp(0.0, (totalWidth - 2).clamp(0.0, totalWidth));

        return SizedBox(
          height: showMarker ? 12 : 6,
          width: double.infinity,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.centerLeft,
            children: [
              Container(
                width: totalWidth,
                height: 6,
                decoration: BoxDecoration(
                  color: HadirkuColors.track,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                width: filledWidth,
                height: 6,
                decoration: BoxDecoration(
                  color: HadirkuColors.blue,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              if (showMarker)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 240),
                  left: markerLeft,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 2,
                    height: 12,
                    decoration: BoxDecoration(
                      color: HadirkuColors.ink,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Horizontal approval chain (`06 > 05 > 04 HRD` or `05 > 04 HRD`).
class HadirkuApprovalChain extends StatelessWidget {
  const HadirkuApprovalChain({
    super.key,
    required this.steps,
  });

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 5,
      runSpacing: 6,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0)
            const HadirkuIcon(
              HadirkuIconType.chevronRight,
              color: HadirkuColors.muted,
              size: 12,
            ),
          HadirkuAvatar(
            initials: steps[i],
            size: 26,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            backgroundColor: i == steps.length - 1
                ? HadirkuColors.ink
                : HadirkuColors.blueSoft,
            foregroundColor: i == steps.length - 1
                ? HadirkuColors.white
                : HadirkuColors.blueInk,
          ),
          if (i == steps.length - 1)
            const Text(
              'HRD',
              style: TextStyle(
                fontSize: 12,
                height: 14 / 12,
                fontWeight: FontWeight.w600,
                color: HadirkuColors.ink,
              ),
            ),
        ],
      ],
    );
  }
}

/// Vertical approval stepper matching `tahap-persetujuan` in `10 Detail pengajuan` and `15 Detail persetujuan`.
class HadirkuTimelineStepper extends StatelessWidget {
  const HadirkuTimelineStepper({
    super.key,
    required this.steps,
  });

  final List<ApprovalStep> steps;

  @override
  Widget build(BuildContext context) {
    return HadirkuCard(
      child: Column(
        children: [
          for (var i = 0; i < steps.length; i++)
            _TimelineStepRow(
              step: steps[i],
              isLast: i == steps.length - 1,
            ),
        ],
      ),
    );
  }
}

class _TimelineStepRow extends StatelessWidget {
  const _TimelineStepRow({
    required this.step,
    required this.isLast,
  });

  final ApprovalStep step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final Widget dot;
    final Color lineColor;
    final Color statusColor;

    switch (step.state) {
      case ApprovalStepState.submitted:
        dot = _FilledDot(
          color: HadirkuColors.neutralText,
          icon: HadirkuIconType.arrowUp,
        );
        lineColor = HadirkuColors.blue;
        statusColor = HadirkuColors.muted;
      case ApprovalStepState.approved:
        dot = const _FilledDot(
          color: HadirkuColors.blue,
          icon: HadirkuIconType.check,
        );
        lineColor = HadirkuColors.blue;
        statusColor = HadirkuColors.blueInk;
      case ApprovalStepState.waiting:
        dot = const _FilledDot(
          color: HadirkuColors.late,
          icon: HadirkuIconType.clock,
        );
        lineColor = HadirkuColors.line;
        statusColor = HadirkuColors.late;
      case ApprovalStepState.rejected:
        dot = const _FilledDot(
          color: HadirkuColors.error,
          icon: HadirkuIconType.x,
        );
        lineColor = HadirkuColors.line;
        statusColor = HadirkuColors.error;
      case ApprovalStepState.pending:
        dot = Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: HadirkuColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: HadirkuColors.line, width: 2),
          ),
        );
        lineColor = HadirkuColors.line;
        statusColor = HadirkuColors.muted;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                dot,
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: lineColor,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 1, bottom: isLast ? 0 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        step.name,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 17 / 14,
                          fontWeight: FontWeight.w600,
                          color: HadirkuColors.ink,
                        ),
                      ),
                      Text(
                        step.role,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 14 / 12,
                          fontWeight: FontWeight.w400,
                          color: HadirkuColors.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    step.statusText,
                    style: TextStyle(
                      fontSize: 12,
                      height: 14 / 12,
                      fontWeight: FontWeight.w400,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilledDot extends StatelessWidget {
  const _FilledDot({
    required this.color,
    required this.icon,
  });

  final Color color;
  final HadirkuIconType icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: HadirkuIcon(
        icon,
        color: HadirkuColors.white,
        size: 12,
        strokeWidth: 2.2,
      ),
    );
  }
}

/// Dashed border container used for optional attachment upload in `09 Ajukan izin`.
class HadirkuDashedBox extends StatelessWidget {
  const HadirkuDashedBox({
    super.key,
    required this.child,
    this.radius = 12,
    this.borderColor = HadirkuColors.line,
    this.onTap,
  });

  final Widget child;
  final double radius;
  final Color borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = CustomPaint(
      painter: _DashedRRectPainter(
        color: borderColor,
        radius: radius,
        strokeWidth: 1.5,
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: child,
      ),
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: content,
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  _DashedRRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  final Color color;
  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        strokeWidth / 2,
        strokeWidth / 2,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dashLen = 6.0;
    const gapLen = 4.0;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = math.min(distance + dashLen, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLen + gapLen;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Interactive office radius map matching `peta` in `03 Konfirmasi absen masuk` and `05 Di luar radius`.
class OfficeRadiusMap extends StatelessWidget {
  const OfficeRadiusMap({
    super.key,
    required this.insideRadius,
    this.radiusLabel = 'Radius 50 m',
    this.onTap,
  });

  final bool insideRadius;
  final String radiusLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final map = Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        color: HadirkuColors.mapSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _OfficeRadiusMapPainter(insideRadius: insideRadius),
            ),
          ),
          Positioned(
            left: 12,
            top: 12,
            child: Text(
              radiusLabel,
              style: const TextStyle(
                fontSize: 12,
                height: 14 / 12,
                fontWeight: FontWeight.w600,
                color: HadirkuColors.blueInk,
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return map;
    return GestureDetector(onTap: onTap, child: map);
  }
}

class _OfficeRadiusMapPainter extends CustomPainter {
  _OfficeRadiusMapPainter({required this.insideRadius});

  final bool insideRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      insideRadius ? size.width * 0.52 : size.width * 0.42,
      size.height * 0.52,
    );
    const radius = 78.0;

    // Filled blue translucent geofence circle.
    final fillPaint = Paint()
      ..color = HadirkuColors.blue.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, fillPaint);

    // Dashed circle border.
    final dashPaint = Paint()
      ..color = HadirkuColors.blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final circlePath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    for (final metric in circlePath.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = math.min(distance + 5.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), dashPaint);
        distance += 9.0;
      }
    }

    // Office dot (14px ink with 3px white border).
    _drawPinDot(canvas, center, 7.0, HadirkuColors.ink);

    // User position dot (16px blue inside or red outside, with 3px white border).
    final userOffset = insideRadius
        ? Offset(center.dx + 22, center.dy - 14)
        : Offset(size.width - 28, 30);
    _drawPinDot(
      canvas,
      userOffset,
      8.0,
      insideRadius ? HadirkuColors.blue : HadirkuColors.error,
    );
  }

  void _drawPinDot(Canvas canvas, Offset center, double radius, Color fill) {
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = HadirkuColors.white,
    );
    canvas.drawCircle(
      center,
      radius - 2.6,
      Paint()..color = fill,
    );
  }

  @override
  bool shouldRepaint(covariant _OfficeRadiusMapPainter oldDelegate) {
    return oldDelegate.insideRadius != insideRadius;
  }
}

/// Faithful vector illustration of `Ilustrasi/AbsenTercatat` (240x180) from
/// FigCraft instance 1797 (matching `design/preview-karyawan-1.png`), with
/// strictly uniform scaling so it never stretches in any dimension.
class CheckInSuccessIllustration extends StatelessWidget {
  const CheckInSuccessIllustration({
    super.key,
    this.progress = 1.0,
  });

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 240, maxHeight: 180),
        child: AspectRatio(
          aspectRatio: 240 / 180,
          child: RepaintBoundary(
            child: CustomPaint(
              size: const Size(240, 180),
              painter: _CheckInIllustrationPainter(
                progress: progress.clamp(0.0, 1.0),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckInIllustrationPainter extends CustomPainter {
  const _CheckInIllustrationPainter({required this.progress});

  final double progress;

  double _seg(double begin, double end, [Curve curve = Curves.easeOutCubic]) {
    if (progress <= begin) return 0.0;
    if (progress >= end) return 1.0;
    final t = ((progress - begin) / (end - begin)).clamp(0.0, 1.0);
    return curve.transform(t);
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Always scale uniformly and center so the artwork never stretches.
    final scale = math.min(size.width / 240.0, size.height / 180.0);
    final dx = (size.width - 240.0 * scale) / 2.0;
    final dy = (size.height - 180.0 * scale) / 2.0;
    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale, scale);

    final phoneT = _seg(0.06, 0.44, Curves.easeOutCubic);
    final barT = _seg(0.28, 0.62, Curves.easeOutCubic);
    final pinT = _seg(0.24, 0.62, Curves.easeOutBack);
    final pinOpacity = _seg(0.24, 0.42, Curves.easeOut);
    final checkCircleT = _seg(0.36, 0.72, Curves.easeOutBack);
    final checkCircleOpacity = _seg(0.36, 0.50, Curves.easeOut);
    final checkStrokeT = _seg(0.50, 0.84, Curves.easeOutCubic);
    final rippleT = _seg(0.42, 0.92, Curves.easeOutCubic);
    final sparkleT = _seg(0.54, 0.94, Curves.easeOutBack);
    final sparkleOpacity = _seg(0.54, 0.72, Curves.easeOut);

    // Note: FigCraft instance 1797 hides node 1611 (`latar` 200x168 oval) via
    // override node 1798 (`visible: false`) to sit cleanly on white background.

    // 1612: bayangan ellipse (56, 156, 128x12) ink @ 8%
    if (phoneT > 0) {
      final shadowScale = 0.7 + 0.3 * phoneT;
      canvas.save();
      canvas.translate(120, 162);
      canvas.scale(shadowScale, shadowScale);
      canvas.translate(-120, -162);
      canvas.drawOval(
        const Rect.fromLTWH(56, 156, 128, 12),
        Paint()..color = HadirkuColors.ink.withValues(alpha: 0.08 * phoneT),
      );
      canvas.restore();
    }

    // 1613..1621: ponsel + layar + panel + bar + rows
    if (phoneT > 0) {
      canvas.save();
      canvas.translate(0, 14 * (1 - phoneT));

      // 1613: ponsel (78, 22, 84x140, r=16) ink
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(78, 22, 84, 140),
          const Radius.circular(16),
        ),
        Paint()..color = HadirkuColors.ink.withValues(alpha: phoneT),
      );

      // 1614: layar (84, 30, 72x124, r=11) white
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(84, 30, 72, 124),
          const Radius.circular(11),
        ),
        Paint()..color = HadirkuColors.white.withValues(alpha: phoneT),
      );

      // 1615: panel (84, 30, 72x46, r=11 top, 8 bottom) blue
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          const Rect.fromLTWH(84, 30, 72, 46),
          topLeft: const Radius.circular(11),
          topRight: const Radius.circular(11),
          bottomLeft: const Radius.circular(8),
          bottomRight: const Radius.circular(8),
        ),
        Paint()..color = HadirkuColors.blue.withValues(alpha: phoneT),
      );

      // 1616: jam (92, 42, 34x9, r=4) white
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(92, 42, 34, 9),
          const Radius.circular(4),
        ),
        Paint()..color = HadirkuColors.white.withValues(alpha: phoneT),
      );

      // 1617: bar-latar (92, 60, 56x5, r=3) white @ 33%
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(92, 60, 56, 5),
          const Radius.circular(3),
        ),
        Paint()..color = HadirkuColors.white.withValues(alpha: 0.33 * phoneT),
      );

      // 1618: bar-isi (92, 60, 20x5, r=3) white — animates width smoothly
      final barWidth = 20.0 * barT;
      if (barWidth > 0.5) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(92, 60, barWidth, 5),
            const Radius.circular(3),
          ),
          Paint()..color = HadirkuColors.white.withValues(alpha: phoneT),
        );
      }

      // 1619..1621: placeholder rows inside screen
      final linePaint = Paint()
        ..color = HadirkuColors.line.withValues(alpha: phoneT);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(92, 88, 56, 6),
          const Radius.circular(3),
        ),
        linePaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(92, 100, 40, 6),
          const Radius.circular(3),
        ),
        linePaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(92, 112, 48, 6),
          const Radius.circular(3),
        ),
        linePaint,
      );
      canvas.restore();
    }

    // 1622..1623: map pin drops softly into place
    if (pinOpacity > 0) {
      canvas.save();
      canvas.translate(173, 44 - 16 * (1 - pinT.clamp(0.0, 1.3)));
      final pinScale = (0.62 + 0.38 * pinT).clamp(0.0, 1.2);
      canvas.scale(pinScale, pinScale);
      canvas.translate(-173, -44);

      final pinPath = Path()
        ..moveTo(173, 14)
        ..cubicTo(160.3, 14, 150, 24.1, 150, 36.6)
        ..cubicTo(150, 50.5, 168.5, 67.5, 173, 72)
        ..cubicTo(177.5, 67.5, 196, 50.5, 196, 36.6)
        ..cubicTo(196, 24.1, 185.7, 14, 173, 14)
        ..close();
      canvas.drawPath(
        pinPath,
        Paint()..color = HadirkuColors.blue.withValues(alpha: pinOpacity),
      );
      canvas.drawPath(
        pinPath,
        Paint()
          ..color = HadirkuColors.white.withValues(alpha: pinOpacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawOval(
        const Rect.fromLTWH(164, 27, 18, 18),
        Paint()..color = HadirkuColors.white.withValues(alpha: pinOpacity),
      );
      canvas.restore();
    }

    // Subtle expanding confirmation ring around checkmark badge
    if (rippleT > 0 && rippleT < 1.0) {
      final rippleRadius = 26.0 + 18.0 * rippleT;
      final rippleAlpha = 0.28 * (1.0 - rippleT);
      canvas.drawCircle(
        const Offset(70, 122),
        rippleRadius,
        Paint()
          ..color = HadirkuColors.blue.withValues(alpha: rippleAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }

    // 1624..1625: centang-bulat pop + animated checkmark stroke draw
    if (checkCircleOpacity > 0) {
      canvas.save();
      canvas.translate(70, 122);
      final circleScale = (0.35 + 0.65 * checkCircleT).clamp(0.0, 1.2);
      canvas.scale(circleScale, circleScale);
      canvas.translate(-70, -122);

      const checkCircle = Rect.fromLTWH(44, 96, 52, 52);
      canvas.drawOval(
        checkCircle,
        Paint()..color = HadirkuColors.white.withValues(alpha: checkCircleOpacity),
      );
      canvas.drawOval(
        checkCircle,
        Paint()
          ..color = HadirkuColors.blue.withValues(alpha: checkCircleOpacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );

      if (checkStrokeT > 0) {
        final fullCheck = Path()
          ..moveTo(59, 124)
          ..lineTo(68.5, 134)
          ..lineTo(85, 114);
        final checkPaint = Paint()
          ..color = HadirkuColors.blue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        for (final metric in fullCheck.computeMetrics()) {
          canvas.drawPath(
            metric.extractPath(0, metric.length * checkStrokeT),
            checkPaint,
          );
        }
      }
      canvas.restore();
    }

    // 1626..1628: decorative sparkles burst softly into position
    if (sparkleOpacity > 0) {
      final sScale = (0.4 + 0.6 * sparkleT).clamp(0.0, 1.25);
      final drift = 1.0 - sparkleT.clamp(0.0, 1.15);

      // 1626: titik1 (200, 96, 8x8) blue
      canvas.save();
      canvas.translate(204 - 10 * drift, 100 + 4 * drift);
      canvas.scale(sScale, sScale);
      canvas.drawOval(
        const Rect.fromLTWH(-4, -4, 8, 8),
        Paint()..color = HadirkuColors.blue.withValues(alpha: sparkleOpacity),
      );
      canvas.restore();

      // 1627: titik2 (30, 52, 6x6) light blue
      canvas.save();
      canvas.translate(33 + 10 * drift, 55 + 6 * drift);
      canvas.scale(sScale, sScale);
      canvas.drawOval(
        const Rect.fromLTWH(-3, -3, 6, 6),
        Paint()
          ..color =
              HadirkuColors.blueLightAccent.withValues(alpha: sparkleOpacity),
      );
      canvas.restore();

      // 1628: kilau rotated pill (205.94, 116.77, 14x4)
      canvas.save();
      canvas.translate(206 - 8 * drift, 117 + 2 * drift);
      canvas.rotate(math.pi / 6);
      canvas.scale(sScale, sScale);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(0, 0, 14, 4),
          const Radius.circular(2),
        ),
        Paint()
          ..color =
              HadirkuColors.blueLightAccent.withValues(alpha: sparkleOpacity),
      );
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CheckInIllustrationPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Footer indicator for lazy-loaded long lists (20 items per page).
class HadirkuLoadMoreFooter extends StatelessWidget {
  const HadirkuLoadMoreFooter({
    super.key,
    required this.label,
    required this.hasMore,
    this.onTap,
  });

  final String label;
  final bool hasMore;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (!hasMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 10),
        child: Center(
          child: Text(
            'Semua data sudah dimuat',
            style: TextStyle(
              fontSize: 12,
              color: HadirkuColors.muted,
            ),
          ),
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, 12, 0, 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const HadirkuIcon(
              HadirkuIconType.refreshCw,
              color: HadirkuColors.ink,
              size: 14,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                height: 16 / 13,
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

/// Screen header shared across Beranda Karyawan and Beranda Tim.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    required this.dateLabel,
    required this.title,
    required this.trailing,
  });

  final String dateLabel;
  final String title;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dateLabel,
                style: const TextStyle(
                  fontSize: 12,
                  height: 14 / 12,
                  fontWeight: FontWeight.w400,
                  color: HadirkuColors.muted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  height: 24 / 20,
                  fontWeight: FontWeight.w700,
                  color: HadirkuColors.ink,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        trailing,
      ],
    );
  }
}

/// Option model for [showHadirkuPickerSheet].
class HadirkuPickerOption<T> {
  const HadirkuPickerOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
    this.badgeLabel,
    this.badgeTone = BadgeTone.approved,
  });

  final T value;
  final String label;
  final String? subtitle;
  final HadirkuIconType? icon;
  final String? badgeLabel;
  final BadgeTone badgeTone;
}

/// Polished modal bottom sheet picker matching Hadirku's design system.
Future<T?> showHadirkuPickerSheet<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required List<HadirkuPickerOption<T>> options,
  required T selectedValue,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: HadirkuColors.white,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 17,
                            height: 22 / 17,
                            fontWeight: FontWeight.w700,
                            color: HadirkuColors.ink,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 16 / 12,
                              color: HadirkuColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: HadirkuColors.mist,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: () => Navigator.of(sheetContext).pop(),
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 38,
                        height: 38,
                        child: Center(
                          child: HadirkuIcon(
                            HadirkuIconType.x,
                            color: HadirkuColors.neutralText,
                            size: 17,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < options.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _PickerOptionTile<T>(
                  option: options[i],
                  selected: options[i].value == selectedValue,
                  onTap: () => Navigator.of(sheetContext).pop(options[i].value),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

class _PickerOptionTile<T> extends StatelessWidget {
  const _PickerOptionTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final HadirkuPickerOption<T> option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? HadirkuColors.blueSoft : HadirkuColors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        hoverColor: HadirkuColors.blue.withValues(alpha: 0.05),
        splashColor: HadirkuColors.blue.withValues(alpha: 0.08),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? HadirkuColors.blue : HadirkuColors.line,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              if (option.icon != null) ...[
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? HadirkuColors.white : HadirkuColors.mist,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: HadirkuIcon(
                    option.icon!,
                    color: selected
                        ? HadirkuColors.blue
                        : HadirkuColors.neutralText,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            option.label,
                            style: TextStyle(
                              fontSize: 14,
                              height: 18 / 14,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? HadirkuColors.blueInk
                                  : HadirkuColors.ink,
                            ),
                          ),
                        ),
                        if (option.badgeLabel != null) ...[
                          const SizedBox(width: 8),
                          HadirkuBadge(
                            label: option.badgeLabel!,
                            tone: option.badgeTone,
                          ),
                        ],
                      ],
                    ),
                    if (option.subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        option.subtitle!,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 15 / 12,
                          fontWeight: FontWeight.w400,
                          color: HadirkuColors.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? HadirkuColors.blue : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? HadirkuColors.blue
                        : HadirkuColors.checkboxBorder,
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? const HadirkuIcon(
                        HadirkuIconType.check,
                        color: HadirkuColors.white,
                        size: 12,
                        strokeWidth: 2.4,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tab definition for the bottom navigation bar.
enum HadirkuTab {
  beranda,
  riwayat,
  pengajuan,
  persetujuan,
  profil,
}

extension HadirkuTabMeta on HadirkuTab {
  String get label => switch (this) {
    HadirkuTab.beranda => 'Beranda',
    HadirkuTab.riwayat => 'Riwayat',
    HadirkuTab.pengajuan => 'Pengajuan',
    HadirkuTab.persetujuan => 'Persetujuan',
    HadirkuTab.profil => 'Profil',
  };

  HadirkuIconType get icon => switch (this) {
    HadirkuTab.beranda => HadirkuIconType.home,
    HadirkuTab.riwayat => HadirkuIconType.history,
    HadirkuTab.pengajuan => HadirkuIconType.fileText,
    HadirkuTab.persetujuan => HadirkuIconType.listChecks,
    HadirkuTab.profil => HadirkuIconType.circleUserRound,
  };
}

/// Bottom navigation bar matching TabBar (4 tabs) and TabBarAtasan (5 tabs).
class HadirkuBottomNav extends StatelessWidget {
  const HadirkuBottomNav({
    super.key,
    required this.tabs,
    required this.currentTab,
    required this.onSelectTab,
  });

  final List<HadirkuTab> tabs;
  final HadirkuTab currentTab;
  final ValueChanged<HadirkuTab> onSelectTab;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: HadirkuColors.white,
        border: Border(
          top: BorderSide(color: HadirkuColors.line, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
          child: Row(
            children: [
              for (final tab in tabs)
                Expanded(
                  child: _BottomNavItem(
                    tab: tab,
                    active: tab == currentTab,
                    onTap: () => onSelectTab(tab),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.tab,
    required this.active,
    required this.onTap,
  });

  final HadirkuTab tab;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? HadirkuColors.blue : HadirkuColors.muted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HadirkuIcon(tab.icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              tab.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 14 / 12,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum HadirkuNotificationTone {
  success,
  warning,
  error,
}

VoidCallback? _activeTopNotificationDismiss;

/// Dismisses any currently visible Hadirku top notification banner.
void dismissHadirkuTopNotification() {
  _activeTopNotificationDismiss?.call();
  _activeTopNotificationDismiss = null;
}

/// Shows an elevated floating notification banner anchored cleanly at the top
/// of the screen, styled with Hadirku brand tokens. Automatically dismisses any
/// previous banner and returns a callback to dismiss it early.
VoidCallback showHadirkuTopNotification(
  BuildContext context, {
  required String title,
  String? subtitle,
  String? badgeLabel,
  HadirkuIconType icon = HadirkuIconType.circleCheck,
  HadirkuNotificationTone tone = HadirkuNotificationTone.success,
  Duration duration = const Duration(milliseconds: 2500),
}) {
  dismissHadirkuTopNotification();

  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return () {};

  late final OverlayEntry entry;
  var removed = false;

  void removeEntry() {
    if (removed) return;
    removed = true;
    if (_activeTopNotificationDismiss == removeEntry) {
      _activeTopNotificationDismiss = null;
    }
    if (entry.mounted) {
      entry.remove();
    }
  }

  entry = OverlayEntry(
    builder: (context) => _HadirkuTopNotificationOverlay(
      title: title,
      subtitle: subtitle,
      badgeLabel: badgeLabel,
      icon: icon,
      tone: tone,
      duration: duration,
      onRemoved: removeEntry,
    ),
  );

  _activeTopNotificationDismiss = removeEntry;
  overlay.insert(entry);
  return removeEntry;
}

class _HadirkuTopNotificationOverlay extends StatefulWidget {
  const _HadirkuTopNotificationOverlay({
    required this.title,
    required this.icon,
    required this.tone,
    required this.duration,
    required this.onRemoved,
    this.subtitle,
    this.badgeLabel,
  });

  final String title;
  final String? subtitle;
  final String? badgeLabel;
  final HadirkuIconType icon;
  final HadirkuNotificationTone tone;
  final Duration duration;
  final VoidCallback onRemoved;

  @override
  State<_HadirkuTopNotificationOverlay> createState() =>
      _HadirkuTopNotificationOverlayState();
}

class _HadirkuTopNotificationOverlayState
    extends State<_HadirkuTopNotificationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  Timer? _autoDismissTimer;
  var _dismissing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 200),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -1.1),
      end: Offset.zero,
    ).animate(curved);
    _fade = Tween<double>(begin: 0, end: 1).animate(curved);
    _scale = Tween<double>(begin: 0.96, end: 1).animate(curved);

    _controller.forward();
    _autoDismissTimer = Timer(widget.duration, _dismiss);
  }

  Future<void> _dismiss() async {
    if (_dismissing || !mounted) return;
    _dismissing = true;
    _autoDismissTimer?.cancel();
    await _controller.reverse();
    if (mounted) {
      widget.onRemoved();
    }
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (accentColor, softBg, badgeTone) = switch (widget.tone) {
      HadirkuNotificationTone.success => (
          HadirkuColors.blue,
          HadirkuColors.blueSoft,
          BadgeTone.approved,
        ),
      HadirkuNotificationTone.warning => (
          HadirkuColors.late,
          HadirkuColors.lateSoft,
          BadgeTone.late,
        ),
      HadirkuNotificationTone.error => (
          HadirkuColors.error,
          HadirkuColors.errorSoft,
          BadgeTone.error,
        ),
    };

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: SlideTransition(
              position: _slide,
              child: FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Material(
                        color: Colors.transparent,
                        child: Container(
                          decoration: BoxDecoration(
                            color: HadirkuColors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: HadirkuColors.line,
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: HadirkuColors.ink.withValues(
                                  alpha: 0.12,
                                ),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                              BoxShadow(
                                color: accentColor.withValues(alpha: 0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: softBg,
                                        borderRadius: BorderRadius.circular(11),
                                      ),
                                      alignment: Alignment.center,
                                      child: HadirkuIcon(
                                        widget.icon,
                                        color: accentColor,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            widget.title,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              height: 18 / 14,
                                              fontWeight: FontWeight.w700,
                                              color: HadirkuColors.ink,
                                            ),
                                          ),
                                          if (widget.subtitle != null &&
                                              widget.subtitle!.isNotEmpty) ...[
                                            const SizedBox(height: 2),
                                            Text(
                                              widget.subtitle!,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                height: 15 / 12,
                                                fontWeight: FontWeight.w400,
                                                color: HadirkuColors.muted,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    if (widget.badgeLabel != null) ...[
                                      const SizedBox(width: 8),
                                      HadirkuBadge(
                                        label: widget.badgeLabel!,
                                        tone: badgeTone,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              Container(
                                height: 3,
                                width: double.infinity,
                                color: accentColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
