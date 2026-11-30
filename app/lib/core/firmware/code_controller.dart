import 'package:flutter/material.dart';
import '../theme/nic_colors.dart';

/// Editor dengan syntax highlighting sederhana untuk C/C++ Arduino.
class CodeController extends TextEditingController {
  static const _keywords = {
    'void', 'int', 'long', 'short', 'char', 'byte', 'bool', 'float', 'double', 'unsigned',
    'const', 'static', 'struct', 'class', 'return', 'if', 'else', 'for', 'while', 'do',
    'switch', 'case', 'break', 'continue', 'true', 'false', 'NULL', 'nullptr',
  };

  static const _keywordColor = Color(0xFF7FD1FF);
  static const _stringColor = Color(0xFFFFB86C);
  static const _commentColor = Color(0xFF6B7280);
  static const _numberColor = Color(0xFFBD93F9);
  static const _preprocColor = Color(0xFFFF79C6);

  static final _token = RegExp(
    r'//[^\n]*|/\*[\s\S]*?\*/|"(?:\\.|[^"\\\n])*"|#\w+|\b[A-Za-z_]\w*\b|\b\d+(?:\.\d+)?\b|\S|\s+',
  );

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final spans = <TextSpan>[];
    for (final m in _token.allMatches(text)) {
      final t = m.group(0)!;
      Color? color;
      if (t.startsWith('//') || t.startsWith('/*')) {
        color = _commentColor;
      } else if (t.startsWith('"')) {
        color = _stringColor;
      } else if (t.startsWith('#')) {
        color = _preprocColor;
      } else if (_keywords.contains(t)) {
        color = _keywordColor;
      } else if (RegExp(r'^\d').hasMatch(t)) {
        color = _numberColor;
      }
      spans.add(TextSpan(text: t, style: color == null ? null : TextStyle(color: color)));
    }
    return TextSpan(style: style ?? const TextStyle(color: NicColors.softWhite), children: spans);
  }
}
