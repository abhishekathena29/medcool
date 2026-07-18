import 'package:flutter/material.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/core/models/compartment.dart';

/// Renders both device sections side by side, mirroring the hardware layout:
/// a narrow cooling block on the left and a wider ambient ("normal") block on
/// the right, separated by a white gap. Stacks vertically on narrow screens.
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
        final cooling = _SectionBlock(
          title: 'Cooling',
          subtitle: '2–8°C zone',
          icon: Icons.ac_unit_rounded,
          accent: AppColors.zoneVLow,
          slots: coolingSlots,
          columns: coolingColumns,
          // Cooling cells are taller than wide, like the tall left block.
          childAspectRatio: 0.82,
          selectedSlotId: selectedSlotId,
          onSlotTap: onSlotTap,
          spacing: spacing,
        );
        final normal = _SectionBlock(
          title: 'Normal',
          subtitle: 'Ambient storage',
          icon: Icons.inventory_2_outlined,
          accent: AppColors.zoneAmbient,
          slots: normalSlots,
          columns: normalColumns,
          childAspectRatio: 1,
          selectedSlotId: selectedSlotId,
          onSlotTap: onSlotTap,
          spacing: spacing,
        );

        // Stack the two sections when there isn't enough room to sit them
        // side by side comfortably.
        if (constraints.maxWidth < 520) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              cooling,
              SizedBox(height: spacing * 2),
              const _Divider(horizontal: true),
              SizedBox(height: spacing * 2),
              normal,
            ],
          );
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left cooling block: roughly one third of the normal block's
              // width (1 column vs 3), matching the hardware proportions.
              Expanded(flex: coolingColumns, child: cooling),
              SizedBox(width: spacing * 2),
              const _Divider(horizontal: false),
              SizedBox(width: spacing * 2),
              Expanded(flex: normalColumns, child: normal),
            ],
          ),
        );
      },
    );
  }
}

/// The white gap that separates the two physical sections.
class _Divider extends StatelessWidget {
  const _Divider({required this.horizontal});

  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.outlineVariant.withValues(alpha: 0.4);
    return horizontal
        ? Divider(height: 1, thickness: 1, color: color)
        : VerticalDivider(width: 1, thickness: 1, color: color);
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
    required this.childAspectRatio,
    required this.selectedSlotId,
    required this.onSlotTap,
    required this.spacing,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final List<Compartment> slots;
  final int columns;
  final double childAspectRatio;
  final String? selectedSlotId;
  final ValueChanged<String> onSlotTap;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandDark,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        CompartmentGrid(
          slots: slots,
          selectedSlotId: selectedSlotId,
          onSlotTap: onSlotTap,
          crossAxisCount: columns,
          childAspectRatio: childAspectRatio,
          spacing: spacing,
        ),
      ],
    );
  }
}

class CompartmentGrid extends StatelessWidget {
  const CompartmentGrid({
    super.key,
    required this.slots,
    this.selectedSlotId,
    required this.onSlotTap,
    this.crossAxisCount = 5,
    this.childAspectRatio = 1,
    this.spacing = 10,
  });

  final List<Compartment> slots;
  final String? selectedSlotId;
  final ValueChanged<String> onSlotTap;
  final int crossAxisCount;

  /// Cell width / height. 1 = square, < 1 = taller than wide.
  final double childAspectRatio;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = crossAxisCount;
        final cellWidth = (constraints.maxWidth - spacing * (cols - 1)) / cols;
        final cellHeight = cellWidth / childAspectRatio;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: slots.map((slot) {
            return SizedBox(
              width: cellWidth,
              height: cellHeight,
              child: _SlotCell(
                slot: slot,
                isSelected: slot.slotId == selectedSlotId,
                onTap: () => onSlotTap(slot.slotId),
              ),
            );
          }).toList(),
        );
      },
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
