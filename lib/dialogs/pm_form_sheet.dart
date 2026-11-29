import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';
import '../models/pm_task.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'pm_done_sheet.dart';

class PmFormSheet extends StatefulWidget {
  final AppState state;
  final PmTask? initialTask;
  final String? presetMachineId;

  const PmFormSheet({
    super.key,
    required this.state,
    this.initialTask,
    this.presetMachineId,
  });

  static Future<void> show(
    BuildContext context,
    AppState state, {
    PmTask? task,
    String? presetMachineId,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => PmFormSheet(
        state: state,
        initialTask: task,
        presetMachineId: presetMachineId,
      ),
    );
  }

  @override
  State<PmFormSheet> createState() => _PmFormSheetState();
}

class _PmFormSheetState extends State<PmFormSheet> {
  late String _machineId;
  late TextEditingController _taskCtrl;
  late String _freq;
  late TextEditingController _lastCtrl;
  late TextEditingController _techCtrl;
  late TextEditingController _insCtrl;

  String? _errMachine;
  String? _errTask;

  @override
  void initState() {
    super.initState();
    final p = widget.initialTask;
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

    _machineId = p?.machine ?? widget.presetMachineId ?? (widget.state.machines.isNotEmpty ? widget.state.machines.first.id : '');
    _taskCtrl = TextEditingController(text: p?.task ?? '');
    _freq = p?.freq ?? 'Monthly';
    _lastCtrl = TextEditingController(text: p?.last ?? todayStr);
    _techCtrl = TextEditingController(text: p?.tech ?? '');
    _insCtrl = TextEditingController(text: p?.instructions ?? '');
  }

  @override
  void dispose() {
    _taskCtrl.dispose();
    _lastCtrl.dispose();
    _techCtrl.dispose();
    _insCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final cur = DateTime.tryParse(ctrl.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: cur,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      ctrl.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  void _save() {
    setState(() {
      _errMachine = _machineId.isEmpty ? 'Choose the machine.' : null;
      _errTask = _taskCtrl.text.trim().isEmpty ? 'Describe the task.' : null;
    });

    if (_errMachine != null || _errTask != null) return;

    final isNew = widget.initialTask == null;
    final id = widget.initialTask?.id ?? 'pm_${DateTime.now().millisecondsSinceEpoch}';

    final task = PmTask(
      id: id,
      machine: _machineId,
      task: _taskCtrl.text.trim(),
      freq: _freq,
      last: _lastCtrl.text.trim(),
      tech: _techCtrl.text.trim(),
      instructions: _insCtrl.text.trim(),
      sample: widget.initialTask?.sample ?? false,
    );

    widget.state.putPmTask(task);
    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isNew ? 'Task added' : 'Task updated')),
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this task?'),
        content: Text('Delete "${widget.initialTask?.task}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Keep it'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.lightRed),
            onPressed: () {
              Navigator.of(ctx).pop();
              widget.state.deletePmTask(widget.initialTask!.id);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Task deleted')),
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
    final isEdit = widget.initialTask != null;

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
                  isEdit ? 'Edit PM task' : 'New PM task',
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
                const Text('Machine *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _machineId.isNotEmpty ? _machineId : null,
                  decoration: InputDecoration(errorText: _errMachine),
                  hint: const Text('Choose a machine'),
                  items: widget.state.machines.map((m) {
                    return DropdownMenuItem(value: m.id, child: Text('${m.code}  ${m.name}'));
                  }).toList(),
                  onChanged: (val) => setState(() => _machineId = val ?? ''),
                ),
                const SizedBox(height: 16),

                const Text('Task: what to check or do *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: _taskCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'e.g. Lubricate chains and cylinders',
                    errorText: _errTask,
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('How often', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: _freq,
                            items: AppConstants.frequencies.keys.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
                            onChanged: (val) => setState(() => _freq = val ?? 'Monthly'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Last done', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _lastCtrl,
                            readOnly: true,
                            onTap: () => _pickDate(_lastCtrl),
                            decoration: const InputDecoration(suffixIcon: Icon(Icons.calendar_today, size: 18)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                const Text('Who does it', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(controller: _techCtrl, decoration: const InputDecoration(hintText: 'Technician name')),
                const SizedBox(height: 16),

                const Text('Checklist or instructions', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: _insCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Steps, settings, or what to look for'),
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
                const SizedBox(width: 8),
                if (isEdit)
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      PmDoneSheet.show(context, widget.state, widget.initialTask!);
                    },
                    icon: const Icon(Icons.done_all, size: 18),
                    label: const Text('Mark done'),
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
