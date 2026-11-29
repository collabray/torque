import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../dialogs/part_form_sheet.dart';
import '../models/part.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/status_pill.dart';

class PartsScreen extends StatelessWidget {
  final AppState state;

  const PartsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final d = state.derive();

    if (state.parts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.inventory_2_outlined, size: 54, color: AppColors.lightMuted),
              const SizedBox(height: 16),
              const Text(
                'No spare parts listed',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'List the parts you cannot run without, how many you hold, and supplier lead times. Torque flags what to reorder and automatically deducts stock when jobs use parts.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => PartFormSheet.show(context, state),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add part'),
              ),
            ],
          ),
        ),
      );
    }

    // Calculate total stock value
    double totalStockVal = 0.0;
    for (final k in state.parts) {
      totalStockVal += k.qty * k.cost;
    }

    final reorderList = state.parts.where((k) => k.isReorder).toList();

    // Sort: reorder first, then alphabetically
    final sortedParts = List<Part>.from(state.parts)..sort((a, b) {
      final ra = a.isReorder ? 0 : 1;
      final rb = b.isReorder ? 0 : 1;
      final diff = ra.compareTo(rb);
      if (diff != 0) return diff;
      return a.name.compareTo(b.name);
    });

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        // Summary & Copy reorder
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Stock value ${state.settings.currency} ${totalStockVal.round()} · ${reorderList.length} ${reorderList.length == 1 ? "part" : "parts"} to reorder',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkMuted : AppColors.lightMuted,
                ),
              ),
            ),
            if (reorderList.isNotEmpty)
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                ),
                onPressed: () {
                  final text = state.reorderText();
                  Clipboard.setData(ClipboardData(text: text));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Reorder list copied to clipboard')),
                  );
                },
                icon: const Icon(Icons.copy, size: 16),
                label: const Text('Copy reorder list', style: TextStyle(fontSize: 12)),
              ),
          ],
        ),
        const SizedBox(height: 12),

        Card(
          clipBehavior: Clip.antiAlias,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sortedParts.length,
            separatorBuilder: (ctx, i) => const Divider(),
            itemBuilder: (ctx, i) {
              final k = sortedParts[i];
              final m = d.machineById[k.machine];
              final isReorder = k.isReorder;

              final stripeColor = isReorder
                  ? (isDark ? AppColors.darkAmber : AppColors.lightAmber)
                  : (isDark ? AppColors.darkGreen : AppColors.lightGreen);

              return InkWell(
                onTap: () => PartFormSheet.show(context, state, part: k),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(width: 5, color: stripeColor),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          k.name,
                                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                                        ),
                                        if (k.critical) ...[
                                          const SizedBox(width: 6),
                                          const StatusPill(text: 'Critical', color: PillColor.red, isSmall: true),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${m != null ? m.name : "Any machine"} · min ${k.min}'
                                      '${k.lead != null ? " · lead ${k.lead} d" : ""}'
                                      '${k.supplier.isNotEmpty ? " · ${k.supplier}" : ""}'
                                      '${k.cost > 0 ? " · ${k.cost.round()} each" : ""}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark ? AppColors.darkMuted : AppColors.lightMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              StatusPill(
                                text: isReorder ? 'Reorder' : 'OK',
                                color: isReorder ? PillColor.amber : PillColor.green,
                              ),
                              const SizedBox(width: 8),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove, size: 18),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                    onPressed: () => state.updatePartQty(k.id, -1),
                                  ),
                                  Text(
                                    '${k.qty}',
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add, size: 18),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                    onPressed: () => state.updatePartQty(k.id, 1),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
