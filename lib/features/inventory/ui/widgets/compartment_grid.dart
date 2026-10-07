import 'package:flutter/material.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/core/models/compartment.dart';

/// Renders the device layout: one tall cooling compartment on the left and a
/// grid of ambient ("normal") compartments on the right.
///
/// Cell sizes are computed from both the available width and — when bounded —
/// the available height, so the whole layout fits on screen without scrolling.
class CompartmentSections extends StatelessWidget {
  const CompartmentSections({
    super.key,
    required this.cooling,
    required this.normalSlots,
    required this.normalColumns,
    required this.onSlotTap,
    this.spacing = 12,
    this.coolingInfo,
    this.normalInfo,
  });

  final Compartment cooling;
  final List<Compartment> normalSlots;
  final int normalColumns;
  final ValueChanged<String> onSlotTap;
  final double spacing;

  /// Live readings shown under each section name, e.g. `29.3°C`.
  final String? coolingInfo;
  final String? normalInfo;

  static const double _headerHeight = 44;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final rows = (normalSlots.length / normalColumns).ceil();
        final gap = spacing * 2;
        // The cooling column is as wide as one normal column.
        final columns = normalColumns + 1;

        var cellWidth =
            (constraints.maxWidth - gap - spacing * (normalColumns - 1)) /
            columns;
        // Narrow cells (phones) get taller proportions and terser content.
        final dense = cellWidth < 110;
        var cellHeight = constraints.hasBoundedHeight
            ? (constraints.maxHeight - _headerHeight - spacing * (rows - 1)) /
                  rows
            : cellWidth * (dense ? 1.0 : 0.85);

        // Keep cells from getting too tall on wide screens, or too squat on
        // short ones (in which case narrow them so the grid still fits).
        if (cellHeight > cellWidth) cellHeight = cellWidth;
        if (cellHeight < cellWidth * 0.55) cellWidth = cellHeight / 0.55;
        cellWidth = cellWidth.clamp(48.0, 240.0);
        cellHeight = cellHeight.clamp(56.0, 240.0);

        final gridHeight = cellHeight * rows + spacing * (rows - 1);
        final normalWidth =
            cellWidth * normalColumns + spacing * (normalColumns - 1);

        return Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: cellWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel(
                      title: 'Cooling',
                      subtitle: coolingInfo,
                      color: AppColors.zoneVLow,
                    ),
                    SizedBox(
                      height: gridHeight,
                      child: _SlotCell(
                        slot: cooling,
                        label: dense ? null : 'Cooling',
                        tall: true,
                        dense: dense,
                        onTap: () => onSlotTap(cooling.slotId),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: gap),
              SizedBox(
                width: normalWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel(
                      title: 'Normal',
                      subtitle: normalInfo,
                      color: AppColors.zoneAmbient,
                    ),
                    for (var r = 0; r < rows; r++) ...[
                      if (r > 0) SizedBox(height: spacing),
                      Row(
                        children: [
                          for (var c = 0; c < normalColumns; c++) ...[
                            if (c > 0) SizedBox(width: spacing),
                            SizedBox(
                              width: cellWidth,
                              height: cellHeight,
                              child: _cellAt(r * normalColumns + c, dense),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _cellAt(int index, bool dense) {
    if (index >= normalSlots.length) return const SizedBox.shrink();
    final slot = normalSlots[index];
    return _SlotCell(
      slot: slot,
      label: slot.slotId,
      dense: dense,
      onTap: () => onSlotTap(slot.slotId),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.title,
    required this.color,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: CompartmentSections._headerHeight,
      child: Align(
        alignment: Alignment.topLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(left: 16, top: 2),
                child: Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SlotCell extends StatelessWidget {
  const _SlotCell({
    required this.slot,
    required this.label,
    required this.onTap,
    this.tall = false,
    this.dense = false,
  });

  final Compartment slot;

  /// Header text; null shows only the icon (used when space is tight).
  final String? label;
  final VoidCallback onTap;
  final bool tall;
  final bool dense;

  static const _maxListedNames = 4;

  bool get _isCooling => slot.section == CompartmentSection.cooling;
  bool get _isEmpty => slot.state == SlotState.empty;

  Color get _bgColor {
    switch (slot.state) {
      case SlotState.empty:
        return _isCooling
            ? AppColors.zoneVLowSoft
            : AppColors.surfaceContainerLow;
      case SlotState.occupiedVLow:
        return AppColors.zoneVLowSoft;
      case SlotState.occupiedLow:
        return AppColors.zoneLowSoft;
      case SlotState.alert:
        return AppColors.errorContainer;
    }
  }

  Color get _accent {
    switch (slot.state) {
      case SlotState.empty:
        return _isCooling ? AppColors.zoneVLow : AppColors.outline;
      case SlotState.occupiedVLow:
        return AppColors.zoneVLow;
      case SlotState.occupiedLow:
        return AppColors.zoneLow;
      case SlotState.alert:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    return Material(
      color: _bgColor,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        hoverColor: AppColors.primary.withValues(alpha: 0.04),
        child: Container(
          padding: EdgeInsets.all(dense ? 8 : 10),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: _isEmpty
                  ? AppColors.outlineVariant
                  : _accent.withValues(alpha: 0.25),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (_isCooling) ...[
                    const Icon(
                      Icons.ac_unit_rounded,
                      size: 14,
                      color: AppColors.zoneVLow,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: label == null
                        ? const SizedBox.shrink()
                        : Text(
                            label!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                  ),
                  if (slot.medicineCount > 1)
                    _CountBadge(count: slot.medicineCount, color: _accent)
                  else if (!_isEmpty)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _accent,
                      ),
                    ),
                ],
              ),
              Expanded(
                child: _isEmpty
                    ? Center(
                        child: Icon(
                          Icons.add_rounded,
                          size: tall ? 28 : 20,
                          color: AppColors.outline,
                        ),
                      )
                    : Align(
                        alignment: Alignment.bottomLeft,
                        child: tall && slot.medicineNames.isNotEmpty
                            ? _nameList()
                            : _name(
                                slot.medicineName ?? 'Filled',
                                dense ? 1 : 2,
                              ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The tall cooling cell has room to list what it holds.
  Widget _nameList() {
    final names = slot.medicineNames;
    final shown = names.take(_maxListedNames);
    final extra = names.length - _maxListedNames;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final name in shown) _name(name, 1),
        if (extra > 0)
          Text(
            '+$extra more',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  Widget _name(String text, int maxLines) {
    return Text(
      text,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: dense ? 11 : 12,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurface,
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count, required this.color});

  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}
