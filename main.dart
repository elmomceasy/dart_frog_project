import 'dart:io';
import 'package:dart_frog/dart_frog.dart';

import 'services/connect_db.dart';

Future<HttpServer> run(Handler handler, InternetAddress ip, int port) async {
  await MySQLService.init();
  return serve(handler, ip, port);
}
