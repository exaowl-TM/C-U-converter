import 'dart:convert';

import 'package:http/http.dart' as http;

/// Host of the free Frankfurter exchange-rate API (no key required).
///
/// Documentation: https://frankfurter.dev
const String _apiBase = 'api.frankfurter.dev';

/// A currency available in the Frankfurter API.
class Currency {
  const Currency({required this.code, required this.name});

  /// ISO  code, for example `USD`.
  final String code;

  ///readable name, for example `United States Dollar`.
  final String name;
}

/// A snapshot of exchange rates for one base currency.
///
/// [rates] maps each quote code to "how many units of that currency equal
/// one unit of [base]". The base itself is always `1.0`.
class RateTable {
  RateTable({
    required this.base,
    required this.date,
    required Map<String, double> rates,
  }) : rates = Map.unmodifiable(rates);

  /// Base currency code, for example `USD`.
  final String base;

  /// Date reported by the API for these rates.
  final DateTime date;

  /// Quote code -> rate relative to [base].
  final Map<String, double> rates;

  /// Returns the rate for [code], or `null` when the API did not provide it.
  double? rateOf(String code) {
    if (code == base) return 1.0;
    return rates[code];
  }
}

/// Thrown when the Frankfurter API cannot satisfy a request.
class FrankfurterException implements Exception {
  FrankfurterException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Fetches every supported fiat currency and sorts it by ISO code.
Future<List<Currency>> fetchCurrencies() async {
  final data = await _getJson('v2/currencies') as List<dynamic>;

  final currencies = <Currency>[
    for (final item in data)
      if ((item as Map<String, dynamic>)['type'] == 'currency')
        Currency(
          code: item['iso_code'] as String,
          name: item['name'] as String,
        ),
  ];

  currencies.sort((a, b) => a.code.compareTo(b.code));
  return currencies;
}

/// Fetches the latest rate for a single pair.
///
/// Returns `1.0` immediately when [base] and [quote] are the same currency.
Future<double> fetchRate(String base, String quote) async {
  if (base == quote) return 1.0;

  final data = await _getJson('v2/rate/$base/$quote') as Map<String, dynamic>;
  return (data['rate'] as num).toDouble();
}

/// Fetches every rate for [base] in one request.
Future<RateTable> fetchRateTable({String base = 'USD'}) async {
  final data = await _getJson('v2/rates', {'base': base}) as List<dynamic>;

  final rates = <String, double>{base: 1.0};
  DateTime? date;

  for (final row in data) {
    final item = row as Map<String, dynamic>;
    rates[item['quote'] as String] = (item['rate'] as num).toDouble();
    date ??= DateTime.tryParse(item['date'] as String? ?? '');
  }

  return RateTable(base: base, date: date ?? DateTime.now(), rates: rates);
}

/// Converts [amount] from [base] to [quote] and returns the converted value.
Future<double> convert(String base, String quote, num amount) async {
  final rate = await fetchRate(base, quote);
  return rate * amount;
}

/// Performs a GET request and decodes the JSON body.
Future<dynamic> _getJson(
  String path, [
  Map<String, String>? queryParameters,
]) async {
  final uri = Uri.https(_apiBase, path, queryParameters);
  final response = await http.get(uri);

  if (response.statusCode != 200) {
    throw FrankfurterException(
      'Frankfurter request failed (HTTP ${response.statusCode}).',
    );
  }

  return json.decode(response.body);
}
