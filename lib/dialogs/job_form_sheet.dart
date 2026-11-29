import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';
import '../models/job.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class JobFormSheet extends StatefulWidget {
  final AppState state;
  final Job? initialJob;
  final String? presetMachineId;
  final String? presetType;
  final String? presetPriority;
  final String? presetStatus;

  const JobFormSheet({
    super.key,
    required this.state,
    this.initialJob,
    this.presetMachineId,
    this.presetType,
    this.presetPriority,
    this.presetStatus,
  });

  static Future<void> show(
    BuildContext context,
    AppState state, {
    Job? job,
    String? presetMachineId,
    String? presetType,
    String? presetPriority,
    String? presetStatus,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => JobFormSheet(
        state: state,
        initialJob: job,
        presetMachineId: presetMachineId,
        presetType: presetType,
        presetPriority: presetPriority,
        presetStatus: presetStatus,
      ),
    );
  }

  @override
  State<JobFormSheet> createState() => _JobFormSheetState();
}

class _JobFormSheetState extends State<JobFormSheet> {
  late String _machineId;
  late String _type;
  late String _priority;
  late String _status;
  late TextEditingController _descCtrl;
  late String _symptom;
  late String _category;
  late TextEditingController _causeCtrl;
  late String _remedy;
  late bool _repeat;
  late TextEditingController _dateCtrl;
  late TextEditingController _techCtrl;
  late TextEditingController _schedCtrl;
  late TextEditingController _doneCtrl;
  late TextEditingController _downCtrl;
  late TextEditingController _partsOtherCtrl;
  late TextEditingController _labourCtrl;
  late TextEditingController _notesCtrl;

  bool _isCompletionOpen = false;
  List<JobPartUsed> _partsUsed = [];

  String? _errMachine;
  String? _errDesc;
  String? _errDate;

  @override
  void initState() {
    super.initState();
    final j = widget.initialJob;
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

    _machineId = j?.machine ?? widget.presetMachineId ?? (widget.state.machines.isNotEmpty ? widget.state.machines.first.id : '');
    _type = j?.type ?? widget.presetType ?? 'Repair';
    _priority = j?.priority ?? widget.presetPriority ?? 'Regular';
    _status = j?.status ?? widget.presetStatus ?? 'Pending';
    _descCtrl = TextEditingController(text: j?.desc ?? '');
    _symptom = j?.sym ?? '';
    _category = j?.cat ?? '';
    _causeCtrl = TextEditingController(text: j?.cause ?? '');
    _remedy = j?.rem ?? '';
    _repeat = j?.repeat ?? false;
    _dateCtrl = TextEditingController(text: j?.date ?? todayStr);
    _techCtrl = TextEditingController(text: j?.tech ?? '');
    _schedCtrl = TextEditingController(text: j?.sched ?? '');
    _doneCtrl = TextEditingController(text: j?.done ?? '');
    _downCtrl = TextEditingController(text: j != null && j.downtime > 0 ? j.downtime.toString() : '');
    _partsOtherCtrl = TextEditingController(text: j != null && j.partsOther > 0 ? j.partsOther.round().toString() : '');
    _labourCtrl = TextEditingController(text: j != null && j.labourCost > 0 ? j.labourCost.round().toString() : '');
    _notesCtrl = TextEditingController(text: j?.notes ?? '');

    _partsUsed = j != null ? List.from(j.partsUsed) : [];
    _isCompletionOpen = _status == 'Completed' || (j != null && j.downtime > 0);
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    _causeCtrl.dispose();
    _dateCtrl.dispose();
    _techCtrl.dispose();
    _schedCtrl.dispose();
    _doneCtrl.dispose();
    _downCtrl.dispose();
    _partsOtherCtrl.dispose();
    _labourCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _addPartRow() {
    final available = widget.state.parts;
    if (available.isEmpty) return;
    setState(() {
      _partsUsed.add(JobPartUsed(
        id: available.first.id,
        name: available.first.name,
        qty: 1,
        cost: available.first.cost,
      ));
    });
  }

  void _markCompleted() {
    final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    setState(() {
      _status = 'Completed';
      if (_doneCtrl.text.isEmpty) {
        _doneCtrl.text = todayStr;
      }
      _isCompletionOpen = true;
    });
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
      _errMachine = _machineId.isEmpty ? 'Choose the machine this job is for.' : null;
      _errDesc = _descCtrl.text.trim().isEmpty ? 'Describe the problem or task.' : null;
      _errDate = _dateCtrl.text.trim().isEmpty ? 'Enter the date.' : null;
    });

    if (_errMachine != null || _errDesc != null || _errDate != null) {
      return;
    }

    final isNew = widget.initialJob == null;
    final id = widget.initialJob?.id ?? 'job_${DateTime.now().millisecondsSinceEpoch}';
    final existingNo = widget.initialJob?.no;
    final nextNo = existingNo ?? (widget.state.jobs.fold<int>(0, (m, x) => x.no > m ? x.no : m) + 1);

    final otherParts = double.tryParse(_partsOtherCtrl.text.trim()) ?? 0.0;
    final labour = double.tryParse(_labourCtrl.text.trim()) ?? 0.0;
    final down = double.tryParse(_downCtrl.text.trim()) ?? 0.0;

    double partsUsedTotal = 0.0;
    for (final p in _partsUsed) {
      partsUsedTotal += p.totalCost;
    }

    final wasStockApplied = widget.initialJob?.stockApplied ?? false;
    final deductStock = !wasStockApplied && _status == 'Completed' && _partsUsed.isNotEmpty;

    final job = Job(
      id: id,
      no: nextNo,
      date: _dateCtrl.text.trim(),
      machine: _machineId,
      type: _type,
      priority: _priority,
      desc: _descCtrl.text.trim(),
      sym: _symptom,
      cat: _category,
      cause: _causeCtrl.text.trim(),
      rem: _remedy,
      repeat: _repeat,
      tech: _techCtrl.text.trim(),
      sched: _schedCtrl.text.trim(),
      status: _status,
      done: _status == 'Completed' && _doneCtrl.text.trim().isEmpty
          ? DateFormat('yyyy-MM-dd').format(DateTime.now())
          : _doneCtrl.text.trim(),
      downtime: down,
      partsUsed: _partsUsed,
      partsOther: otherParts,
      partsCost: partsUsedTotal + otherParts,
      labourCost: labour,
      notes: _notesCtrl.text.trim(),
      stockApplied: wasStockApplied || deductStock,
      pmId: widget.initialJob?.pmId,
      sample: widget.initialJob?.sample ?? false,
    );

    widget.state.putJob(job, deductStock: deductStock);
    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isNew ? '${job.workOrderNo} created' : 'Job updated')),
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this job?'),
        content: Text('Delete ${widget.initialJob?.workOrderNo}? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Keep it'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.lightRed),
            onPressed: () {
              Navigator.of(ctx).pop();
              widget.state.deleteJob(widget.initialJob!.id);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Job deleted')),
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
    final isEdit = widget.initialJob != null;
    final title = isEdit ? widget.initialJob!.workOrderNo : 'New job';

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
                  title,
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

          // Form Body
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // Machine
                const Text('Machine *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _machineId.isNotEmpty ? _machineId : null,
                  decoration: InputDecoration(errorText: _errMachine),
                  hint: const Text('Choose a machine'),
                  items: widget.state.machines.map((m) {
                    return DropdownMenuItem(
                      value: m.id,
                      child: Text('${m.code}  ${m.name}'),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _machineId = val ?? ''),
                ),
                const SizedBox(height: 16),

                // Type & Priority
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: _type,
                            items: AppConstants.types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                            onChanged: (val) => setState(() => _type = val ?? 'Repair'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Priority', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: _priority,
                            items: AppConstants.priorities.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                            onChanged: (val) => setState(() => _priority = val ?? 'Regular'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 16),
                  child: Text(
                    'Target: ${AppConstants.targetDays[_priority] ?? 7} day(s)',
                    style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
                  ),
                ),

                // Problem / task
                const Text('Problem or task *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: _descCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'What happened, or what needs doing.',
                    errorText: _errDesc,
                  ),
                ),
                const SizedBox(height: 16),

                // Symptom & Cause category
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Symptom', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: _symptom.isEmpty ? '' : _symptom,
                            items: [
                              const DropdownMenuItem(value: '', child: Text('Not set')),
                              ...AppConstants.symptoms.map((s) => DropdownMenuItem(value: s, child: Text(s))),
                            ],
                            onChanged: (val) => setState(() => _symptom = val ?? ''),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Cause category', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: _category.isEmpty ? '' : _category,
                            items: [
                              const DropdownMenuItem(value: '', child: Text('Not set')),
                              ...AppConstants.causes.map((c) => DropdownMenuItem(value: c, child: Text(c))),
                            ],
                            onChanged: (val) => setState(() => _category = val ?? ''),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Root cause
                const Text('Root cause (why it happened)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: _causeCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Ask why five times. Torque uses this to find failure patterns.',
                  ),
                ),
                const SizedBox(height: 16),

                // Remedy
                const Text('What was done', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _remedy.isEmpty ? '' : _remedy,
                  items: [
                    const DropdownMenuItem(value: '', child: Text('Not set')),
                    ...AppConstants.remedies.map((r) => DropdownMenuItem(value: r, child: Text(r))),
                  ],
                  onChanged: (val) => setState(() => _remedy = val ?? ''),
                ),
                const SizedBox(height: 12),

                // Repeat fault
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('This is a repeat fault', style: TextStyle(fontSize: 14)),
                  value: _repeat,
                  onChanged: (val) => setState(() => _repeat = val ?? false),
                ),
                const SizedBox(height: 12),

                // Date raised & Status
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Date raised *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _dateCtrl,
                            readOnly: true,
                            onTap: () => _pickDate(_dateCtrl),
                            decoration: InputDecoration(
                              suffixIcon: const Icon(Icons.calendar_today, size: 18),
                              errorText: _errDate,
                            ),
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
                            items: AppConstants.statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                            onChanged: (val) => setState(() => _status = val ?? 'Pending'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Technician & Sched
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Technician', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _techCtrl,
                            decoration: const InputDecoration(hintText: 'Name'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Scheduled for', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _schedCtrl,
                            readOnly: true,
                            onTap: () => _pickDate(_schedCtrl),
                            decoration: const InputDecoration(
                              hintText: 'Optional',
                              suffixIcon: Icon(Icons.calendar_today, size: 18),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Completion Details Accordion
                ExpansionTile(
                  initiallyExpanded: _isCompletionOpen,
                  title: const Text('Completion details', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  childrenPadding: const EdgeInsets.symmetric(vertical: 10),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Date completed', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _doneCtrl,
                                readOnly: true,
                                onTap: () => _pickDate(_doneCtrl),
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
                              const Text('Machine downtime (h)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _downCtrl,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: const InputDecoration(hintText: '0.0'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Parts from stock
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Spare parts used from stock', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 8),
                        ..._partsUsed.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final pu = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: DropdownButtonFormField<String>(
                                    value: pu.id,
                                    isExpanded: true,
                                    items: widget.state.parts.map((k) {
                                      return DropdownMenuItem(
                                        value: k.id,
                                        child: Text('${k.name} (${k.qty} in stock)', overflow: TextOverflow.ellipsis),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val == null) return;
                                      final p = widget.state.parts.firstWhere((e) => e.id == val);
                                      setState(() {
                                        _partsUsed[idx] = JobPartUsed(
                                          id: p.id,
                                          name: p.name,
                                          qty: pu.qty,
                                          cost: p.cost,
                                        );
                                      });
                                    },
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 60,
                                  child: TextFormField(
                                    initialValue: pu.qty.toString(),
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 10)),
                                    onChanged: (val) {
                                      final q = int.tryParse(val) ?? 1;
                                      _partsUsed[idx] = JobPartUsed(
                                        id: pu.id,
                                        name: pu.name,
                                        qty: q > 0 ? q : 1,
                                        cost: pu.cost,
                                      );
                                    },
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 20),
                                  onPressed: () {
                                    setState(() => _partsUsed.removeAt(idx));
                                  },
                                ),
                              ],
                            ),
                          );
                        }),
                        OutlinedButton.icon(
                          onPressed: _addPartRow,
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Add a part from stock'),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'When completed, these come off your stock automatically.',
                          style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkMuted : AppColors.lightMuted),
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
                              Text('Other parts (${widget.state.settings.currency})', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _partsOtherCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(hintText: '0'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Labour cost (${widget.state.settings.currency})', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _labourCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(hintText: '0'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    const Text('Notes and findings', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _notesCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(hintText: 'Details, findings or parts info'),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),

          // Footer Action Bar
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
                if (_status != 'Completed')
                  OutlinedButton(
                    onPressed: _markCompleted,
                    child: const Text('Mark completed'),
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
