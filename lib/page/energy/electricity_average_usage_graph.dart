// Copyright 2026 Traintime PDA Authours, originally by BenderBlog Rodriguez.
// SPDX-License-Identifier: MPL-2.0

import 'dart:collection';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:watermeter/model/xidian_ids/energy.dart';
import 'package:watermeter/repository/logger.dart';
import 'package:watermeter/generated/translations.g.dart';

class _GraphMetrics {
  static const double tooltipFontSize = 11;
  static const double lineStrokeWidth = 0.8;
  static const axisLabelFontWeight = FontWeight.w400;
  static const double minColumnWidth = 48.0;
  static const double maxBarWidth = 24.0;
  static const double topPadding = 22.0;
  static const double dateAreaHeight = 24.0;
  static const double negativeValueExtraBottom = 18.0;
  static const horizontalLines = 4;
}

/// The usage of one calendar day after meter readings have been merged.
class DailyElectricityUsage {
  final DateTime date;
  final double usage;

  const DailyElectricityUsage({required this.date, required this.usage});

  @override
  bool operator ==(Object other) {
    return other is DailyElectricityUsage &&
        other.date == date &&
        other.usage == usage;
  }

  @override
  int get hashCode => Object.hash(date, usage);

  @override
  String toString() => '{date: $date, usage: $usage}';
}

class ElectricityAverageUsageGraph extends StatefulWidget {
  late final List<DailyElectricityUsage> plotData;
  final double graphWidth;
  final double graphHeight;

  ElectricityAverageUsageGraph({
    super.key,
    required List<MeterInfo> historyElectricityInfo,
    required this.graphWidth,
    this.graphHeight = 240,
  }) {
    final rowsByDay = SplayTreeMap<DateTime, List<MeterInfo>>();
    for (final row in historyElectricityInfo) {
      final day = DateTime(
        row.ReadTime.year,
        row.ReadTime.month,
        row.ReadTime.day,
      );
      rowsByDay.putIfAbsent(day, () => []).add(row);
    }

    final result = <DailyElectricityUsage>[];
    for (final entry in rowsByDay.entries) {
      final uniqueRows = <String, MeterInfo>{};

      for (final row in entry.value) {
        final start = row.StartNum.toDouble();
        final end = row.EndNum.toDouble();
        final usage = row.ReadNum.toDouble();

        if (!start.isFinite || !end.isFinite || !usage.isFinite) {
          continue;
        }

        // The same interval can be returned more than once with a different
        // read timestamp. It must not be counted twice. Negative usage is
        // intentionally kept because it represents a meter-reading
        // correction and offsets the positive reading on the same day.
        final key = '$start|$end|$usage';
        uniqueRows.putIfAbsent(key, () => row);
      }

      if (uniqueRows.isEmpty) continue;

      // Usage is a signed meter delta. A negative row is a correction and
      // must offset the positive rows from the same calendar day.
      final totalUsage = uniqueRows.values.fold<double>(
        0.0,
        (total, row) => total + row.ReadNum.toDouble(),
      );

      result.add(DailyElectricityUsage(date: entry.key, usage: totalUsage));
    }
    plotData = result;

    log.info("[ElectricityWindow][ElectricityUsageGraph] Based on $plotData");
  }

  @override
  State<ElectricityAverageUsageGraph> createState() =>
      ElectricityAverageUsageGraphState();
}

class ElectricityAverageUsageGraphState
    extends State<ElectricityAverageUsageGraph> {
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients &&
          scrollController.position.maxScrollExtent > 0) {
        scrollController.jumpTo(scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    log.info(
      "[ElectricityAverageUsageGraph] Based on plotdata ${widget.plotData}",
    );

    // No rows means there is nothing to draw.
    if (widget.plotData.isEmpty) {
      log.info("[ElectricityAverageUsageGraph] Not enough data, quit!");

      return SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(
            context.t.electricity.notEnoughData,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    final columnWidth = max(
      _GraphMetrics.minColumnWidth,
      widget.graphWidth / widget.plotData.length,
    );
    final canvasWidth = max(
      widget.graphWidth,
      columnWidth * widget.plotData.length,
    );
    final scrollable = canvasWidth > widget.graphWidth + 0.5;

    return SizedBox(
      width: widget.graphWidth,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: const {
            PointerDeviceKind.touch,
            PointerDeviceKind.mouse,
            PointerDeviceKind.trackpad,
            PointerDeviceKind.stylus,
          },
        ),
        child: Scrollbar(
          controller: scrollController,
          thumbVisibility: scrollable,
          child: SingleChildScrollView(
            controller: scrollController,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.only(bottom: scrollable ? 12 : 0),
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size(canvasWidth, widget.graphHeight),
                painter: HistogramPainter(
                  context,
                  plotData: widget.plotData,
                  color: Theme.of(context).colorScheme.primary,
                  columnWidth: columnWidth,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HistogramPainter extends CustomPainter {
  final List<DailyElectricityUsage> plotData;
  final BuildContext context;
  final Color color;
  final double columnWidth;

  late final Paint strokePaint;
  late final Paint fillPaint;

  HistogramPainter(
    this.context, {
    required this.plotData,
    required this.color,
    required this.columnWidth,
  }) {
    fillPaint = Paint()
      ..strokeWidth = _GraphMetrics.lineStrokeWidth
      ..color = color
      ..style = PaintingStyle.fill;
    strokePaint = Paint()
      ..strokeWidth = _GraphMetrics.lineStrokeWidth
      ..style = PaintingStyle.stroke;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scheme = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelSmall!;

    final maxNum = plotData.fold<double>(
      0.0,
      (previous, current) => max(previous, current.usage),
    );
    final minNum = plotData.fold<double>(
      0.0,
      (previous, current) => min(previous, current.usage),
    );
    final hasNegative = minNum < 0;
    final plotTop = _GraphMetrics.topPadding;
    final plotBottom =
        size.height -
        _GraphMetrics.dateAreaHeight -
        (hasNegative ? _GraphMetrics.negativeValueExtraBottom : 0.0);
    final plotHeight = max(1.0, plotBottom - plotTop);
    final range = maxNum - minNum;
    final zeroY = range == 0
        ? plotBottom
        : plotTop + (maxNum / range) * plotHeight;

    for (var i = 0; i <= _GraphMetrics.horizontalLines; ++i) {
      final y = plotTop + plotHeight / _GraphMetrics.horizontalLines * i;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        strokePaint..color = scheme.outlineVariant.withValues(alpha: 0.45),
      );
    }

    canvas.drawLine(
      Offset(0, zeroY),
      Offset(size.width, zeroY),
      strokePaint..color = scheme.outlineVariant.withValues(alpha: 0.85),
    );

    final barWidth = min(_GraphMetrics.maxBarWidth, columnWidth * 0.48);

    for (var i = 0; i < plotData.length; ++i) {
      final item = plotData[i];
      final centerX = columnWidth * (i + 0.5);
      final barHeight = range == 0
          ? 0.0
          : (item.usage.abs() / range) * plotHeight;
      final isNegative = item.usage < 0;

      final barRect = isNegative
          ? Rect.fromLTWH(centerX - barWidth / 2, zeroY, barWidth, barHeight)
          : Rect.fromLTWH(
              centerX - barWidth / 2,
              zeroY - barHeight,
              barWidth,
              barHeight,
            );
      final barRRect = isNegative
          ? RRect.fromRectAndCorners(
              barRect,
              topLeft: const Radius.circular(2),
              topRight: const Radius.circular(2),
              bottomLeft: const Radius.circular(6),
              bottomRight: const Radius.circular(6),
            )
          : RRect.fromRectAndCorners(
              barRect,
              topLeft: const Radius.circular(6),
              topRight: const Radius.circular(6),
              bottomLeft: const Radius.circular(2),
              bottomRight: const Radius.circular(2),
            );
      canvas.drawRRect(
        barRRect,
        fillPaint..color = isNegative ? scheme.error : color,
      );

      final valuePainter = TextPainter(
        text: TextSpan(
          text: item.usage.toStringAsFixed(2),
          style: labelStyle.copyWith(
            fontSize: _GraphMetrics.tooltipFontSize,
            fontWeight: _GraphMetrics.axisLabelFontWeight,
            color: isNegative ? scheme.error : scheme.onSurface,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();
      final valueY = isNegative
          ? zeroY + barHeight + 3
          : zeroY - barHeight - valuePainter.height - 4;
      valuePainter.paint(
        canvas,
        Offset(centerX - valuePainter.width / 2, valueY),
      );

      final datePainter = TextPainter(
        text: TextSpan(
          text: "${item.date.month}.${item.date.day}",
          style: labelStyle.copyWith(
            fontSize: _GraphMetrics.tooltipFontSize,
            fontWeight: _GraphMetrics.axisLabelFontWeight,
            color: scheme.onSurfaceVariant,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();
      datePainter.paint(
        canvas,
        Offset(
          centerX - datePainter.width / 2,
          size.height - _GraphMetrics.dateAreaHeight + 6,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant HistogramPainter oldDelegate) {
    return !listEquals(oldDelegate.plotData, plotData) ||
        oldDelegate.color != color ||
        oldDelegate.columnWidth != columnWidth;
  }
}
