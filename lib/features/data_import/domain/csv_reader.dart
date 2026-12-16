import 'dart:convert';
import 'dart:typed_data';

import 'package:meta/meta.dart';

/// Why a file could not be read as a table.
enum CsvProblem {
  /// No rows at all (or only blank lines).
  empty,

  /// Over [CsvReader.maxBytes], [CsvReader.maxRows], [CsvReader.maxColumns]
  /// or [CsvReader.maxFieldLength].
  tooLarge,

  /// A quoted field never ends, or the bytes are not text.
  malformed,
}

class CsvException implements Exception {
  const CsvException(this.problem);

  final CsvProblem problem;

  @override
  String toString() => 'CsvException(${problem.name})';
}

/// A parsed file: the first non-blank row is the header.
@immutable
class CsvTable {
  const CsvTable({
    required this.header,
    required this.rows,
    required this.lineNumbers,
  });

  final List<String> header;

  /// Data rows, each as long as the header (short rows padded with empty
  /// strings, extra fields dropped). Blank lines are left out.
  final List<List<String>> rows;

  /// The 1-based line in the file where each row starts, for the
  /// skipped-rows report.
  final List<int> lineNumbers;
}

/// A careful RFC 4180 reader for files picked by the user: quoted fields
/// with commas, quotes and line breaks inside, a byte-order mark, CRLF, LF
/// or CR line ends, and comma, semicolon or tab separators (whichever the
/// header uses most). Hard limits keep a huge or broken file from using up
/// memory; anything wrong is a [CsvException], never a crash.
abstract final class CsvReader {
  static const int maxBytes = 5 * 1024 * 1024;
  static const int maxRows = 50000;
  static const int maxColumns = 200;
  static const int maxFieldLength = 10000;

  static CsvTable read(Uint8List bytes) {
    if (bytes.length > maxBytes) throw const CsvException(CsvProblem.tooLarge);
    if (bytes.contains(0)) throw const CsvException(CsvProblem.malformed);
    var text = utf8.decode(bytes, allowMalformed: true);
    if (text.startsWith('﻿')) text = text.substring(1);
    if (text.trim().isEmpty) throw const CsvException(CsvProblem.empty);

    final separator = _separator(text);
    final records = <List<String>>[];
    final lines = <int>[];
    var field = StringBuffer();
    var record = <String>[];
    var inQuotes = false;
    var line = 1;
    var recordLine = 1;

    void endField() {
      if (field.length > maxFieldLength) {
        throw const CsvException(CsvProblem.tooLarge);
      }
      record.add(field.toString());
      field = StringBuffer();
      if (record.length > maxColumns) {
        throw const CsvException(CsvProblem.tooLarge);
      }
    }

    void endRecord() {
      endField();
      final blank = record.every((f) => f.trim().isEmpty);
      if (!blank) {
        records.add(record);
        lines.add(recordLine);
        // The header plus maxRows data rows.
        if (records.length > maxRows + 1) {
          throw const CsvException(CsvProblem.tooLarge);
        }
      }
      record = <String>[];
    }

    for (var i = 0; i < text.length; i++) {
      final c = text[i];
      if (inQuotes) {
        if (c == '"') {
          if (i + 1 < text.length && text[i + 1] == '"') {
            field.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          if (c == '\n') line++;
          field.write(c);
          if (field.length > maxFieldLength) {
            throw const CsvException(CsvProblem.tooLarge);
          }
        }
        continue;
      }
      if (c == '"' && field.isEmpty) {
        inQuotes = true;
      } else if (c == separator) {
        endField();
      } else if (c == '\r' || c == '\n') {
        if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
        endRecord();
        line++;
        recordLine = line;
      } else {
        field.write(c);
      }
    }
    if (inQuotes) throw const CsvException(CsvProblem.malformed);
    if (field.isNotEmpty || record.isNotEmpty) endRecord();
    if (records.isEmpty) throw const CsvException(CsvProblem.empty);

    final header = [for (final h in records.first) h.trim()];
    final width = header.length;
    final rows = [
      for (final r in records.skip(1))
        [for (var i = 0; i < width; i++) i < r.length ? r[i].trim() : ''],
    ];
    return CsvTable(header: header, rows: rows, lineNumbers: lines.sublist(1));
  }

  /// The separator the first line uses most, outside quotes.
  static String _separator(String text) {
    final counts = {',': 0, ';': 0, '\t': 0};
    var inQuotes = false;
    for (var i = 0; i < text.length; i++) {
      final c = text[i];
      if (c == '"') inQuotes = !inQuotes;
      if (inQuotes) continue;
      if (c == '\n' || c == '\r') break;
      if (counts.containsKey(c)) counts[c] = counts[c]! + 1;
    }
    var best = ',';
    for (final e in counts.entries) {
      if (e.value > counts[best]!) best = e.key;
    }
    return best;
  }
}
