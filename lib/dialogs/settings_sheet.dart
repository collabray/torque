import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class SettingsSheet extends StatefulWidget {
  final AppState state;

  const SettingsSheet({super.key, required this.state});

  static Future<void> show(BuildContext context, AppState state) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SettingsSheet(state: state),
    );
  }

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  late TextEditingController _companyCtrl;
  late TextEditingController _currCtrl;
  late TextEditingController _daysCtrl;
  late TextEditingController _hrsCtrl;
  late TextEditingController _dpwCtrl;
  late TextEditingController _lossCtrl;
  late TextEditingController _techsCtrl;

  @override
  void initState() {
    super.initState();
    final s = widget.state.settings;
    _companyCtrl = TextEditingController(text: s.company);
    _currCtrl = TextEditingController(text: s.currency);
    _daysCtrl = TextEditingController(text: s.periodDays.toString());
    _hrsCtrl = TextEditingController(text: s.hoursPerDay.toString());
    _dpwCtrl = TextEditingController(text: s.daysPerWeek.toString());
    _lossCtrl = TextEditingController(text: s.lossPerHour > 0 ? s.lossPerHour.round().toString() : '');
    _techsCtrl = TextEditingController(text: s.techs.join('\n'));
  }

  @override
  void dispose() {
    _companyCtrl.dispose();
    _currCtrl.dispose();
    _daysCtrl.dispose();
    _hrsCtrl.dispose();
    _dpwCtrl.dispose();
    _lossCtrl.dispose();
    _techsCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final company = _companyCtrl.text.trim().isNotEmpty ? _companyCtrl.text.trim() : 'My plant';
    final currency = _currCtrl.text.trim().isNotEmpty ? _currCtrl.text.trim() : 'KES';
    final pDays = (int.tryParse(_daysCtrl.text.trim()) ?? 30).clamp(7, 730);
    final hours = (double.tryParse(_hrsCtrl.text.trim()) ?? 8.0).clamp(1.0, 24.0);
    final dpw = (double.tryParse(_dpwCtrl.text.trim()) ?? 6.0).clamp(1.0, 7.0);
    final loss = (double.tryParse(_lossCtrl.text.trim()) ?? 0.0).clamp(0.0, 100000000.0);
    final techs = _techsCtrl.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final newSettings = AppSettings(
      company: company,
      currency: currency,
      periodDays: pDays,
      hoursPerDay: hours,
      daysPerWeek: dpw,
      lossPerHour: loss,
      techs: techs,
      sample: widget.state.settings.sample,
    );

    widget.state.updateSettings(newSettings);
    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings saved')),
    );
  }

  void _loadSample() {
    widget.state.loadSampleData();
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sample data loaded')),
    );
  }

  void _clearSample() {
    widget.state.clearSampleData();
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sample data cleared')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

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
                const Text(
                  'Settings',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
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
                const Text('Company name', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(controller: _companyCtrl),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Currency', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(controller: _currCtrl, decoration: const InputDecoration(hintText: 'KES')),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Reporting period (days)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(controller: _daysCtrl, keyboardType: TextInputType.number),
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
                          const Text('Hours / day', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(controller: _hrsCtrl, keyboardType: TextInputType.number),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Days / week', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextField(controller: _dpwCtrl, keyboardType: TextInputType.number),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 16),
                  child: Text(
                    'Operating hours and working days set the scheduled hours used for availability and MTBF.',
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                ),

                Text(
                  'Production loss per hour of downtime (${_currCtrl.text})',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _lossCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'e.g. 8000'),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 16),
                  child: Text(
                    'Optional. Estimated lost revenue for each hour of machine stoppage.',
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                ),

                const Text('Technicians (one per line)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(
                  controller: _techsCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(hintText: 'Freelancer A\nFreelancer B'),
                ),
                const SizedBox(height: 24),

                // Sample data management
                const Text('Sample Data Management', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _loadSample,
                      icon: const Icon(Icons.download, size: 18),
                      label: const Text('Load sample data'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _clearSample,
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('Clear sample data'),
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
                  label: const Text('Save settings'),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
