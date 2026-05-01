import 'dart:convert';
import 'package:http/http.dart' as http;
import 'shared/utils/app_logger.dart';

class SheetsService {
  static const String baseUrl = 'https://sheets.googleapis.com/v4/spreadsheets';

  // READ DATA
  Future<List<List<dynamic>>> readSheet(String sheetId, String token) async {
    final url = Uri.parse('$baseUrl/$sheetId/values/Sheet1');

    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      AppLogger.d('Read sheet success: ${data.runtimeType}');
      final rawValues = data['values'];

      if (rawValues == null) return <List<dynamic>>[];

      if (rawValues is List) {
        final converted = rawValues.map<List<dynamic>>((row) {
          if (row is List) return List<dynamic>.from(row);
          if (row is Iterable) return List<dynamic>.from(row);
          return <dynamic>[row];
        }).toList();

        return converted;
      }

      AppLogger.w('Unexpected sheet values type: ${rawValues.runtimeType}');
      return <List<dynamic>>[];
    } else {
      AppLogger.e(
          'Failed to read sheet: ${response.statusCode} ${response.body}');
      throw Exception(
          'Failed to read sheet: ${response.statusCode} ${response.body}');
    }
  }

  // WRITE DATA (APPEND)
  Future<void> appendRow(
      String sheetId, String token, List<dynamic> row) async {
    final url = Uri.parse(
        '$baseUrl/$sheetId/values/Sheet1!A1:append?valueInputOption=RAW');

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "values": [row]
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      AppLogger.e(
          'Failed to append row: ${response.statusCode} ${response.body}');
      throw Exception(
          'Failed to write to sheet: ${response.statusCode} ${response.body}');
    } else {
      AppLogger.i('Row appended to $sheetId');
    }
  }

  // CREATE NEW SHEET
  Future<String> createSheet(String token) async {
    final url = Uri.parse(baseUrl);

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "properties": {"title": "Inventory Sheet"}
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      AppLogger.i('Created sheet ${data['spreadsheetId']}');
      return data['spreadsheetId'];
    } else {
      AppLogger.e(
          'Failed to create sheet: ${response.statusCode} ${response.body}');
      throw Exception(
          'Failed to create sheet: ${response.statusCode} ${response.body}');
    }
  }

  Future<List<Map<String, dynamic>>> getAllSheets(String token) async {
    final url = Uri.parse(
      'https://www.googleapis.com/drive/v3/files?q=mimeType="application/vnd.google-apps.spreadsheet"&fields=files(id,name)',
    );

    AppLogger.i('Fetching spreadsheets from Google Drive');

    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final files = data['files'];

      if (files is! List) {
        AppLogger.w(
            'Unexpected files payload while fetching sheets: ${files.runtimeType}');
        return <Map<String, dynamic>>[];
      }

      final sheets = files.map<Map<String, dynamic>>((file) {
        return {
          'id': file['id'],
          'name': file['name'],
        };
      }).toList();

      AppLogger.i('Fetched ${sheets.length} spreadsheet(s) from Google Drive');
      return sheets;
    }

    AppLogger.e(
      'Failed to fetch sheets: ${response.statusCode} ${response.body}',
    );
    throw Exception(
        'Failed to fetch sheets: ${response.statusCode} ${response.body}');
  }
}
