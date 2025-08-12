import 'dart:typed_data';
import 'package:dart_frog/dart_frog.dart';
import 'package:excel/excel.dart';
import '../../../services/connect_db.dart';

Future<Response> onRequest(RequestContext context) async {
  final request = context.request;
  final method = request.method;
  final workbook = Excel.createExcel();
  final sheet = workbook['Sheet1'];
  final conn = MySQLService.conn;

  if (method == HttpMethod.get) {
    sheet.appendRow([
      TextCellValue('Name'),
      TextCellValue('Age'),
    ]);

    final results = await conn.query('SELECT id, name, age FROM users');
    for (final row in results) {
      sheet.appendRow([
        TextCellValue(row[1].toString()),
        IntCellValue(row[2] as int),
      ]);
    }

    final fileBytes = workbook.save();
    if (fileBytes == null) {
      return Response(
        statusCode: 500,
        body: 'Failed to generate Excel file.',
      );
    }

    return Response.bytes(
      body: Uint8List.fromList(fileBytes),
      headers: {
        'Content-Type':
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        'Content-Disposition': 'attachment; filename="data.xlsx"',
      },
    );
  }

  return Response.json(statusCode: 405, body: {'error': 'Method not allowed'});
}
