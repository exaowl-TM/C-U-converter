import 'package:flutter/material.dart';

/// Shows a single-select list in a modal bottom sheet.
///
/// Returns the chosen item, or `null` when the sheet is dismissed.
///
/// When [searchHint] is provided, a search field is shown above the list and
/// items are filtered by their title and subtitle (case-insensitive).
Future<T?> showSelectionSheet<T>({
  required BuildContext context,
  required List<T> items,
  required String Function(T item) titleBuilder,
  String Function(T item)? subtitleBuilder,
  String? searchHint,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      return _SelectionSheet<T>(
        items: items,
        titleBuilder: titleBuilder,
        subtitleBuilder: subtitleBuilder,
        searchHint: searchHint,
      );
    },
  );
}

class _SelectionSheet<T> extends StatefulWidget {
  const _SelectionSheet({
    required this.items,
    required this.titleBuilder,
    required this.subtitleBuilder,
    required this.searchHint,
  });

  final List<T> items;
  final String Function(T item) titleBuilder;
  final String Function(T item)? subtitleBuilder;
  final String? searchHint;

  @override
  State<_SelectionSheet<T>> createState() => _SelectionSheetState<T>();
}

class _SelectionSheetState<T> extends State<_SelectionSheet<T>> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<T> get _filteredItems {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return widget.items;

    return widget.items.where((item) {
      final title = widget.titleBuilder(item).toLowerCase();
      final subtitle = widget.subtitleBuilder?.call(item).toLowerCase() ?? '';
      return title.contains(query) || subtitle.contains(query);
    }).toList();
  }

  void _onSearchChanged(String value) {
    setState(() => _query = value);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = _filteredItems;

    final maxHeight =
        (MediaQuery.sizeOf(context).height -
            MediaQuery.viewInsetsOf(context).bottom) *
        0.75;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.searchHint != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: widget.searchHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close),
                            onPressed: _clearSearch,
                          ),
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerHighest,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    isDense: true,
                  ),
                ),
              ),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'No matches found',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final subtitle = widget.subtitleBuilder?.call(item);

                    return ListTile(
                      title: Text(widget.titleBuilder(item)),
                      subtitle: subtitle == null ? null : Text(subtitle),
                      onTap: () => Navigator.pop(context, item),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
