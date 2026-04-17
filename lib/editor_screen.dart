import 'package:flutter/material.dart';
import 'package:notas_free/database_helper.dart';

class EditorScreen extends StatefulWidget {
  final Map<String, dynamic>? nota; // Nota que pode ser nulo (se for nulo, é uma nova nota)
  final String? conteudoArquivo;        // Para conteúdo do TXT
  final String? caminhoArquivo;         // Mantido para referência de leitura do txt, se necessário
  final String? tituloArquivo;
  const EditorScreen({
    super.key,
    this.nota,
    this.conteudoArquivo,
    this.caminhoArquivo,
    this.tituloArquivo,
  });


  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  // Os controladores capturam o que é digitado
  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _conteudoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Se passamos uma nota, preenchemos os controladores
    if (widget.nota != null) {
      _tituloController.text = widget.nota!['titulo'];
      _conteudoController.text = widget.nota!['conteudo'];
    } else if (widget.conteudoArquivo != null) {
      // Se for arquivo, preenchemos com os dados do TXT
      _tituloController.text = widget.tituloArquivo ?? "";
      _conteudoController.text = widget.conteudoArquivo!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Editar Nota", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF2B4F95),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () async {
              final navigator = Navigator.of(context); // Guarda o navegador antes do await
              String titulo = _tituloController.text;
              String conteudo = _conteudoController.text;
              // Só prossegue se houver algo escrito
              if (titulo.isNotEmpty || conteudo.isNotEmpty) {
                // Criamos o Map base (com os dados da tela)
                Map<String, dynamic> notaParaSalvar = {
                  'titulo': titulo,
                  'conteudo': conteudo,
                };

                if (widget.nota == null) {
                  // É uma nota NOVA, Adicionamos a data de criação apenas agora
                  notaParaSalvar['data_criacao'] = DateTime.now().toString().substring(0, 16);
                  await DatabaseHelper.instance.insertNota(notaParaSalvar); // Chamamos o INSERT
                } else {
                  // CASO: Edição de Nota Existente. Mantemos a data original que veio do banco e adicionamos o ID
                  notaParaSalvar['data_criacao'] = widget.nota!['data_criacao'];
                  notaParaSalvar['id'] = widget.nota!['id'];
                  await DatabaseHelper.instance.updateNota(notaParaSalvar);
                }
              }
              navigator.pop(); // Usa a variável guardada
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Campo para o Título
            TextField(
              controller: _tituloController,
              textCapitalization: TextCapitalization.sentences, // primeira letra maiuscula
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: "Título",
                border: InputBorder.none, // Retira a linha de baixo
              ),
            ),
            const Divider(), // Uma linha sutil separando
            // Campo para o Conteúdo (Ocupa o resto da tela)
            Expanded(
              child: TextField(
                controller: _conteudoController,
                textCapitalization: TextCapitalization.sentences, // primeira letra maiuscula
                maxLines: null, // Permite infinitas linhas
                expands: true,  // Faz o campo ocupar tod0 o espaço disponível
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  hintText: "Comece a digitar...",
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Boa prática: limpar os controladores quando a tela fechar
  @override
  void dispose() {
    _tituloController.dispose();
    _conteudoController.dispose();
    super.dispose();
  }
}