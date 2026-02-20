import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class ApiService {
  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8090';
    }
    return 'http://localhost:8090';
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<bool> login(String email, String senha) async {
    final url = Uri.parse('$baseUrl/usuarios/signin');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(LoginRequest(email: email, senha: senha).toJson()),
    );

    if (response.statusCode == 200) {
      final loginResponse = LoginResponse.fromJson(jsonDecode(response.body));
      await saveToken(loginResponse.token);
      return true;
    }
    return false;
  }

  Future<List<Livro>> getLivros() async {
    final url = Uri.parse('$baseUrl/livros');
    final headers = await _getHeaders();
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final List<dynamic> body = jsonDecode(response.body);
      return body.map((e) => Livro.fromJson(e)).toList();
    } else {
      throw Exception('Falha ao carregar livros');
    }
  }

  Future<bool> cadastrarLivro(String nome, String descricao, String autor, int ano) async {
    final url = Uri.parse('$baseUrl/livros');
    final headers = await _getHeaders();
    final body = LivroRequest(nome: nome, descricao: descricao, autor: autor, anoPublicacao: ano, foto: '').toJson();

    final response = await http.post(url, headers: headers, body: jsonEncode(body));
    return response.statusCode == 201;
  }

  Future<bool> cadastrarDesafio(String nome, String descricao, DateTime dtInicio, DateTime dtFim) async {
    final url = Uri.parse('$baseUrl/desafios');
    final headers = await _getHeaders();
    final start = "${dtInicio.year}-${dtInicio.month.toString().padLeft(2, '0')}-${dtInicio.day.toString().padLeft(2, '0')}";
    final end = "${dtFim.year}-${dtFim.month.toString().padLeft(2, '0')}-${dtFim.day.toString().padLeft(2, '0')}";
    final body = DesafioRequest(nome: nome, descricao: descricao, dtInicio: start, dtFim: end).toJson();

    final response = await http.post(url, headers: headers, body: jsonEncode(body));
    return response.statusCode == 201;
  }

  Future<List<Leitura>> getMinhasLeituras() async {
    final id = await _getUserIdFromToken();
    final url = Uri.parse('$baseUrl/leitura/usuario/$id');
    final headers = await _getHeaders();
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final List<dynamic> body = jsonDecode(response.body);
      return body.map((e) => Leitura.fromJson(e)).toList();
    } else {
      throw Exception('Falha ao carregar leituras');
    }
  }

  Future<List<Leitura>> getFeed() async {
    final url = Uri.parse('$baseUrl/leitura/feed');
    final headers = await _getHeaders();
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final List<dynamic> body = jsonDecode(response.body);
      return body.map((e) => Leitura.fromJson(e)).toList();
    } else {
      throw Exception('Falha ao carregar feed');
    }
  }

  Future<Usuario> getUsuario(int id) async {
    final url = Uri.parse('$baseUrl/usuarios/$id');
    final headers = await _getHeaders();
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      return Usuario.fromJson(jsonDecode(response.body));
    }
    throw Exception('Erro ao carregar perfil');
  }

  Future<Usuario> getUsuarioLogado() async {
    final id = await _getUserIdFromToken();
    return getUsuario(id);
  }

  Future<int> _getUserIdFromToken() async {
    final token = await getToken();
    if (token == null) throw Exception('Não autenticado');

    final parts = token.split('.');
    if (parts.length != 3) throw Exception('Token inválido');

    final payload = parts[1];
    final normalized = base64Url.normalize(payload);
    final resp = utf8.decode(base64Url.decode(normalized));
    final payloadMap = jsonDecode(resp);

    var idVal = payloadMap['usuarioId'] ?? payloadMap['id'];
    int? id;
    if (idVal is int) {
      id = idVal;
    } else if (idVal is String) {
      id = int.tryParse(idVal);
    } else if (payloadMap['sub'] != null) {
      id = int.tryParse(payloadMap['sub'].toString());
    }

    if (id != null) return id;
    throw Exception('ID não encontrado no token');
  }

  Future<bool> atualizarUsuario(int usuarioId, String nome, String email, int cargoId, String? disciplina, String turma, String citacao, String descricao, String? foto) async {
    final url = Uri.parse('$baseUrl/usuarios/$usuarioId');
    final headers = await _getHeaders();
    final body = {
      'nome': nome,
      'email': email,
      'cargoId': cargoId,
      'disciplina': disciplina,
      'turma': turma,
      'citacao': citacao,
      'descricao': descricao,
      'foto': foto,
    };

    final response = await http.put(url, headers: headers, body: jsonEncode(body));
    return response.statusCode == 200;
  }

  Future<bool> iniciarLeitura(int livroId) async {
    final url = Uri.parse('$baseUrl/leitura');
    final headers = await _getHeaders();
    final body = LeituraRequest(livroId: livroId, progresso: 0).toJson();

    final response = await http.post(url, headers: headers, body: jsonEncode(body));
    return response.statusCode == 201;
  }

  Future<bool> atualizarProgresso(int leituraId, int livroId, int novoProgresso) async {
    final url = Uri.parse('$baseUrl/leitura/$leituraId');
    final headers = await _getHeaders();
    final body = LeituraRequest(livroId: livroId, progresso: novoProgresso).toJson();

    final response = await http.put(url, headers: headers, body: jsonEncode(body));
    return response.statusCode == 200;
  }

  Future<Leitura> getLeitura(int id) async {
    final url = Uri.parse('$baseUrl/leitura/$id');
    final headers = await _getHeaders();
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      return Leitura.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Falha ao carregar leitura');
    }
  }

  Future<Ranking?> getRanking(int desafioId, int usuarioId) async {
    final url = Uri.parse('$baseUrl/ranking/search?desafioId=$desafioId&usuarioId=$usuarioId');
    final headers = await _getHeaders();
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final dynamic body = jsonDecode(response.body);
      if (body is List) {
        if (body.isNotEmpty) return Ranking.fromJson(body.first);
        return null;
      }
      return Ranking.fromJson(body);
    }
    return null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Future<bool> enviarResenha(int leituraId, String titulo, String resenha) async {
    final url = Uri.parse('$baseUrl/resenhas');
    final headers = await _getHeaders();
    final body = ResenhaRequest(leituraId: leituraId, titulo: titulo, resenha: resenha).toJson();

    final response = await http.post(url, headers: headers, body: jsonEncode(body));
    return response.statusCode == 201;
  }

  Future<bool> atualizarNotaAvaliacao(int leituraId, int nota) async {
    final url = Uri.parse('$baseUrl/leitura/$leituraId/nota-avaliacao');
    final headers = await _getHeaders();
    final body = NotaAvaliacaoRequest(notaAvaliacao: nota).toJson();

    final response = await http.put(url, headers: headers, body: jsonEncode(body));
    return response.statusCode == 200;
  }

  Future<bool> atualizarNotaResenha(int leituraId, int nota) async {
    final url = Uri.parse('$baseUrl/leitura/$leituraId/nota-resenha');
    final headers = await _getHeaders();
    final body = NotaResenhaRequest(notaResenha: nota).toJson();

    final response = await http.put(url, headers: headers, body: jsonEncode(body));
    return response.statusCode == 200;
  }

  Future<List<Resenha>> getResenhas() async {
    final url = Uri.parse('$baseUrl/resenhas');
    final headers = await _getHeaders();
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final List<dynamic> body = jsonDecode(response.body);
      return body.map((e) => Resenha.fromJson(e)).toList();
    } else {
      throw Exception('Falha ao carregar resenhas');
    }
  }

  Future<List<Desafio>> getDesafios() async {
    final url = Uri.parse('$baseUrl/desafios');
    final headers = await _getHeaders();
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final List<dynamic> body = jsonDecode(response.body);
      return body.map((e) => Desafio.fromJson(e)).toList();
    } else {
      throw Exception('Falha ao carregar desafios');
    }
  }

  Future<List<Ranking>> getRankingDesafio(int desafioId) async {
    final url = Uri.parse('$baseUrl/ranking/desafio/$desafioId');
    final headers = await _getHeaders();
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      final List<dynamic> body = jsonDecode(response.body);
      return body.map((e) => Ranking.fromJson(e)).where((r) => r.cargoId == 2).toList();
    } else {
      throw Exception('Falha ao carregar ranking do desafio');
    }
  }

  Future<bool> entrarDesafio(int desafioId) async {
    final usuario = await getUsuarioLogado();
    final url = Uri.parse('$baseUrl/ranking');
    final headers = await _getHeaders();
    final body = {
      'desafioId': desafioId,
      'userId': usuario.usuarioId,
      'pontos': 0
    };

    final response = await http.post(url, headers: headers, body: jsonEncode(body));
    return response.statusCode == 201;
  }
}