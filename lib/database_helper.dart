import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // Criamos uma única instância (Singleton) para não abrir o banco várias vezes
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Função que verifica se o banco já existe ou se precisa ser aberto
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('notas_free.db');
    return _database!;
  }

  // Define o caminho no celular onde o arquivo .db será salvo
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB, // Chama a função abaixo se for a primeira vez
    );
  }

  // Aqui entra o SQL.
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        conteudo TEXT NOT NULL,
        data_criacao TEXT NOT NULL
      )
    ''');
  }
  // Função para inserir uma nova nota no banco
  Future<int> insertNota(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('notas', row); // O sqflite facilita o INSERT usando um Map
  }
  // Função para buscar todas as notas (SELECT)
  Future<List<Map<String, dynamic>>> queryAllNotas() async {
    Database db = await instance.database;
    return await db.query('notas', orderBy: 'data_criacao DESC'); // Equivale a: SELECT * FROM notas ORDER BY data_criacao DESC
  }
  // Função para atualizar uma nota existente
  Future<int> updateNota(Map<String, dynamic> row) async {
    final db = await instance.database;
    int id = row['id']; // Precisamos do ID para saber qual linha atualizar
    // Equivale a: UPDATE notas SET titulo = ?, conteudo = ? WHERE id = ?
    return await db.update(
      'notas',
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  // Função para deletar uma nota pelo ID
  Future<int> deleteNota(int id) async {
    final db = await instance.database;
    // Equivale a: DELETE FROM notas WHERE id = ?
    return await db.delete(
      'notas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  // Função para fechar o banco (opcional, mas boa prática)
  Future close() async {
    final db = await instance.database;
    db.close();
  }

}