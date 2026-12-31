// Copyright 2026 Traintime PDA Authours, originally by BenderBlog Rodriguez.
// SPDX-License-Identifier: MPL-2.0

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watermeter/generated/translations.g.dart';
import 'package:watermeter/model/xidian_ids/energy.dart';
import 'package:watermeter/page/energy/electricity_average_usage_graph.dart';
import 'package:watermeter/page/energy/electricity_usage_graph.dart';

enum ElectricityTrendTab { history, dailyUsage }

class ElectricityEnergyCard extends StatefulWidget {
  final String metID;
  final ElectricityHistoryInfo meterInfo;
  final List<ElectricityHistoryInfo> historyElectricityInfo;
  final int warningThreshold;

  const ElectricityEnergyCard({
    super.key,
    required this.metID,
    required this.meterInfo,
    required this.historyElectricityInfo,
    this.warningThreshold = -1,
  });

  @override
  State<ElectricityEnergyCard> createState() => ElectricityEnergyCardState();
}

class ElectricityEnergyCardState extends State<ElectricityEnergyCard> {
  late ElectricityTrendTab selectedTab;

  @override
  void initState() {
    super.initState();
    selectedTab =
        widget.historyElectricityInfo.length < 2 &&
            widget.meterInfo.historyInfo.isNotEmpty
        ? ElectricityTrendTab.dailyUsage
        : ElectricityTrendTab.history;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lowWarning =
        widget.warningThreshold >= 0 &&
        widget.meterInfo.remain < widget.warningThreshold;

    final balanceBg = lowWarning ? scheme.errorContainer : scheme.primary;
    final balanceFg = lowWarning ? scheme.onErrorContainer : scheme.onPrimary;

    return Material(
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 上半区：电表余额概览（左右分栏紧凑头部）
          ColoredBox(
            color: balanceBg,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.electric_meter_outlined,
                                  color: balanceFg,
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    context.t.electricity.remainPower,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: balanceFg,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "${context.t.electricity.cacheNotice} "
                              "${DateFormat("yyyy-MM-dd").format(widget.meterInfo.fetchDay)}",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: balanceFg.withValues(alpha: 0.85),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            "${widget.meterInfo.remain}",
                            style: theme.textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: balanceFg,
                              height: 1.05,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "kWh",
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: balanceFg.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (lowWarning) ...[
                    const SizedBox(height: 12),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.error,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        child: Text(
                          context.t.electricity.lowElectricityWarning(
                            threshold: widget.warningThreshold,
                          ),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onError,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // 下半区：表号 + 趋势图表（历史记录 / 平均每日用量）
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 20,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text:
                                    "${context.t.electricity.powerMetidLabel}  ",
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: Colors.grey[600],
                                ),
                              ),
                              TextSpan(
                                text: widget.metID,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.primaryColor,
                                ),
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SegmentedButton<ElectricityTrendTab>(
                  segments: [
                    ButtonSegment<ElectricityTrendTab>(
                      value: ElectricityTrendTab.history,
                      icon: const Icon(Icons.show_chart_rounded, size: 18),
                      label: Text(context.t.electricity.history),
                    ),
                    ButtonSegment<ElectricityTrendTab>(
                      value: ElectricityTrendTab.dailyUsage,
                      icon: const Icon(Icons.bar_chart_rounded, size: 18),
                      label: Text(context.t.electricity.dailyUsage),
                    ),
                  ],
                  selected: {selectedTab},
                  onSelectionChanged: (selection) {
                    setState(() {
                      selectedTab = selection.first;
                    });
                  },
                ),
                const SizedBox(height: 14),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 14,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (selectedTab == ElectricityTrendTab.history) {
                          return ElectricityUsageGraph(
                            graphHeight: 240,
                            graphWidth: constraints.maxWidth,
                            historyElectricityInfo:
                                widget.historyElectricityInfo,
                          );
                        }
                        return ElectricityAverageUsageGraph(
                          graphHeight: 240,
                          graphWidth: constraints.maxWidth,
                          historyElectricityInfo: widget.meterInfo.historyInfo,
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
