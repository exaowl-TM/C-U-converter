import 'package:flutter/material.dart';

import '../data/units/unit_converter.dart';
import '../utils/numeric_input.dart';
import '../widgets/conversion_card.dart';
import '../widgets/custom_numeric_keypad.dart';
import '../widgets/selection_sheet.dart';

class UnitScreen extends StatefulWidget {
  const UnitScreen({super.key});

  @override
  State<UnitScreen> createState() => _UnitScreenState();
}

class _UnitScreenState extends State<UnitScreen>
    with NumericInputState<UnitScreen> {
  static const List<UnitCategory> _categories = UnitConverter.categories;

  UnitCategory _category = _categories.first;
  String _fromUnit = _categories.first.units.first.code;
  String _toUnit = _categories.first.units[1].code;

  double get _unitRatio => UnitConverter.convert(
    category: _category,
    fromCode: _fromUnit,
    toCode: _toUnit,
    value: 1,
  );

  String get _convertedResultText {
    final value = double.tryParse(inputText) ?? 0.0;
    final result = UnitConverter.convert(
      category: _category,
      fromCode: _fromUnit,
      toCode: _toUnit,
      value: value,
    );
    return _formatNumber(result);
  }

  static String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(4).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String _nameFor(String code) => _category.unitByCode(code)?.name ?? code;

  void _swapUnits() {
    setState(() {
      final from = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = from;
    });
  }

  Future<void> _pickCategory() async {
    final picked = await showSelectionSheet<UnitCategory>(
      context: context,
      items: _categories,
      titleBuilder: (category) => category.name,
    );

    if (picked == null || picked == _category) return;

    setState(() {
      _category = picked;
      _fromUnit = picked.units.first.code;
      _toUnit = picked.units.length > 1
          ? picked.units[1].code
          : picked.units.first.code;
    });
  }

  Future<void> _pickUnit({required bool isFrom}) async {
    final picked = await showSelectionSheet<ConversionUnit>(
      context: context,
      items: _category.units,
      titleBuilder: (unit) => unit.name,
      subtitleBuilder: (unit) => unit.code,
    );

    if (picked == null) return;

    setState(() {
      if (isFrom) {
        _fromUnit = picked.code;
      } else {
        _toUnit = picked.code;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,

          children: [
            Material(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: InkWell(
                  onTap: _pickCategory,

                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 2,
                    ),

                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _category.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.arrow_drop_down,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _swapUnits,
              icon: Icon(Icons.swap_vert, size: 18, color: colorScheme.primary),
              label: Text(
                'Swap',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ConversionCard(
          headerLabel: 'From',
          selectedTitle: _nameFor(_fromUnit),
          subtitleCode: _fromUnit,
          valueText: inputText,
          isResultCard: false,
          onSelectTap: () => _pickUnit(isFrom: true),
        ),
        const SizedBox(height: 10),
        ConversionCard(
          headerLabel: 'To',
          selectedTitle: _nameFor(_toUnit),
          subtitleCode: _toUnit,
          valueText: _convertedResultText,
          isResultCard: true,
          onSelectTap: () => _pickUnit(isFrom: false),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '1 $_fromUnit = ${_formatNumber(_unitRatio)} $_toUnit',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const Spacer(),
        CustomNumericKeypad(
          onKeyPressed: onKeyPressed,
          onBackspace: onBackspace,
        ),
      ],
    );
  }
}
