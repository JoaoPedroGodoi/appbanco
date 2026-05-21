import 'package:appbanco/model/contato_model.dart';
import 'package:appbanco/services/banco_service.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  //==============================================================================
  BancoService banco = BancoService();
  List<ContatoModel> _listaContatos = [];

  @override
  void initState() {
    super.initState();
    _carregarLista();
  }

  void _carregarLista() async {
    final contatos = await banco.obterContatos();
    setState(() {
      _listaContatos = contatos;
    });
    print(_listaContatos.length);
  }

  void abrirFormulario(ContatoModel? contato) {
    final nomeController = TextEditingController(text: contato?.nome ?? '');
    final telefoneController = TextEditingController(
      text: contato?.telefone ?? '',
    );
    final emailController = TextEditingController(text: contato?.email ?? '');
    int status = contato?.status ?? 0;

    showDialog(
      context: context,
      builder: (context) {
        //janela pop-up
        return AlertDialog(
          title: Text(contato?.id == 0 ? "Cadastro" : "Editar contato"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: InputDecoration(labelText: 'Nome'),
                  controller: nomeController,
                ),
                TextField(
                  decoration: InputDecoration(labelText: 'Telefone'),
                  controller: telefoneController,
                ),
                TextField(
                  decoration: InputDecoration(labelText: 'Email'),
                  controller: emailController,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Cancelar'),
            ),
            TextButton(onPressed: (){
              final dadosContato = ContatoModel(
              id: contato?.id,
              telefone: telefoneController.text,
              nome: nomeController.text,
              email: emailController.text
              );
              _salvarContato(dadosContato);
            },
            child: Text('Salvar'))
          ],
        );
      },
    );
  }

  void _salvarContato(ContatoModel dadosContato) async {
    bool modoEdicao = dadosContato.id == null;


    if(modoEdicao) {
      await banco.atualizarContato(dadosContato);
    }else {
      await banco.inserirContato(dadosContato);
    }
    Navigator.pop(context);
    _carregarLista();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(modoEdicao ? 'Contato \nSalvo' : 'Contato Atualizado'), 
      ),
    );
  }

  //fecha a janela do funcionário 
  

  //==============================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(), //cabeçalho

      body: RefreshIndicator(
        onRefresh: ()async => _carregarLista(),
        //true ? '' : ''
        child: _listaContatos.isEmpty ? Center(child: Text("Não exitem contatos cadastrados!")) : ListView.builder(itemCount: _listaContatos.length,
        itemBuilder: (context, index) {
          final contato = _listaContatos[index];
          return Card(
            margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              title: Text(contato.nome),
              subtitle: Text('${contato.email} - ${contato.telefone}'),
              leading: CircleAvatar(
                child: Icon(Icons.person_sharp),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(onPressed: () => abrirFormulario(contato), icon: Icon(Icons.edit)),
                    IconButton(onPressed: (){}, icon: Icon(Icons.delete)),
                  ],
                ),
            ),
          );
        },)
      ), //corpo do app
      drawer: Container(), //menu lateral esquerdo
      endDrawer: Container(), //menu lateral direito
      // bottomNavigationBar: BottomNavigationBar(
      //   currentIndex: 0,
      //   items: [BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home")],
      // ), // barra de navegação na base (rodapé)
      floatingActionButton: FloatingActionButton(onPressed: () => abrirFormulario(null),
      child: Icon(Icons.add)), //botão flutuante
      // bottomSheet: Container(), //barra de status ou rodapé
    );
  }
}
