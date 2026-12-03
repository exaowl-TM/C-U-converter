import 'package:flutter/material.dart';

/// A tappable card that displays the selected unit/currency and its value.
///
/// Used for both the editable "From" card and the read-only "To" result card.
class ConversionCard extends StatelessWidget {
  const ConversionCard({
    super.key,
    required this.headerLabel,
    required this.selectedTitle,
    required this.subtitleCode,
    required this.valueText,
    required this.isResultCard,
    required this.onSelectTap,
  });

  final String headerLabel;
  final String selectedTitle;
  final String subtitleCode;
  final String valueText;
  final bool isResultCard;
  final VoidCallback onSelectTap;

  static const double _radius = 16;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final backgroundColor = isResultCard
        ? colorScheme.secondaryContainer.withValues(alpha: 0.65)
        : colorScheme.surface;
    final borderColor = isResultCard
        ? Colors.transparent
        : colorScheme.outlineVariant;
    final valueColor = isResultCard
        ? colorScheme.primary
        : colorScheme.onSurface;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(_radius),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: _Selector(
              headerLabel: headerLabel,
              selectedTitle: selectedTitle,
              subtitleCode: subtitleCode,
              onTap: onSelectTap,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  valueText,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                    color: valueColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Selector extends StatelessWidget {
  const _Selector({
    required this.headerLabel,
    required this.selectedTitle,
    required this.subtitleCode,
    required this.onTap,
  });

  final String headerLabel;
  final String selectedTitle;
  final String subtitleCode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              headerLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    selectedTitle,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_drop_down, size: 20),
              ],
            ),
            Text(
              subtitleCode,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
