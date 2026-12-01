/// Masalah pada source. Ini pemeriksaan sederhana, bukan pengganti compiler.
class SourceIssue {
  final int line;
  final String message;

  const SourceIssue(this.line, this.message);
}

/// Memeriksa kurung, tanda kutip, komentar, dan keberadaan setup() serta loop().
List<SourceIssue> checkSource(String src, {bool isMainSketch = true}) {
  final issues = <SourceIssue>[];
  var depth = 0;
  var line = 1;
  var inString = false;
  var inLineComment = false;
  var inBlockComment = false;

  for (var i = 0; i < src.length; i++) {
    final ch = src[i];
    final next = i + 1 < src.length ? src[i + 1] : '';

    if (ch == '\n') {
      if (inString) {
        issues.add(SourceIssue(line, 'String tidak ditutup di akhir baris'));
        inString = false;
      }
      inLineComment = false;
      line++;
      continue;
    }
    if (inLineComment) continue;
    if (inBlockComment) {
      if (ch == '*' && next == '/') {
        inBlockComment = false;
        i++;
      }
      continue;
    }
    if (inString) {
      if (ch == '\\') {
        i++;
      } else if (ch == '"') {
        inString = false;
      }
      continue;
    }
    if (ch == '/' && next == '/') {
      inLineComment = true;
      continue;
    }
    if (ch == '/' && next == '*') {
      inBlockComment = true;
      i++;
      continue;
    }
    if (ch == '"') {
      inString = true;
      continue;
    }
    if (ch == '{') depth++;
    if (ch == '}') {
      depth--;
      if (depth < 0) {
        issues.add(SourceIssue(line, 'Kurung kurawal penutup berlebih'));
        depth = 0;
      }
    }
  }

  if (inBlockComment) issues.add(SourceIssue(line, 'Komentar /* belum ditutup'));
  if (depth > 0) issues.add(SourceIssue(line, 'Kurung kurawal { belum ditutup ($depth)'));
  if (isMainSketch && !RegExp(r'void\s+setup\s*\(').hasMatch(src)) {
    issues.add(const SourceIssue(1, 'Fungsi setup() tidak ditemukan'));
  }
  if (isMainSketch && !RegExp(r'void\s+loop\s*\(').hasMatch(src)) {
    issues.add(const SourceIssue(1, 'Fungsi loop() tidak ditemukan'));
  }
  return issues;
}
