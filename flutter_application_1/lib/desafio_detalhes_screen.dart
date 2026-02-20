import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'api_service.dart';
import 'models.dart';

class DesafioDetalhesScreen extends StatefulWidget {
  final Desafio desafio;

  const DesafioDetalhesScreen({super.key, required this.desafio});

  @override
  State<DesafioDetalhesScreen> createState() => _DesafioDetalhesScreenState();
}

class _DesafioDetalhesScreenState extends State<DesafioDetalhesScreen> {
  late Future<List<Ranking>> _rankingFuture;
  bool _isParticipating = false;
  bool _isLoading = true;
  bool _isProfessor = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final api = Provider.of<ApiService>(context, listen: false);
    _rankingFuture = api.getRankingDesafio(widget.desafio.desafioId);

    try {
      final usuario = await api.getUsuarioLogado();
      final rankingUsuario = await api.getRanking(widget.desafio.desafioId, usuario.usuarioId);
      if (mounted) {
        setState(() {
          _isParticipating = rankingUsuario != null;
          _isProfessor = usuario.cargoId == 1;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _participar() async {
    setState(() => _isLoading = true);
    final api = Provider.of<ApiService>(context, listen: false);
    final success = await api.entrarDesafio(widget.desafio.desafioId);

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (success) {
          _isParticipating = true;
          _rankingFuture = api.getRankingDesafio(widget.desafio.desafioId); 
        }
      });
      
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Você entrou no desafio!')));
        Navigator.pop(context, 'ir_para_cadastro');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erro ao entrar no desafio.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do Desafio'),
        backgroundColor: const Color(0xFF537D96),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.desafio.nome,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF537D96)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.desafio.descricao,
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  if (!_isProfessor)
                    if (_isParticipating)
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context, 'ir_para_cadastro');
                        },
                        icon: const Icon(Icons.check_circle),
                        label: const Text('Registre seu progresso'),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF44A194), foregroundColor: Colors.white),
                      )
                    else
                      ElevatedButton(
                        onPressed: _participar,
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF537D96), foregroundColor: Colors.white),
                        child: const Text('PARTICIPAR'),
                      ),
                  const SizedBox(height: 32),
                  const Text(
                    'Ranking (Top 5)',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  FutureBuilder<List<Ranking>>(
                    future: _rankingFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                      if (snapshot.hasError) return const Text('Erro ao carregar ranking.');
                      if (!snapshot.hasData || snapshot.data!.isEmpty) return const Text('Seja o primeiro a participar!');

                      final ranking = snapshot.data!;
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: ranking.length > 5 ? 5 : ranking.length,
                        itemBuilder: (context, index) {
                          final item = ranking[index];
                          return ListTile(
                            leading: CircleAvatar(backgroundColor: const Color(0xFFEC8F8D), child: Text('${index + 1}º', style: const TextStyle(color: Colors.black))),
                            title: Text(item.nomeUsuario ?? 'Usuário'),
                            trailing: Text('${item.pontos} pts', style: const TextStyle(fontWeight: FontWeight.bold)),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }
}