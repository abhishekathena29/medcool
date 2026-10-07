import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:medcool/core/constants/app_colors.dart';
import 'package:medcool/core/models/medicine.dart';
import 'package:medcool/features/inventory/provider/inventory_provider.dart';
import 'package:provider/provider.dart';

enum _PanelMode { list, form }

/// Opens the compartment's medicines in a popup: a centred dialog on wide
/// screens, a bottom sheet on phones.
Future<void> showCompartmentSheet(
  BuildContext context, {
  required String slotId,
  bool compact = false,
}) {
  Widget content(BuildContext context) => Consumer<InventoryProvider>(
    builder: (context, provider, _) => MedicineSlotPanel(
      slotId: slotId,
      medicines: provider.medicinesForSlot(slotId),
      compact: compact,
    ),
  );

  if (compact) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(child: content(context)),
      ),
    );
  }

  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(child: content(context)),
      ),
    ),
  );
}

/// Display name for a compartment id.
String compartmentTitle(String slotId) =>
    slotId.startsWith('C') ? 'Cooling compartment' : 'Compartment $slotId';

class MedicineSlotPanel extends StatefulWidget {
  const MedicineSlotPanel({
    super.key,
    required this.slotId,
    required this.medicines,
    this.compact = false,
  });

  final String slotId;
  final List<Medicine> medicines;
  final bool compact;

  @override
  State<MedicineSlotPanel> createState() => _MedicineSlotPanelState();
}

class _MedicineSlotPanelState extends State<MedicineSlotPanel> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _batchController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  MedicineType _type = MedicineType.injectable;
  StorageZone _zone = StorageZone.low;
  DateTime _expiry = DateTime.now().add(const Duration(days: 90));
  _PanelMode _mode = _PanelMode.list;
  String? _editingId;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _mode = widget.medicines.isEmpty ? _PanelMode.form : _PanelMode.list;
    _resetDraft();
  }

  @override
  void didUpdateWidget(covariant MedicineSlotPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slotId != widget.slotId) {
      // A different compartment was selected: empty -> form, filled -> list.
      _editingId = null;
      _resetDraft();
      _mode = widget.medicines.isEmpty ? _PanelMode.form : _PanelMode.list;
      _error = null;
    } else if (widget.medicines.isEmpty &&
        _mode == _PanelMode.list &&
        oldWidget.medicines.isNotEmpty) {
      // Last medicine removed from this slot: drop back to the add form.
      _editingId = null;
      _resetDraft();
      _mode = _PanelMode.form;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subtitleController.dispose();
    _batchController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _resetDraft() {
    _nameController.text = '';
    _subtitleController.text = '';
    _batchController.text = '';
    _quantityController.text = '1';
    _type = MedicineType.injectable;
    // Default the zone to match the compartment's section: cooling slots (C…)
    // start in the Low cold zone, normal slots default to Ambient.
    _zone = widget.slotId.startsWith('C')
        ? StorageZone.low
        : StorageZone.ambient;
    _expiry = DateTime.now().add(const Duration(days: 90));
    _error = null;
  }

  void _startAdd() {
    setState(() {
      _editingId = null;
      _resetDraft();
      _mode = _PanelMode.form;
    });
  }

  void _startEdit(Medicine medicine) {
    setState(() {
      _editingId = medicine.id;
      _nameController.text = medicine.name;
      _subtitleController.text = medicine.subtitle ?? '';
      _batchController.text = medicine.batchNumber ?? '';
      _quantityController.text = '${medicine.quantity}';
      _type = medicine.type;
      _zone = medicine.zone;
      _expiry = medicine.expirationDate;
      _error = null;
      _mode = _PanelMode.form;
    });
  }

  void _close() => Navigator.of(context).maybePop();

  void _cancelForm() {
    if (widget.medicines.isEmpty) {
      _close();
      return;
    }
    setState(() {
      _editingId = null;
      _resetDraft();
      _mode = _PanelMode.list;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      initialDate: _expiry,
    );
    if (picked != null) {
      setState(() => _expiry = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      await context.read<InventoryProvider>().saveMedicine(
        slotId: widget.slotId,
        medicineId: _editingId,
        name: _nameController.text,
        type: _type,
        zone: _zone,
        expirationDate: _expiry,
        quantity: int.tryParse(_quantityController.text.trim()) ?? 1,
        batchNumber: _batchController.text,
        subtitle: _subtitleController.text,
      );
      if (mounted) {
        setState(() {
          _editingId = null;
          _resetDraft();
          _mode = _PanelMode.list;
        });
      }
    } catch (error) {
      _error = error.toString();
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _confirmDelete(Medicine medicine) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove medicine?'),
        content: Text(
          'Remove "${medicine.name}" from compartment ${widget.slotId}? '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<InventoryProvider>().deleteMedicine(medicine.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: _mode == _PanelMode.form
          ? _buildForm(context)
          : _buildList(context),
    );
  }

  // ---------------------------------------------------------------------------
  // List of medicines stored in this compartment
  // ---------------------------------------------------------------------------
  Widget _buildList(BuildContext context) {
    final medicines = widget.medicines;
    return Padding(
      key: ValueKey('list_${widget.slotId}_${medicines.length}'),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _SlotBadge(slotId: widget.slotId),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      compartmentTitle(widget.slotId),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${medicines.length} '
                      '${medicines.length == 1 ? 'medicine' : 'medicines'} stored',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Close',
                onPressed: _close,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ...medicines.map(
            (medicine) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _MedicineCard(
                medicine: medicine,
                onEdit: () => _startEdit(medicine),
                onDelete: () => _confirmDelete(medicine),
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _startAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add medicine'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.brandDark,
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(
                  color: AppColors.brandDark.withValues(alpha: 0.4),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Add / edit form
  // ---------------------------------------------------------------------------
  Widget _buildForm(BuildContext context) {
    final isEditing = _editingId != null;
    final canCancel = widget.medicines.isNotEmpty;
    return Padding(
      key: ValueKey('form_${widget.slotId}_${_editingId ?? 'new'}'),
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _SlotBadge(slotId: widget.slotId),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEditing ? 'Edit medicine' : 'Add medicine',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        compartmentTitle(widget.slotId),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: _close,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _Field(controller: _nameController, label: 'Medicine Name'),
            const SizedBox(height: 14),
            _Field(
              controller: _subtitleController,
              label: 'Notes / Subtitle',
              required: false,
            ),
            const SizedBox(height: 14),
            _responsivePair(
              _DropdownField<MedicineType>(
                label: 'Medicine Type',
                value: _type,
                items: MedicineType.values,
                itemLabel: _medicineTypeLabel,
                onChanged: (value) => setState(() => _type = value!),
              ),
              _DropdownField<StorageZone>(
                label: 'Storage Zone',
                value: _zone,
                items: StorageZone.values,
                itemLabel: _storageZoneLabel,
                onChanged: (value) => setState(() => _zone = value!),
              ),
            ),
            const SizedBox(height: 14),
            _responsivePair(
              _Field(
                controller: _batchController,
                label: 'Batch Number',
                required: false,
              ),
              _Field(
                controller: _quantityController,
                label: 'Quantity',
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Expiry: ${DateFormat('dd MMM yyyy').format(_expiry)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const Icon(Icons.edit_calendar_outlined, size: 18),
                  ],
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Text(
                _error!,
                style: const TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSaving ? null : _cancelForm,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(canCancel ? 'Back' : 'Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandDark,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(isEditing ? 'Save changes' : 'Save medicine'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _responsivePair(Widget a, Widget b) {
    if (widget.compact) {
      return Column(children: [a, const SizedBox(height: 14), b]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: a),
        const SizedBox(width: 14),
        Expanded(child: b),
      ],
    );
  }
}

String _medicineTypeLabel(MedicineType type) {
  switch (type) {
    case MedicineType.injectable:
      return 'Injectable';
    case MedicineType.oralTablet:
      return 'Oral Tablet';
    case MedicineType.topicalGel:
      return 'Topical Gel';
    case MedicineType.inhalation:
      return 'Inhalation';
    case MedicineType.ophthalmic:
      return 'Ophthalmic';
    case MedicineType.capsule:
      return 'Capsule';
    case MedicineType.syrup:
      return 'Syrup';
  }
}

String _storageZoneLabel(StorageZone zone) {
  switch (zone) {
    case StorageZone.vLow:
      return 'V-Low (-80 to -60°C)';
    case StorageZone.low:
      return 'Low (2 to 8°C)';
    case StorageZone.ambient:
      return 'Ambient (15 to 25°C)';
  }
}

Color _zoneColor(StorageZone zone) {
  switch (zone) {
    case StorageZone.vLow:
      return AppColors.zoneVLow;
    case StorageZone.low:
      return AppColors.zoneLow;
    case StorageZone.ambient:
      return AppColors.zoneAmbient;
  }
}

IconData _typeIcon(MedicineType type) {
  switch (type) {
    case MedicineType.injectable:
      return Icons.vaccines_outlined;
    case MedicineType.oralTablet:
    case MedicineType.capsule:
      return Icons.medication_outlined;
    case MedicineType.topicalGel:
      return Icons.sanitizer_outlined;
    case MedicineType.inhalation:
      return Icons.air_outlined;
    case MedicineType.ophthalmic:
      return Icons.remove_red_eye_outlined;
    case MedicineType.syrup:
      return Icons.local_drink_outlined;
  }
}

Color _statusColor(StockStatus status) {
  switch (status) {
    case StockStatus.inStock:
      return AppColors.zoneLow;
    case StockStatus.lowStock:
      return AppColors.accent;
    case StockStatus.expiringSoon:
      return AppColors.secondary;
    case StockStatus.expired:
      return AppColors.error;
  }
}

class _SlotBadge extends StatelessWidget {
  const _SlotBadge({required this.slotId});

  final String slotId;

  @override
  Widget build(BuildContext context) {
    final isCooling = slotId.startsWith('C');
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isCooling ? AppColors.zoneVLowSoft : AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: isCooling
          ? const Icon(Icons.ac_unit_rounded, color: AppColors.zoneVLow)
          : Text(
              slotId,
              style: const TextStyle(
                color: AppColors.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}

class _MedicineCard extends StatelessWidget {
  const _MedicineCard({
    required this.medicine,
    required this.onEdit,
    required this.onDelete,
  });

  final Medicine medicine;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final zoneColor = _zoneColor(medicine.zone);
    final statusColor = _statusColor(medicine.status);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFBFB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: zoneColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_typeIcon(medicine.type), color: zoneColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      medicine.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      medicine.subtitle?.isNotEmpty == true
                          ? medicine.subtitle!
                          : medicine.typeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              _IconAction(icon: Icons.edit_outlined, onTap: onEdit),
              _IconAction(
                icon: Icons.delete_outline,
                color: AppColors.error,
                onTap: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Tag(
                label: medicine.statusLabel,
                color: statusColor,
                filled: true,
              ),
              _Tag(
                label: '${medicine.quantity} ${medicine.unitLabel ?? 'units'}',
                color: AppColors.brandMid,
              ),
              _Tag(label: medicine.zoneLabel, color: zoneColor),
              _Tag(
                label:
                    'Exp ${DateFormat('dd MMM yy').format(medicine.expirationDate)}',
                color: AppColors.onSurfaceVariant,
              ),
              if (medicine.batchNumber?.isNotEmpty == true)
                _Tag(
                  label: 'Batch ${medicine.batchNumber}',
                  color: AppColors.onSurfaceVariant,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  const _IconAction({required this.icon, required this.onTap, this.color});

  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, size: 20, color: color ?? AppColors.onSurfaceVariant),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color, this.filled = false});

  final String label;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: filled
            ? color.withValues(alpha: 0.14)
            : color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    this.keyboardType,
    this.required = true,
  });

  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: keyboardType == TextInputType.number
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      validator: (value) {
        if (!required) return null;
        if (value == null || value.trim().isEmpty) {
          return '$label is required';
        }
        if (keyboardType == TextInputType.number &&
            (int.tryParse(value.trim()) == null ||
                int.parse(value.trim()) < 1)) {
          return 'Enter a valid quantity';
        }
        return null;
      },
      decoration: InputDecoration(labelText: label),
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> items;
  final String Function(T item) itemLabel;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      items: items
          .map(
            (item) => DropdownMenuItem<T>(
              value: item,
              child: Text(itemLabel(item), overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: onChanged,
      decoration: InputDecoration(labelText: label),
    );
  }
}
