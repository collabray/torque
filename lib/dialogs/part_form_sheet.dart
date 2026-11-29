import 'package:flutter/material.dart';
import '../models/part.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class PartFormSheet extends StatefulWidget {
  final AppState state;
  final Part? initialPart;
  final String? presetMachineId;

  const PartFormSheet({
    super.key,
    required this.state,
    this.initialPart,
    this.presetMachineId,
  });

  static Future<void> show(
    BuildContext context,
    AppState state, {
    Part? part,
    String? presetMachineId,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => PartFormSheet(
        state: state,
        initialPart: part,
        presetMachineId: presetMachineId,
      ),
    );
  }

  @override
  State<PartFormSheet> createState() => _PartFormSheetState();
}

class _PartFormSheetState extends State<PartFormSheet> {
  late TextEditingController _nameCtrl;
  late String _machineId;
  late bool _critical;
  late TextEditingController _qtyCtrl;
  late TextEditingController _minCtrl;
  late TextEditingController _leadCtrl;
  late TextEditingController _costCtrl;
  late TextEditingController _supCtrl;
  late TextEditingController _locCtrl;

  String? _errName;

  @override
  void initState() {
    super.initState();
    final p = widget.initialPart;

    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _machineId = p?.machine ?? widget.presetMachineId ?? '';
    _critical = p?.critical ?? false;
    _qtyCtrl = TextEditingController(text: p != null ? p.qty.toString() : '1');
    _minCtrl = TextEditingController(text: p != null ? p.min.toString() : '1');
    _leadCtrl = TextEditingController(text: p != null && p.lead != null ? p.lead.toString() : '');
    _costCtrl = TextEditingController(text: p != null && p.cost > 0 ? p.cost.round().toString() : '');
    _supCtrl = TextEditingController(text: p?.supplier ?? '');
    _locCtrl = TextEditingController(text: p?.loc ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    _minCtrl.dispose();
    _leadCtrl.dispose();
    _costCtrl.dispose();
    _supCtrl.dispose();
    _locCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _errName = 'Enter the part name.');
      return;
    }

    final isNew = widget.initialPart == null;
    final id = widget.initialPart?.id ?? 'part_${DateTime.now().millisecondsSinceEpoch}';

    final part = Part(
      id: id,
      name: _nameCtrl.text.trim(),
      machine: _machineId,
      critical: _critical,
      qty: int.tryParse(_qtyCtrl.text.trim()) ?? 0,
      min: int.tryParse(_minCtrl.text.trim()) ?? 0,
      lead: int.tryParse(_leadCtrl.text.trim()),
      cost: double.tryParse(_costCtrl.text.trim()) ?? 0.0,
      supplier: _supCtrl.text.trim(),
      loc: _locCtrl.text.trim(),
      sample: widget.initialPart?.sample ?? false,
    );

    widget.state.putPart(part);
    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isNew ? 'Part added' : 'Part updated')),
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this part?'),
        content: Text('Delete "${widget.initialPart?.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Keep it'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.lightRed),
            onPressed: () {
              Navigator.of(ctx).pop();
              widget.state.deletePart(widget.initialPart!.id);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Part deleted')),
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
    final isEdit = widget.initialPart != null;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
            child: Row(
              children: [
                Text(
                  isEdit ? 'Edit part' : 'New part',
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
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                const Text('Part *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    hintText: 'e.g. Feeder suction cups',
                    errorText: _errName,
                  ),
                ),
                const SizedBox(height: 16),

                const Text('Used on', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _machineId,
                  items: [
                    const DropdownMenuItem(value: '', child: Text('Any machine')),
                    ...widget.state.machines.map((m) {
                      return DropdownMenuItem(value: m.id, child: Text('${m.code}  ${m.name}'));
                    }),
                  ],
                  onChanged: (val) => setState(() => _machineId = val ?? ''),
                ),
                const SizedBox(height: 12),

                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('Critical part: the machine stops without it', style: TextStyle(fontSize: 14)),
                  value: _critical,
                  onChanged: (val) => setState(() => _critical = val ?? false),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('In stock', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(controller: _qtyCtrl, keyboardType: TextInputType.number),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Minimum to keep', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(controller: _minCtrl, keyboardType: TextInputType.number),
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
                          const Text('Lead time (days)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(controller: _leadCtrl, keyboardType: TextInputType.number),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Unit cost (${widget.state.settings.currency})', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(controller: _costCtrl, keyboardType: TextInputType.number),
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
                          const Text('Supplier', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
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
                          const Text('Shelf or location', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(controller: _locCtrl),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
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
