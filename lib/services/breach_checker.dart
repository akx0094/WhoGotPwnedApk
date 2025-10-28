import 'package:flutter/services.dart' show rootBundle;
import 'package:csv/csv.dart';
import 'package:flutter/foundation.dart';

class BreachChecker {
  static List<Map<String, String>>? _dataset;

  // Load CSV into memory asynchronously
  static Future<void> _loadDataset() async {
    if (_dataset != null) return;

    try {
      final csvString = await rootBundle.loadString("assets/sample_breaches.csv");

      // Use compute to parse CSV off the main thread
      _dataset = await compute(_parseCsv, csvString);
    } catch (e) {
      print("Error loading CSV: $e");
      _dataset = [];
    }
  }

  // CSV parsing function for compute
  static List<Map<String, String>> _parseCsv(String csvString) {
    final rows = const CsvToListConverter().convert(csvString, eol: '\n');

    return rows.skip(1).where((row) => row.length >= 4).map((row) {
      return {
        'UID': row[0].toString().trim(),
        'Name': row[1].toString().trim(),
        'Email': row[2].toString().trim().toLowerCase(),
        'Site': row[3].toString().trim(),
      };
    }).toList();
  }

  // Check email
  static Future<List<Map<String, String>>> checkEmail(String email) async {
    await _loadDataset();
    final lowerEmail = email.trim().toLowerCase();
    final results =
    _dataset!.where((row) => row['Email'] == lowerEmail).toList();
    return results;
  }
}
