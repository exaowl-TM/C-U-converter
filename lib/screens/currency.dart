import 'package:flutter/material.dart';

import '../data/currency/currency_converter.dart';
import '../utils/numeric_input.dart';
import '../widgets/conversion_card.dart';
import '../widgets/custom_numeric_keypad.dart';
import '../widgets/selection_sheet.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen>
    with NumericInputState<CurrencyScreen> {
  String _fromCode = 'USD';
  String _toCode = 'EUR';

  List<Currency> _currencies = const [];
  RateTable? _rateTable;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  /// Loads the currency list and a full USD-based rate table in one go.
  ///
  /// Cross rates are derived locally, so changing the pair never triggers
  /// another network request.
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final currencies = await fetchCurrencies();
      final rateTable = await fetchRateTable(base: 'USD');

      if (!mounted) return;
      setState(() {
        _currencies = currencies;
        _rateTable = rateTable;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      final message = error.toString();
      setState(() {
        _error = message;
        _isLoading = false;
      });

      if (_rateTable != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not refresh rates: $message')),
        );
      }
    }
  }

  double get _rateFromTo {
    final table = _rateTable;
    if (table == null) return 0;

    final fromRate = table.rateOf(_fromCode);
    final toRate = table.rateOf(_toCode);
    if (fromRate == null || toRate == null || fromRate == 0) return 0;

    return toRate / fromRate;
  }

  String get _convertedResultText {
    final amount = double.tryParse(inputText) ?? 0.0;
    return (amount * _rateFromTo).toStringAsFixed(2);
  }

  String _nameFor(String code) {
    for (final currency in _currencies) {
      if (currency.code == code) return currency.name;
    }
    return code;
  }

  void _swapCurrencies() {
    setState(() {
      final from = _fromCode;
      _fromCode = _toCode;
      _toCode = from;
    });
  }

  Future<void> _pickCurrency({required bool isFrom}) async {
    final picked = await showSelectionSheet<Currency>(
      context: context,
      items: _currencies,
      titleBuilder: (currency) => currency.name,
      subtitleBuilder: (currency) => currency.code,
      searchHint: 'Search currencies',
    );

    if (picked == null) return;

    setState(() {
      if (isFrom) {
        _fromCode = picked.code;
      } else {
        _toCode = picked.code;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_rateTable == null) {
      return _StatusView(error: _error, onRetry: _loadData);
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Currency',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Refresh rates',
                  onPressed: _isLoading ? null : _loadData,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh, size: 20),
                ),
                TextButton.icon(
                  onPressed: _swapCurrencies,
                  icon: Icon(
                    Icons.swap_vert,
                    size: 18,
                    color: colorScheme.primary,
                  ),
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
          ],
        ),
        const SizedBox(height: 6),
        ConversionCard(
          headerLabel: 'From',
          selectedTitle: _nameFor(_fromCode),
          subtitleCode: _fromCode,
          valueText: inputText,
          isResultCard: false,
          onSelectTap: () => _pickCurrency(isFrom: true),
        ),
        const SizedBox(height: 10),
        ConversionCard(
          headerLabel: 'To',
          selectedTitle: _nameFor(_toCode),
          subtitleCode: _toCode,
          valueText: _convertedResultText,
          isResultCard: true,
          onSelectTap: () => _pickCurrency(isFrom: false),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '1 $_fromCode = ${_rateFromTo.toStringAsFixed(4)} $_toCode'
            ' · ${_formatDate(_rateTable!.date)}',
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

  static String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}

/// Full-screen loading/error state shown before any rates are available.
class _StatusView extends StatelessWidget {
  const _StatusView({required this.error, required this.onRetry});

  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (error == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text(
              'Could not load exchange rates',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              error!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
