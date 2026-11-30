import 'package:postgres/postgres.dart';
import 'db_config.dart';
import 'package:flutter/foundation.dart';

class DbConnection {
  DbConnection._();

  static final DbConnection instance = DbConnection._();

  Connection? _connection;

  Future<Connection> get connection async {
    if (_connection != null && _connection!.isOpen) {
      return _connection!;
    }

    _connection = await Connection.open(
      Endpoint(
        host: DbConfig.host,
        port: int.parse(DbConfig.port),
        database: DbConfig.database,
        username: DbConfig.username,
        password: DbConfig.password,
      ),
      settings: const ConnectionSettings(sslMode: SslMode.require),
    );

    return _connection!;
  }

  Future<bool> testConnection() async {
    try {
      final conn = await connection;
      final result = await conn.execute('SELECT 1 AS ok');
      return result.first.first == 1;
    } catch (e) {
      debugPrint('$e');
      return false;
    }
  }

  Future<void> close() async {
    await _connection?.close();
    _connection = null;
  }
}