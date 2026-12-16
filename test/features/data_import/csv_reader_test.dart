import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/features/data_import/domain/csv_reader.dart';

Uint8List bytes(String s) => Uint8List.fromList(utf8.encode(s));

CsvProblem problemOf(Uint8List b) {
  try {
    CsvReader.read(b);
  } on CsvException catch (e) {
    return e.problem;
  }
  fail('expected a CsvException');
}

void main() {
  test('header, rows, trimming and padding of short rows', () {
    final t = CsvReader.read(
      bytes('start, end\n2025-01-03,2025-01-07\n2025-02-01\n'),
    );
    expect(t.header, ['start', 'end']);
    expect(t.rows, [
      ['2025-01-03', '2025-01-07'],
      ['2025-02-01', ''],
    ]);
    expect(t.lineNumbers, [2, 3]);
  });

  test('quotes: separators, doubled quotes and line breaks inside', () {
    final t = CsvReader.read(
      bytes('date,note\r\n2025-01-03,"a, ""b""\nc"\r\n2025-01-04,x\r\n'),
    );
    expect(t.rows.first, ['2025-01-03', 'a, "b"\nc']);
    expect(t.rows.last, ['2025-01-04', 'x']);
    expect(t.lineNumbers, [2, 4]);
  });

  test('a byte-order mark, CR line ends, blank lines', () {
    final t = CsvReader.read(
      Uint8List.fromList([
        0xEF,
        0xBB,
        0xBF,
        ...utf8.encode('date\r\r2025-01-03\r\r\r2025-01-04'),
      ]),
    );
    expect(t.header, ['date']);
    expect(t.rows, [
      ['2025-01-03'],
      ['2025-01-04'],
    ]);
  });

  test('semicolon and tab separated files', () {
    expect(
      CsvReader.read(bytes('start;end\n03.01.2025;07.01.2025')).rows.single,
      ['03.01.2025', '07.01.2025'],
    );
    expect(
      CsvReader.read(bytes('start\tend\n2025-01-03\t2025-01-07')).rows.single,
      ['2025-01-03', '2025-01-07'],
    );
  });

  test('Tithi\'s own export reads back', () {
    final t = CsvReader.read(
      bytes(
        '﻿date,cycle_day,period,period_start,flow\r\n'
        '2026-12-01,1,yes,yes,heavy\r\n',
      ),
    );
    expect(t.header.first, 'date');
    expect(t.rows.single[4], 'heavy');
  });

  test('an empty file, or only blank lines', () {
    expect(problemOf(bytes('')), CsvProblem.empty);
    expect(problemOf(bytes(' \n\r\n  ')), CsvProblem.empty);
  });

  test('an unfinished quote or binary data is malformed', () {
    expect(problemOf(bytes('date\n"2025-01-03')), CsvProblem.malformed);
    expect(
      problemOf(Uint8List.fromList([0x50, 0x4B, 0x03, 0x04, 0, 0, 1])),
      CsvProblem.malformed,
    );
  });

  test('huge files are refused, not read into memory', () {
    expect(problemOf(Uint8List(CsvReader.maxBytes + 1)), CsvProblem.tooLarge);
    final many = StringBuffer('date\n');
    for (var i = 0; i <= CsvReader.maxRows; i++) {
      many.write('2025-01-01\n');
    }
    expect(problemOf(bytes(many.toString())), CsvProblem.tooLarge);
    expect(
      problemOf(bytes(List.filled(CsvReader.maxColumns + 1, 'a').join(','))),
      CsvProblem.tooLarge,
    );
    expect(
      problemOf(bytes('date\n"${'x' * (CsvReader.maxFieldLength + 1)}"')),
      CsvProblem.tooLarge,
    );
  });

  test('exactly at the row limit is fine', () {
    final rows = StringBuffer('date\n');
    for (var i = 0; i < CsvReader.maxRows; i++) {
      rows.write('2025-01-01\n');
    }
    expect(CsvReader.read(bytes(rows.toString())).rows, hasLength(50000));
  });
}
