import 'dart:convert';
import 'package:dart_frog/dart_frog.dart';
import '../../../services/connect_db.dart';

Future<Response> onRequest(RequestContext context) async {
  final request = context.request;
  final method = request.method;
  final id = request.uri.queryParameters['id'] ?? '';
  final conn = MySQLService.conn;

  try {
    // Handle /API/user/:id
    if (id.isNotEmpty) {
      if (method == HttpMethod.get) {
        final results = await conn.query(
          'SELECT id, name, age FROM users WHERE id = ?',
          [id],
        );
        if (results.isEmpty) {
          return Response.json(
            statusCode: 404,
            body: {'error': 'User not found'},
          );
        }
        final row = results.first;
        return Response.json(
          body: {'id': row[0], 'name': row[1], 'age': row[2]},
        );
      }

      if (method == HttpMethod.put) {
        final body = await request.body();
        final data = jsonDecode(body) as Map<String, dynamic>;
        final name = data['name'] as String?;
        final age = data['age'] as int?;

        if (name == null || age == null) {
          return Response.json(
              statusCode: 400, body: {'error': 'Missing name or age'});
        }

        final result = await conn.query(
          'UPDATE users SET name = ?, age = ? WHERE id = ?',
          [name, age, id],
        );

        if (result.affectedRows == 0) {
          return Response.json(
              statusCode: 404, body: {'error': 'User not found'});
        }

        return Response.json(body: {'message': 'User updated'});
      }

      if (method == HttpMethod.delete) {
        final result = await conn.query('DELETE FROM users WHERE id = ?', [id]);
        if (result.affectedRows == 0) {
          return Response.json(
              statusCode: 404, body: {'error': 'User not found'});
        }
        return Response.json(body: {'message': 'User deleted'});
      }

      return Response.json(
          statusCode: 405, body: {'error': 'Method not allowed'});
    }

    if (method == HttpMethod.get) {
      final results = await conn.query('SELECT id, name, age FROM users');
      final users = results
          .map((row) => {'id': row[0], 'name': row[1], 'age': row[2]})
          .toList();
      return Response.json(body: users);
    }

    if (method == HttpMethod.post) {
      final body = await request.body();
      final data = jsonDecode(body) as Map<String, dynamic>;
      final name = data['name'] as String?;
      final age = data['age'] as int?;

      if (name == null || age == null) {
        return Response.json(
            statusCode: 400, body: {'error': 'Missing name or age'});
      }

      await conn.query(
        'INSERT INTO users (name, age) VALUES (?, ?)',
        [name, age],
      );
      return Response.json(body: {'message': 'User added successfully'});
    }

    return Response.json(
        statusCode: 405, body: {'error': 'Method not allowed'});
  } catch (e) {
    return Response.json(statusCode: 500, body: {'error': e.toString()});
  }
}
