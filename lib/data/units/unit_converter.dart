/// A single unit inside a [UnitCategory].
///
/// Values are converted through the category's base unit:
///
/// ```text
/// baseValue = value * factor + offset
/// value     = (baseValue - offset) / factor
/// ```
///
/// Most units only need [factor] (for example 1 km = 1000 m). Temperature
/// also needs [offset] because its scales do not start at zero.
class ConversionUnit {
  const ConversionUnit({
    required this.code,
    required this.name,
    this.factor = 1.0,
    this.offset = 0.0,
  });

  /// Short symbol shown in the UI, for example `km`.
  final String code;

  /// Full name shown in the picker, for example `Kilometer`.
  final String name;

  /// How many base units one of this unit equals.
  final double factor;

  /// Added after multiplying by [factor] to reach the base unit.
  final double offset;

  /// Converts a value in this unit to the category's base unit.
  double toBase(double value) => value * factor + offset;

  /// Converts a value in the category's base unit to this unit.
  double fromBase(double baseValue) => (baseValue - offset) / factor;
}

/// A group of convertible units, such as Length or Temperature.
class UnitCategory {
  const UnitCategory({required this.name, required this.units});

  /// Display name, for example `Length`.
  final String name;

  /// All units that can be converted within this category.
  final List<ConversionUnit> units;

  /// Finds a unit by its short [code], or returns `null`.
  ConversionUnit? unitByCode(String code) {
    for (final unit in units) {
      if (unit.code == code) return unit;
    }
    return null;
  }
}

/// All unit definitions and the math needed to convert between them.
///
/// The screen only reads data from here; no conversion logic lives in the UI.
class UnitConverter {
  UnitConverter._();

  /// Every category offered by the app, in display order.
  static const List<UnitCategory> categories = [
    UnitCategory(
      name: 'Length',
      units: [
        ConversionUnit(code: 'mm', name: 'Millimeter', factor: 0.001),
        ConversionUnit(code: 'cm', name: 'Centimeter', factor: 0.01),
        ConversionUnit(code: 'm', name: 'Meter'),
        ConversionUnit(code: 'km', name: 'Kilometer', factor: 1000),
        ConversionUnit(code: 'in', name: 'Inch', factor: 0.0254),
        ConversionUnit(code: 'ft', name: 'Foot', factor: 0.3048),
        ConversionUnit(code: 'yd', name: 'Yard', factor: 0.9144),
        ConversionUnit(code: 'mi', name: 'Mile', factor: 1609.344),
      ],
    ),
    UnitCategory(
      name: 'Weight',
      units: [
        ConversionUnit(code: 'mg', name: 'Milligram', factor: 0.000001),
        ConversionUnit(code: 'g', name: 'Gram', factor: 0.001),
        ConversionUnit(code: 'kg', name: 'Kilogram'),
        ConversionUnit(code: 't', name: 'Metric Ton', factor: 1000),
        ConversionUnit(code: 'oz', name: 'Ounce', factor: 0.028349523125),
        ConversionUnit(code: 'lb', name: 'Pound', factor: 0.45359237),
        ConversionUnit(code: 'st', name: 'Stone', factor: 6.35029318),
      ],
    ),
    UnitCategory(
      name: 'Time',
      units: [
        ConversionUnit(code: 'ms', name: 'Millisecond', factor: 0.001),
        ConversionUnit(code: 's', name: 'Second'),
        ConversionUnit(code: 'min', name: 'Minute', factor: 60),
        ConversionUnit(code: 'h', name: 'Hour', factor: 3600),
        ConversionUnit(code: 'day', name: 'Day', factor: 86400),
        ConversionUnit(code: 'week', name: 'Week', factor: 604800),
      ],
    ),
    UnitCategory(
      name: 'Temperature',
      units: [
        ConversionUnit(code: '°C', name: 'Celsius', offset: 273.15),
        ConversionUnit(
          code: '°F',
          name: 'Fahrenheit',
          factor: 5 / 9,
          offset: 273.15 - 32 * 5 / 9,
        ),
        ConversionUnit(code: 'K', name: 'Kelvin'),
      ],
    ),
    UnitCategory(
      name: 'Area',
      units: [
        ConversionUnit(
          code: 'mm²',
          name: 'Square Millimeter',
          factor: 0.000001,
        ),
        ConversionUnit(code: 'cm²', name: 'Square Centimeter', factor: 0.0001),
        ConversionUnit(code: 'm²', name: 'Square Meter'),
        ConversionUnit(code: 'km²', name: 'Square Kilometer', factor: 1000000),
        ConversionUnit(code: 'ha', name: 'Hectare', factor: 10000),
        ConversionUnit(code: 'acre', name: 'Acre', factor: 4046.8564224),
        ConversionUnit(code: 'ft²', name: 'Square Foot', factor: 0.09290304),
        ConversionUnit(code: 'in²', name: 'Square Inch', factor: 0.00064516),
      ],
    ),
    UnitCategory(
      name: 'Volume',
      units: [
        ConversionUnit(code: 'ml', name: 'Milliliter', factor: 0.001),
        ConversionUnit(code: 'l', name: 'Liter'),
        ConversionUnit(code: 'm³', name: 'Cubic Meter', factor: 1000),
        ConversionUnit(code: 'tsp', name: 'Teaspoon', factor: 0.00492892159375),
        ConversionUnit(
          code: 'tbsp',
          name: 'Tablespoon',
          factor: 0.01478676478125,
        ),
        ConversionUnit(code: 'cup', name: 'Cup', factor: 0.2365882365),
        ConversionUnit(code: 'pt', name: 'Pint', factor: 0.473176473),
        ConversionUnit(code: 'qt', name: 'Quart', factor: 0.946352946),
        ConversionUnit(code: 'gal', name: 'Gallon (US)', factor: 3.785411784),
      ],
    ),
    UnitCategory(
      name: 'Speed',
      units: [
        ConversionUnit(code: 'm/s', name: 'Meter per Second'),
        ConversionUnit(
          code: 'km/h',
          name: 'Kilometer per Hour',
          factor: 0.2777777778,
        ),
        ConversionUnit(code: 'mph', name: 'Mile per Hour', factor: 0.44704),
        ConversionUnit(code: 'kn', name: 'Knot', factor: 0.5144444444),
      ],
    ),
    UnitCategory(
      name: 'Data',
      units: [
        ConversionUnit(code: 'bit', name: 'Bit', factor: 0.125),
        ConversionUnit(code: 'B', name: 'Byte'),
        ConversionUnit(code: 'KB', name: 'Kilobyte', factor: 1000),
        ConversionUnit(code: 'MB', name: 'Megabyte', factor: 1000000),
        ConversionUnit(code: 'GB', name: 'Gigabyte', factor: 1000000000),
        ConversionUnit(code: 'TB', name: 'Terabyte', factor: 1000000000000),
      ],
    ),
  ];

  /// Converts [value] between two units of the same [category].
  ///
  /// Throws an [ArgumentError] when either code is not part of [category].
  static double convert({
    required UnitCategory category,
    required String fromCode,
    required String toCode,
    required double value,
  }) {
    final from = category.unitByCode(fromCode);
    final to = category.unitByCode(toCode);

    if (from == null || to == null) {
      throw ArgumentError(
        'Unknown unit for ${category.name}: $fromCode -> $toCode',
      );
    }

    return to.fromBase(from.toBase(value));
  }
}
