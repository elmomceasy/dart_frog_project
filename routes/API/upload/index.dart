import 'dart:io';
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context) async {
  final request = context.request;
final scheme = request.uri.scheme.isNotEmpty ? request.uri.scheme : 'http';
final host = request.headers['host'] ?? 'localhost:8080';
final baseUrl = '$scheme://$host';
  if (request.method != HttpMethod.post) {
    return Response(statusCode: 405, body: 'Method Not Allowed');
  }

  try {
    final formData = await request.formData();
    final file = formData.files['image'];

    if (file == null) {
      return Response(statusCode: 400, body: 'No file named "image" in formData.');
    }

    final uploadDir = Directory('images');
    await uploadDir.create(recursive: true);
    final savePath = '${uploadDir.path}/${file.name}';
    
    await File(savePath).writeAsBytes(await file.readAsBytes());

    return Response.json(body: {
      'message': 'Upload successful',
      'filename': file.name,
      'path': "$baseUrl/$savePath",
    });
  } on StateError {
    return Response(statusCode: 400, body: 'Invalid form data.');
  }
}
