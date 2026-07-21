import 'package:flutter/material.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/core/models/compartment.dart';

/// Renders both device sections side by side, mirroring the hardware layout:
/// a narrow cooling block (1 column) on the left and a wider ambient
/// ("normal") block (3 columns) on the right, separated by a white gap.
///
/// A single [LayoutBuilder] computes one uniform cell size for both sections
/// so their rows line up horizontally, exactly like the physical drawing. No
/// nested [LayoutBuilder]/`IntrinsicHeight` — the whole grid is laid out with
/// explicit sizes.
class CompartmentSections extends StatelessWidget {
  const CompartmentSections({
    super.key,
    required this.coolingSlots,
    required this.normalSlots,
    required this.coolingColumns,
    required this.normalColumns,
    this.selectedSlotId,
    required this.onSlotTap,
    this.spacing = 12,
  });

  final List<Compartment> coolingSlots;
  final List<Compartment> normalSlots;
  final int coolingColumns;
  final int normalColumns;
  final String? selectedSlotId;
  final ValueChanged<String> onSlotTap;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalColumns = coolingColumns + normalColumns;
        // White gap between the two physical sections.
        final gap = spacing * 2.4;
        final innerSpacing =
            spacing * (coolingColumns - 1) + spacing * (normalColumns - 1);
        // One uniform, near-square cell shared by both sections.
        final cell =
            ((constraints.maxWidth - gap - innerSpacing) / totalColumns)
                .clamp(28.0, 200.0);
        final cellHeight = cell * 1.02;

        final coolingWidth =
            cell * coolingColumns + spacing * (coolingColumns - 1);
        final normalWidth =
            cell * normalColumns + spacing * (normalColumns - 1);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: coolingWidth,
              child: _SectionBlock(
                title: 'Cooling',
                subtitle: '2–8°C zone',
                icon: Icons.ac_unit_rounded,
                accent: AppColors.zoneVLow,
                slots: coolingSlots,
                columns: coolingColumns,
                cellWidth: cell,
                cellHeight: cellHeight,
                spacing: spacing,
                selectedSlotId: selectedSlotId,
                onSlotTap: onSlotTap,
              ),
            ),
            SizedBox(width: gap),
            SizedBox(
              width: normalWidth,
              child: _SectionBlock(
                title: 'Normal',
                subtitle: 'Ambient storage',
                icon: Icons.inventory_2_outlined,
                accent: AppColors.zoneAmbient,
                slots: normalSlots,
                columns: normalColumns,
                cellWidth: cell,
                cellHeight: cellHeight,
                spacing: spacing,
                selectedSlotId: selectedSlotId,
                onSlotTap: onSlotTap,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SectionBlock extends StatelessWidget {
  const _SectionBlock({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.slots,
    required this.columns,
    required this.cellWidth,
    required this.cellHeight,
    required this.spacing,
    required this.selectedSlotId,
    required this.onSlotTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final List<Compartment> slots;
  final int columns;
  final double cellWidth;
  final double cellHeight;
  final double spacing;
  final String? selectedSlotId;
  final ValueChanged<String> onSlotTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, size: 18, color: accent),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brandDark,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SlotGrid(
          slots: slots,
          columns: columns,
          cellWidth: cellWidth,
          cellHeight: cellHeight,
          spacing: spacing,
          selectedSlotId: selectedSlotId,
          onSlotTap: onSlotTap,
        ),
      ],
    );
  }
}

/// A grid of compartment cells laid out with explicit sizes (rows of cells),
/// so it can be composed safely inside other flex/scroll widgets.
class _SlotGrid extends StatelessWidget {
  const _SlotGrid({
    required this.slots,
    required this.columns,
    required this.cellWidth,
    required this.cellHeight,
    required this.spacing,
    required this.selectedSlotId,
    required this.onSlotTap,
  });

  final List<Compartment> slots;
  final int columns;
  final double cellWidth;
  final double cellHeight;
  final double spacing;
  final String? selectedSlotId;
  final ValueChanged<String> onSlotTap;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < slots.length; i += columns) {
      final cells = <Widget>[];
      for (var c = 0; c < columns; c++) {
        final index = i + c;
        if (c > 0) cells.add(SizedBox(width: spacing));
        if (index < slots.length) {
          final slot = slots[index];
          cells.add(
            SizedBox(
              width: cellWidth,
              height: cellHeight,
              child: _SlotCell(
                slot: slot,
                isSelected: slot.slotId == selectedSlotId,
                onTap: () => onSlotTap(slot.slotId),
              ),
            ),
          );
        } else {
          cells.add(SizedBox(width: cellWidth));
        }
      }
      if (rows.isNotEmpty) rows.add(SizedBox(height: spacing));
      rows.add(Row(mainAxisSize: MainAxisSize.min, children: cells));
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rows,
    );
  }
}

class _SlotCell extends StatelessWidget {
  const _SlotCell({
    required this.slot,
    required this.isSelected,
    required this.onTap,
  });

  final Compartment slot;
  final bool isSelected;
  final VoidCallback onTap;

  bool get _isCooling => slot.section == CompartmentSection.cooling;

  Color get _bgColor {
    switch (slot.state) {
      case SlotState.empty:
        // Empty cooling slots keep a cool frost tint so the two sections stay
        // visually distinct even when nothing is stored.
        return _isCooling ? const Color(0xFFEAF4FB) : const Color(0xFFF4F1EA);
      case SlotState.occupiedVLow:
        return const Color(0xFFE3F2FB);
      case SlotState.occupiedLow:
        return const Color(0xFFE6F3EA);
      case SlotState.alert:
        return const Color(0xFFFCE3D7);
    }
  }

  Color get _dotColor {
    switch (slot.state) {
      case SlotState.empty:
        return _isCooling ? AppColors.zoneVLow : AppColors.outlineVariant;
      case SlotState.occupiedVLow:
        return const Color(0xFF2A7AB0);
      case SlotState.occupiedLow:
        return const Color(0xFF2E7D32);
      case SlotState.alert:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEmpty = slot.state == SlotState.empty;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _bgColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppColors.brandDark : Colors.transparent,
              width: 2,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.brandDark.withValues(alpha: 0.18),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_isCooling) ...[
                          const Icon(
                            Icons.ac_unit_rounded,
                            size: 13,
                            color: AppColors.zoneVLow,
                          ),
                          const SizedBox(width: 3),
                        ],
                        Flexible(
                          child: Text(
                            slot.slotId,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (slot.medicineCount > 1)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _dotColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${slot.medicineCount}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    )
                  else
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _dotColor,
                      ),
                    ),
                ],
              ),
              Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  isEmpty ? 'Empty' : (slot.medicineName ?? 'Filled'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isEmpty
                        ? AppColors.onSurfaceVariant
                        : AppColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
