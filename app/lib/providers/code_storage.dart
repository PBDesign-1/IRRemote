import 'package:IRRemote/widgets/send_code_widget.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:IRRemote/types/ir_protocol_catalog.dart';
import 'package:sqflite/sqflite.dart' as sql;
import 'package:path/path.dart' as path;
import 'package:sqflite/sqlite_api.dart';

class CodeStorageNotifier extends StateNotifier<List<IRCode>> {
  CodeStorageNotifier() : super([]);

  Future<Database> _getDatabase() async {
    final dbPath = await sql.getDatabasesPath();
    return await sql.openDatabase(
      path.join(dbPath, 'ir.db'),
      onCreate: (db, version) {
        db.execute("""
            CREATE TABLE codes(
              id TEXT PRIMARY KEY NOT NULL, 
              name TEXT NOT NULL,
              protocol TEXT DEFAULT 'NEC' NOT NULL,
              hex TEXT NOT NULL
            )
          """);
      },
      version: 1,
    );
  }

  void loadStorage() async {
    final db = await _getDatabase();
    final dbCodes = await db.query("codes");

    List<IRCode> codes = dbCodes
        .map((c) {
          final hex = c["hex"] as String?;
          final protocolName = c["protocol"] as String?;
          final id = c["id"] as String?;
          final name = c["name"] as String?;

          if (hex == null || protocolName == null) {
            return null;
          }

          try {
            final protocol = IrProtocolEntry.fromName(protocolName);
            return IRCode(protocol, hex, id: id, name: name);
          } catch (_) {
            return null;
          }
        })
        .whereType<IRCode>()
        .toList();
    state = codes;
  }

  List<IRCode> getCodes() {
    return state;
  }

  Future<void> addCode(String name, IRCode code) async {
    try {
      final db = await _getDatabase();
      await db.insert("codes", code.toJson(name));
      state = [...state, code];
    } catch (err) {
      throw Exception("Something went wrong");
    }
  }

  Future<void> deleteCode(IRCode code) async {
    try {
      final db = await _getDatabase();
      print(code.id);

      if (code.id != null) {
        await db.delete("codes", where: "id='${code.id}'");
        state = [...state.where((c) => c.id != code.id)];
      }
    } catch (err) {
      throw Exception("Failed to delete code with id ${code.id}");
    }
  }
}

final codeStorageProvider =
    StateNotifierProvider<CodeStorageNotifier, List<IRCode>>((ref) {
      final notifier = CodeStorageNotifier();
      notifier.loadStorage();
      return notifier;
    });
