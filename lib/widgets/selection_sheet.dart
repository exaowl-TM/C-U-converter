import 'package:flutter/material.dart';

/// Shows a single-select list in a modal bottom sheet.
///
/// Returns the chosen item, or `null` when the sheet is dismissed.
Future<T?> showSelectionSheet<T>({
  required BuildContext context,
  required List<T> items,
  required String Function(T item) titleBuilder,
  String Function(T item)? subtitleBuilder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    builder: (sheetContext) {
      return SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            final subtitle = subtitleBuilder?.call(item);

            return ListTile(
              title: Text(titleBuilder(item)),
              subtitle: subtitle == null ? null : Text(subtitle),
              onTap: () => Navigator.pop(sheetContext, item),
            );
          },
        ),
      );
    },
  );
}
