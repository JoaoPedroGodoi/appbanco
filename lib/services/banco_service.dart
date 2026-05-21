import 'package:appbanco/model/contato_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class BancoService {
  Database? bancoDeDados;

  Future<Database> abriBanco() async {
    if (bancoDeDados != null) {
      return bancoDeDados!;
    }
    //data/user/0/com.seuapp/databases/contatos.db
    final caminho = join(await getDatabasesPath(), 'contatos.db');
    bancoDeDados = await openDatabase(
      caminho,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE contatos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT,
        email TEXT, 
        telefone TEXT,
        status INTEGER
        )''');
      },
    );
    return bancoDeDados!;
  }

  //CRUD
  Future<List<ContatoModel>> obterContatos() async {
    try {
      final db = await abriBanco();
      final List<Map<String, dynamic>> dados = await db.query("contatos");
      final lista = dados.map((item) => ContatoModel.fromMap(item)).toList();
      return lista;
    } catch (erro) {
      print(erro.toString());
      return [];
    }
  }

  Future<int> inserirContato(ContatoModel contato) async {
    try {
      final db = await abriBanco();
      final id = await db.insert('contatos', contato.toMap());
      return id;
    } catch (erro) {
      return 0;
    }
  }

  Future<int> atualizarContato(ContatoModel contato) async {
    try {
      final db = await abriBanco();
      final id = await db.update(
        'contatos', 
        contato.toMap(),
        where: 'id = ?',
        whereArgs: [contato.id],
        conflictAlgorithm: ConflictAlgorithm.replace
        );
      return id;
    } catch (erro) {
      return 0;
    }
  }
    Future<int> deletarContato(ContatoModel contato) async {
      final db = await abriBanco();
      final id = await db.delete(
        'contatos',
        where: 'id = ?',
        whereArgs: [contato.id],
        );
      return id;
  }
}
