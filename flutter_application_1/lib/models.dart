class LoginRequest {
  final String email;
  final String senha;

  LoginRequest({required this.email, required this.senha});

  Map<String, dynamic> toJson() => {
        'email': email,
        'senha': senha,
      };
}

class LoginResponse {
  final String token;

  LoginResponse({required this.token});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(token: json['token']);
  }
}

class Livro {
  final int livroId;
  final String nome;
  final String descricao;
  final String foto;
  final String autor;
  final int anoPublicacao;

  Livro({
    required this.livroId,
    required this.nome,
    required this.descricao,
    required this.foto,
    required this.autor,
    required this.anoPublicacao,
  });

  factory Livro.fromJson(Map<String, dynamic> json) {
    return Livro(
      livroId: json['livroId'] ?? 0,
      nome: json['nome'] ?? '',
      descricao: json['descricao'] ?? '',
      foto: json['foto'] ?? '',
      autor: json['autor'] ?? '',
      anoPublicacao: json['anoPublicacao'] ?? 0,
    );
  }
}

class Usuario {
  final int usuarioId;
  final String nome;
  final String email;
  final int cargoId;
  final String? disciplina;
  final String turma;
  final String citacao;
  final String descricao;
  final String? foto;

  Usuario({
    required this.usuarioId,
    required this.nome,
    required this.email,
    required this.cargoId,
    this.disciplina,
    required this.turma,
    required this.citacao,
    required this.descricao,
    this.foto,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      usuarioId: json['usuarioId'] ?? 0,
      nome: json['nome'] ?? '',
      email: json['email'] ?? '',
      cargoId: json['cargoId'] ?? 0,
      disciplina: json['disciplina'],
      turma: json['turma'] ?? '',
      citacao: json['citacao'] ?? '',
      descricao: json['descricao'] ?? '',
      foto: json['foto'],
    );
  }
}

class Leitura {
  final int leituraId;
  final int usuarioId;
  final int livroId;
  final int progresso;
  final int? notaAvaliacao;
  final int? notaResenha;
  final String? nomeUsuario;
  final String? nomeLivro;
  final String? turma;

  Leitura({
    required this.leituraId,
    required this.usuarioId,
    required this.livroId,
    required this.progresso,
    this.notaAvaliacao,
    this.notaResenha,
    this.nomeUsuario,
    this.nomeLivro,
    this.turma,
  });

  factory Leitura.fromJson(Map<String, dynamic> json) {
    return Leitura(
      leituraId: json['leituraId'] ?? 0,
      usuarioId: json['usuario'] != null ? json['usuario']['usuarioId'] : (json['usuarioId'] ?? 0),
      livroId: json['livro'] != null ? json['livro']['livroId'] : (json['livroId'] ?? 0),
      progresso: json['progresso'] ?? 0,
      notaAvaliacao: json['notaAvaliacao'],
      notaResenha: json['notaResenha'],
      nomeUsuario: json['usuario'] != null ? json['usuario']['nome'] : null,
      nomeLivro: json['livro'] != null ? json['livro']['nome'] : null,
      turma: json['usuario'] != null ? json['usuario']['turma'] : null,
    );
  }
}

class LivroRequest {
  final String nome;
  final String descricao;
  final String autor;
  final int anoPublicacao;
  final String? foto;

  LivroRequest({required this.nome, required this.descricao, required this.autor, required this.anoPublicacao, this.foto});

  Map<String, dynamic> toJson() => {
        'nome': nome,
        'descricao': descricao,
        'autor': autor,
        'anoPublicacao': anoPublicacao,
        'foto': foto,
      };
}

class LeituraRequest {
  final int livroId;
  final int progresso;

  LeituraRequest({required this.livroId, required this.progresso});

  Map<String, dynamic> toJson() => {
        'livroId': livroId,
        'progresso': progresso,
      };
}

class Desafio {
  final int desafioId;
  final String nome;
  final String descricao;
  final String dtFim;

  Desafio({required this.desafioId, required this.nome, required this.descricao, required this.dtFim});

  factory Desafio.fromJson(Map<String, dynamic> json) {
    return Desafio(
      desafioId: json['desafioId'] ?? 0,
      nome: json['nome'] ?? '',
      descricao: json['descricao'] ?? '',
      dtFim: json['dtFim'] ?? '',
    );
  }
}

class DesafioRequest {
  final String nome;
  final String descricao;
  final String dtInicio;
  final String dtFim;

  DesafioRequest({required this.nome, required this.descricao, required this.dtInicio, required this.dtFim});

  Map<String, dynamic> toJson() => {
        'nome': nome,
        'descricao': descricao,
        'dtInicio': dtInicio,
        'dtFim': dtFim,
      };
}

class Ranking {
  final int rankingId;
  final int pontos;
  final int posicao;
  final String? nomeUsuario;
  final int? cargoId;

  Ranking({required this.rankingId, required this.pontos, required this.posicao, this.nomeUsuario, this.cargoId});

  factory Ranking.fromJson(Map<String, dynamic> json) {
    return Ranking(
      rankingId: json['rankingId'] ?? 0,
      pontos: json['pontos'] ?? 0,
      posicao: json['posicao'] ?? 0,
      nomeUsuario: json['usuario'] != null ? json['usuario']['nome'] : null,
      cargoId: json['usuario'] != null ? json['usuario']['cargoId'] : null,
    );
  }
}

class ResenhaRequest {
  final int leituraId;
  final String titulo;
  final String resenha;

  ResenhaRequest({required this.leituraId, required this.titulo, required this.resenha});

  Map<String, dynamic> toJson() => {
        'leituraId': leituraId,
        'titulo': titulo,
        'resenha': resenha,
      };
}

class NotaAvaliacaoRequest {
  final int notaAvaliacao;

  NotaAvaliacaoRequest({required this.notaAvaliacao});

  Map<String, dynamic> toJson() => {
        'notaAvaliacao': notaAvaliacao,
      };
}

class NotaResenhaRequest {
  final int notaResenha;

  NotaResenhaRequest({required this.notaResenha});

  Map<String, dynamic> toJson() => {
        'notaResenha': notaResenha,
      };
}

class Resenha {
  final int resenhaId;
  final int leituraId;
  final String titulo;
  final String resenha;

  Resenha({required this.resenhaId, required this.leituraId, required this.titulo, required this.resenha});

  factory Resenha.fromJson(Map<String, dynamic> json) {
    return Resenha(
      resenhaId: json['resenhaId'] ?? 0,
      leituraId: json['leituraId'] ?? 0,
      titulo: json['titulo'] ?? '',
      resenha: json['resenha'] ?? '',
    );
  }
}