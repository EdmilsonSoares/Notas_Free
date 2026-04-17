import 'package:flutter/material.dart';
import 'package:notas_free/editor_screen.dart';
import 'package:notas_free/database_helper.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';

void main() {
  runApp(const NotasFreeApp());
}

class NotasFreeApp extends StatelessWidget {
  const NotasFreeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const TelaInicial(),
    );
  }
}

class TelaInicial extends StatefulWidget {
  const TelaInicial({super.key});

  @override
  State<TelaInicial> createState() => _TelaInicialState();
}

class _TelaInicialState extends State<TelaInicial> {
  List<Map<String, dynamic>> notas = []; // Lista que virá do SQLite
  // Este métod0 roda assim que o App abre
  @override
  void initState() {
    super.initState();
    _atualizarNotas();
  }
  // Função para buscar as notas no banco (SELECT)
  void _atualizarNotas() async {
    final dados = await DatabaseHelper.instance.queryAllNotas();
    setState(() {
      notas = dados; // Atualiza a variável e manda o Flutter redesenhar a tela
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Notas Free",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        backgroundColor: const Color(0xFF2B4F95),
        actions: [
          IconButton(
            onPressed: () {
              // Ação de busca futura
            },
            icon: const Icon(Icons.search, color: Colors.white),
          )
        ],
      ),
      // AQUI CRIAMOS O MENU LATERAL
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF175DEA)),
              child: Text(
                "Menu",
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.file_open),
              title: const Text("Abrir arquivo .txt"),
              onTap: () {
                Navigator.pop(context); // Fecha o menu
                _abrirArquivoTxt();
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Configurações"),
              onTap: () {
                Navigator.pop(context);
                // Futura feature
              },
            ),
          ],
        ),
      ),

      // Se a lista estiver vazia, mostra mensagem. Se não, mostra a ListView.
      body: notas.isEmpty
          ? const Center(
              child: Text(
              "Nenhuma nota salva!",
              style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: notas.length,
              itemBuilder: (context, index) {
                final nota = notas[index];

                return Dismissible(
                  key: Key(nota['id'].toString()), // Chave única obrigatória
                  direction: DismissDirection.endToStart, // Arrastar da direita para a esquerda

                  // Fundo vermelho que aparece ao arrastar
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),

                  // A MÁGICA DA CONFIRMAÇÃO:
                  confirmDismiss: (direction) async {
                    return await showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text("Excluir Nota"),
                        content: const Text("Tem certeza que deseja apagar esta nota?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false), // Retorna FALSE
                            child: const Text("CANCELAR"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(true), // Retorna TRUE
                            child: const Text("EXCLUIR", style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },

                  // AÇÃO APÓS CONFIRMADO:
                  onDismissed: (direction) async {
                    await DatabaseHelper.instance.deleteNota(nota['id']);
                    _atualizarNotas(); // Recarrega a lista do banco
                  },

                  child: ListTile(
                    title: Text(
                      nota["titulo"],
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w400),
                    ),
                    subtitle: Align(
                      alignment: Alignment.centerRight,
                      child: Text(nota["data_criacao"]),
                    ),
                    shape: const Border(bottom: BorderSide(color: Colors.black12)),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditorScreen(nota: nota), // Passa a nota atual
                        ),
                      );
                      _atualizarNotas(); // Atualiza a lista quando voltar
                    },
                  ),
                );
              },  // itemBuilder
          ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // O 'await' aqui espera você fechar a tela de edição
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const EditorScreen()),
          );
          _atualizarNotas(); // Quando voltar do Editor atualiza a lista!
        },
        backgroundColor: const Color(0xFF2B4F95),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
    );
  }

  Future<void> _abrirArquivoTxt() async {
    // 1. Abre o seletor de arquivos filtrando por .txt
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt'],
    );

    if (result != null && result.files.single.path != null) {
      // Para ler o conteúdo inicialmente, podemos usar o path de cache (que ainda funciona para leitura)
      File file = File(result.files.single.path!);
      String conteudo = await file.readAsString();
      String nomeArquivo = result.files.single.name;

      if (!mounted) return;
      // 2. Navega para a EditorScreen enviando o conteúdo do arquivo
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EditorScreen(
            conteudoArquivo: conteudo,
            tituloArquivo: nomeArquivo,
          ),
        ),
      );
    }
  }


}