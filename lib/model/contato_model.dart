//UMA CLASSE DEVE TER O NOME COM A PRIMEIRA LETRA MAIUSCULA E RECOMENDASE USAR O MESMO NOME DO ARQUIVO
class ContatoModel {
  final String nome;
  final int? id;
  final String telefone;
  final String? email;
  final int? status;

  ContatoModel({
  this.id,
  required this.telefone,
  required this.nome, 
  this.email,
  this.status,
  });

  factory ContatoModel.fromMap(Map<String, dynamic> map){
    return ContatoModel(
    telefone: map ['telefone'],
    nome: map ['nome'], 
    email: map ['email'],
    id: map ['id'],
    status: map ['status']
    );
  }

  //Map para objeto
  Map<String, dynamic> toMap(){
    return {
      'nome': nome,
      'telefone': telefone,
      'email': email,
      'id': id,
      'status': status,
    };
  }
}
