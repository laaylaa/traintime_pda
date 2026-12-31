// Copyright 2023-2025 BenderBlog Rodriguez and contributors
// Copyright 2025 Traintime PDA authors.
// SPDX-License-Identifier: MPL-2.0

import 'package:material_ui/material_ui.dart';
import 'package:signals/signals_flutter.dart';
import 'package:watermeter/controller/energy_controller.dart';
import 'package:watermeter/generated/translations.g.dart';
import 'package:watermeter/page/energy/electricity_energy_card.dart';
import 'package:watermeter/page/energy/energy_ready_view.dart';
import 'package:watermeter/page/energy/energy_status_card.dart';
import 'package:watermeter/page/energy/water_energy_card.dart';
import 'package:watermeter/page/public_widget/cache_alerter.dart';

class ElectricityWindow extends StatelessWidget {
  const ElectricityWindow({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SignalBuilder(
      builder: (context) {
        final controller = EnergyController.i;
        final state = controller.energyInfoStateSignal.value;
        final displayInfo = controller.displayEnergyInfo.value;
        final warningThreshold = controller.electricityWarning.value;
        final isLoading = state.isLoading;
        final hasError = state is AsyncError;
        final isFromCache = controller.isEnergyInfoFromCache.value;
        final fetchTime = controller.energyInfoFetchTime.value;
        final cacheHintKey = controller.energyInfoCacheHintKey.value;

        return Scaffold(
          appBar: AppBar(
            title: Text(context.t.electricity.title),
            actions: [
              IconButton(
                onPressed: isLoading ? null : controller.refreshElectricityInfo,
                icon: const Icon(Icons.refresh),
                tooltip: context.t.electricity.update,
              ),
            ],
          ),
          body: ElectricityReadyView(
            notices: [
              if (displayInfo != null && isLoading)
                const LinearProgressIndicator(),
              if (displayInfo != null && hasError)
                Container(
                  width: double.infinity,
                  color: scheme.errorContainer,
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 16,
                  ),
                  child: Text(
                    context.t.electricity.fetchError,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: scheme.onErrorContainer,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              if (isFromCache && fetchTime != null)
                CacheAlerter(
                  dataType: context.t.electricity.title,
                  hint:
                      cacheHintKey?.resolve(context.t) ??
                      context.t.common.cacheReasonDefault,
                  placeOfCache: PlaceOfCache.device,
                  fetchTime: fetchTime,
                ),
            ],
            fullPageState: displayInfo == null
                ? EnergyStatusCard(
                    mode: hasError
                        ? EnergyStatusCardMode.error
                        : EnergyStatusCardMode.loading,
                    icon: hasError
                        ? Icons.error_outline_rounded
                        : Icons.electric_meter_outlined,
                    title: context.t.electricity.title,
                    message: hasError
                        ? context.t.electricity.fetchError
                        : context.t.electricity.fetchingHint,
                    actionLabel: hasError ? context.t.electricity.update : null,
                    onAction: hasError
                        ? controller.refreshElectricityInfo
                        : null,
                  )
                : null,
            electricityCards: displayInfo == null
                ? const []
                : [
                    if (displayInfo.electricityMeterList.isEmpty)
                      EnergyStatusCard(
                        mode: EnergyStatusCardMode.empty,
                        icon: Icons.electric_meter_outlined,
                        title: context.t.electricity.powerTitle,
                        message: context.t.electricityStatus.noElectricityInfo,
                      )
                    else
                      for (final meter
                          in displayInfo.electricityMeterList.entries)
                        ElectricityEnergyCard(
                          key: ValueKey(meter.key),
                          metID: meter.key,
                          meterInfo: meter.value,
                          historyElectricityInfo:
                              controller
                                  .historyElectricityInfoList[meter.key] ??
                              [],
                          warningThreshold: warningThreshold,
                        ),
                  ],
            waterCards: displayInfo == null
                ? const []
                : [
                    if (displayInfo.waterMeterList.isEmpty)
                      EnergyStatusCard(
                        mode: EnergyStatusCardMode.empty,
                        icon: Icons.water_drop_outlined,
                        title: context.t.electricity.waterTitle,
                        message: context.t.electricity.waterEmpty,
                      )
                    else
                      for (final meter in displayInfo.waterMeterList.entries)
                        WaterEnergyCard(
                          key: ValueKey(meter.key),
                          metID: meter.key,
                          usages: meter.value,
                        ),
                  ],
          ),
        );
      },
    );
  }
}
