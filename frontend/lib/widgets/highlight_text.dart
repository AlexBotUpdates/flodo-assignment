import 'package:flutter/material.dart';
import '../../theme/flodo_theme.dart';

/// Renders [text] with [query] matches highlighted in primary color.
class HighlightText extends StatelessWidget {
  final String text;
  final String query;
  final TextStyle? style;

  const HighlightText({
    super.key,
    required this.text,
    required this.query,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) {
      return Text(text, style: style);
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;

    while (true) {
      final idx = lowerText.indexOf(lowerQuery, start);
      if (idx == -1) {
        spans.add(TextSpan(text: text.substring(start), style: style));
        break;
      }
      if (idx > start) {
        spans.add(TextSpan(text: text.substring(start, idx), style: style));
      }
      spans.add(TextSpan(
        text: text.substring(idx, idx + query.length),
        style: (style ?? const TextStyle()).copyWith(
          color: FlodoTheme.primary,
          fontWeight: FontWeight.w700,
          backgroundColor: FlodoTheme.statusInProgressContainer,
        ),
      ));
      start = idx + query.length;
    }

    return RichText(text: TextSpan(children: spans));
  }
}
