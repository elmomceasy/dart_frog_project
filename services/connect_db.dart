import 'package:mysql1/mysql1.dart';

class MySQLService {
  static late MySqlConnection _conn;

  static Future<void> init() async {
    final settings = ConnectionSettings(
      host: 'localhost',
      port: 3306,
      user: 'root',
      // password: '123',
      db: 'dartfrog_db',
    );

    _conn = await MySqlConnection.connect(settings);
    print('✅ Connected to MySQL via XAMPP');
  }

  static MySqlConnection get conn => _conn;

  static Future<void> close() async {
    await _conn.close();
  }
}
