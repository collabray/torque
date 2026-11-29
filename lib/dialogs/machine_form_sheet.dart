import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';
import '../models/machine.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class MachineFormSheet extends StatefulWidget {
  final AppState state;
  final Machine? initialMachine;

  const MachineFormSheet({
    super.key,
    required this.state,
    this.initialMachine,
  });

  static Future<void> show(BuildContext context, AppState state, {Machine? machine}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MachineFormSheet(
        state: state,
        initialMachine: machine,
      ),
    );
  }

  @override
  State<MachineFormSheet> createState() => _MachineFormSheetState();
}

class _MachineFormSheetState extends State<MachineFormSheet> {
  late TextEditingController _codeCtrl;
  late TextEditingController _nameCtrl;
  late String _crit;
  late String _category;
  late String _status;
  late TextEditingController _makeCtrl;
  late TextEditingController _modelCtrl;
  late TextEditingController _serialCtrl;
  late TextEditingController _yearCtrl;
  late TextEditingController _locCtrl;
  late TextEditingController _powerCtrl;
  late TextEditingController _pdateCtrl;
  late TextEditingController _warrCtrl;
  late TextEditingController _pcostCtrl;
  late TextEditingController _rcostCtrl;
  late TextEditingController _lifeCtrl;
  late TextEditingController _supCtrl;
  late TextEditingController _supcCtrl;
  late TextEditingController _docNoteCtrl;
  late TextEditingController _notesCtrl;

  String? _errName;

  @override
  void initState() {
    super.initState();
    final m = widget.initialMachine;
    final nextCode = 'E${(widget.state.machines.length + 1).toString().padLeft(2, '0')}';

    _codeCtrl = TextEditingController(text: m?.code ?? nextCode);
    _nameCtrl = TextEditingController(text: m?.name ?? '');
    _crit = m?.crit ?? 'B';
    _category = m?.category ?? (AppConstants.machineCategories.first);
    _status = m?.status ?? 'Running';
    _makeCtrl = TextEditingController(text: m?.make ?? '');
    _modelCtrl = TextEditingController(text: m?.model ?? '');
    _serialCtrl = TextEditingController(text: m?.serial ?? '');
    _yearCtrl = TextEditingController(text: m?.year ?? '');
    _locCtrl = TextEditingController(text: m?.location ?? '');
    _powerCtrl = TextEditingController(text: m?.power ?? '');
    _pdateCtrl = TextEditingController(text: m?.purchaseDate ?? '');
    _warrCtrl = TextEditingController(text: m?.warrantyEnd ?? '');
    _pcostCtrl = TextEditingController(text: m != null && m.purchaseCost > 0 ? m.purchaseCost.round().toString() : '');
    _rcostCtrl = TextEditingController(text: m != null && m.replaceCost > 0 ? m.replaceCost.round().toString() : '');
    _lifeCtrl = TextEditingController(text: m != null && m.lifeYears > 0 ? m.lifeYears.round().toString() : '');
    _supCtrl = TextEditingController(text: m?.supplier ?? '');
    _supcCtrl = TextEditingController(text: m?.supplierContact ?? '');
    _docNoteCtrl = TextEditingController(text: m?.docNote ?? '');
    _notesCtrl = TextEditingController(text: m?.notes ?? '');
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _makeCtrl.dispose();
    _modelCtrl.dispose();
    _serialCtrl.dispose();
    _yearCtrl.dispose();
    _locCtrl.dispose();
    _powerCtrl.dispose();
    _pdateCtrl.dispose();
    _warrCtrl.dispose();
    _pcostCtrl.dispose();
    _rcostCtrl.dispose();
    _lifeCtrl.dispose();
    _supCtrl.dispose();
    _supcCtrl.dispose();
    _docNoteCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final cur = DateTime.tryParse(ctrl.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: cur,
      firstDate: DateTime(1980),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      ctrl.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  void _save() {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _errName = 'Enter the machine name.');
      return;
    }

    final isNew = widget.initialMachine == null;
    final id = widget.initialMachine?.id ?? 'm_${DateTime.now().millisecondsSinceEpoch}';

    final machine = Machine(
      id: id,
      code: _codeCtrl.text.trim().isNotEmpty ? _codeCtrl.text.trim() : 'E00',
      name: _nameCtrl.text.trim(),
      crit: _crit,
      category: _category,
      status: _status,
      make: _makeCtrl.text.trim(),
      model: _modelCtrl.text.trim(),
      serial: _serialCtrl.text.trim(),
      year: _yearCtrl.text.trim(),
      location: _locCtrl.text.trim(),
      power: _powerCtrl.text.trim(),
      purchaseDate: _pdateCtrl.text.trim(),
      warrantyEnd: _warrCtrl.text.trim(),
      purchaseCost: double.tryParse(_pcostCtrl.text.trim()) ?? 0.0,
      replaceCost: double.tryParse(_rcostCtrl.text.trim()) ?? 0.0,
      lifeYears: double.tryParse(_lifeCtrl.text.trim()) ?? 0.0,
      supplier: _supCtrl.text.trim(),
      supplierContact: _supcCtrl.text.trim(),
      docNote: _docNoteCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      docs: widget.initialMachine?.docs ?? const {},
      sample: widget.initialMachine?.sample ?? false,
    );

    widget.state.putMachine(machine);
    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isNew ? 'Machine registered' : 'Machine updated')),
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this machine?'),
        content: Text('Delete ${widget.initialMachine?.name}? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Keep it'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.lightRed),
            onPressed: () {
              Navigator.of(ctx).pop();
              widget.state.deleteMachine(widget.initialMachine!.id);
              Navigator.of(context).pop();
              if (widget.state.currentRoute == 'machine') {
                widget.state.navigateTo('machines');
              }
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Machine deleted')),
              );
            },
            child: const Text('Yes, delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEdit = widget.initialMachine != null;

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
            child: Row(
              children: [
                Text(
                  isEdit ? 'Edit machine' : 'Register machine',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(),

          // Body
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // Machine ID & Criticality
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Machine ID', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _codeCtrl,
                            decoration: const InputDecoration(hintText: 'E01'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Criticality', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: _crit,
                            items: AppConstants.criticalities.map((c) {
                              return DropdownMenuItem(
                                value: c,
                                child: Text('Class $c'),
                              );
                            }).toList(),
                            onChanged: (val) => setState(() => _crit = val ?? 'B'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Name
                const Text('Machine name *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    hintText: 'Offset press',
                    errorText: _errName,
                  ),
                ),
                const SizedBox(height: 16),

                // Category & Status
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Category', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: _category,
                            items: AppConstants.machineCategories.map((c) => DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis))).toList(),
                            onChanged: (val) => setState(() => _category = val ?? 'Printing'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Status', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: _status,
                            items: AppConstants.machineStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                            onChanged: (val) => setState(() => _status = val ?? 'Running'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Make & Model
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Manufacturer', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(controller: _makeCtrl),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Model', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(controller: _modelCtrl),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Serial & Year
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Serial number', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(controller: _serialCtrl),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Year made', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _yearCtrl,
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Location & Power
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Location in plant', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(controller: _locCtrl),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Rated power', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(controller: _powerCtrl, decoration: const InputDecoration(hintText: '45 kW')),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Cost, age and warranty Accordion
                ExpansionTile(
                  initiallyExpanded: true,
                  title: const Text('Cost, age and warranty', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  childrenPadding: const EdgeInsets.symmetric(vertical: 10),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Date purchased', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _pdateCtrl,
                                readOnly: true,
                                onTap: () => _pickDate(_pdateCtrl),
                                decoration: const InputDecoration(suffixIcon: Icon(Icons.calendar_today, size: 18)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Warranty ends', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _warrCtrl,
                                readOnly: true,
                                onTap: () => _pickDate(_warrCtrl),
                                decoration: const InputDecoration(suffixIcon: Icon(Icons.calendar_today, size: 18)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Purchase cost (${widget.state.settings.currency})', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _pcostCtrl,
                                keyboardType: TextInputType.number,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Cost to replace today (${widget.state.settings.currency})', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _rcostCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(hintText: 'For repair/replace check'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    const Text('Expected life (years)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _lifeCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: 'e.g. 15'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Supplier & notes Accordion
                ExpansionTile(
                  title: const Text('Supplier and notes', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  childrenPadding: const EdgeInsets.symmetric(vertical: 10),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Supplier / service agent', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              const SizedBox(height: 6),
                              TextField(controller: _supCtrl),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Supplier contact', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              const SizedBox(height: 6),
                              TextField(controller: _supcCtrl),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    const Text('Where manuals & drawings are kept', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(controller: _docNoteCtrl, decoration: const InputDecoration(hintText: 'e.g. Office cabinet, shelf 2')),
                    const SizedBox(height: 16),

                    const Text('Notes', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(controller: _notesCtrl, maxLines: 2),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),

          // Footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              border: Border(top: BorderSide(color: isDark ? AppColors.darkLine : AppColors.lightLine)),
            ),
            child: Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Save'),
                ),
                const Spacer(),
                if (isEdit)
                  TextButton(
                    onPressed: _confirmDelete,
                    style: TextButton.styleFrom(foregroundColor: AppColors.lightRed),
                    child: const Text('Delete'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
