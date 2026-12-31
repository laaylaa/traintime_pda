// Copyright 2026 Traintime PDA Authours, originally by BenderBlog Rodriguez.
// SPDX-License-Identifier: MPL-2.0

import 'package:material_ui/material_ui.dart';
import 'package:watermeter/generated/translations.g.dart';
import 'package:watermeter/page/public_widget/public_widget.dart';

class ElectricityReadyView extends StatelessWidget {
  final List<Widget> electricityCards;
  final List<Widget> waterCards;
  final List<Widget> notices;
  final Widget? fullPageState;

  const ElectricityReadyView({
    super.key,
    required this.electricityCards,
    required this.waterCards,
    this.notices = const [],
    this.fullPageState,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return CustomScrollView(
      slivers: [
        if (notices.isNotEmpty)
          PinnedHeaderSliver(
            child: ColoredBox(
              color: theme.scaffoldBackgroundColor,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: notices,
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: sheetMaxWidth),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: scheme.outlineVariant.withValues(alpha: 0.7),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: scheme.primary.withValues(
                              alpha: 0.14,
                            ),
                            foregroundColor: scheme.primary,
                            child: const Icon(Icons.info_outline, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              context.t.electricity.info,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurface,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (fullPageState != null)
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: sheetMaxWidth),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      child: fullPageState!,
                    ),
                  ),
                )
              else
                for (final card in [...electricityCards, ...waterCards])
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: sheetMaxWidth,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 6,
                          horizontal: 16,
                        ),
                        child: card,
                      ),
                    ),
                  ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Image.asset("assets/art/pda_girl_default.webp"),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
