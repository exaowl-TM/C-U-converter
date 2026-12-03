import 'package:flutter/material.dart';

/// A compact numeric keypad used by the converter screens.
class CustomNumericKeypad extends StatelessWidget {
  const CustomNumericKeypad({
    super.key,
    required this.onKeyPressed,
    required this.onBackspace,
  });

  final ValueChanged<String> onKeyPressed;
  final VoidCallback onBackspace;

  static const String _deleteKey = 'del';
  static const List<List<String>> _rows = [
    ['7', '8', '9'],
    ['4', '5', '6'],
    ['1', '2', '3'],
    ['.', '0', _deleteKey],
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in _rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                for (var index = 0; index < row.length; index++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: index == 0 ? 0 : 4,
                        right: index == row.length - 1 ? 0 : 4,
                      ),
                      child: _KeypadButton(
                        label: row[index],
                        colorScheme: colorScheme,
                        onPressed: () {
                          final label = row[index];
                          if (label == _deleteKey) {
                            onBackspace();
                          } else {
                            onKeyPressed(label);
                          }
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _KeypadButton extends StatelessWidget {
  const _KeypadButton({
    required this.label,
    required this.colorScheme,
    required this.onPressed,
  });

  final String label;
  final ColorScheme colorScheme;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isDelete = label == CustomNumericKeypad._deleteKey;

    return SizedBox(
      height: 52,
      child: FilledButton.tonal(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.surfaceContainerLow,
          foregroundColor: colorScheme.onSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: onPressed,
        child: isDelete
            ? const Icon(Icons.backspace_outlined, size: 20)
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                ),
              ),
      ),
    );
  }
}
