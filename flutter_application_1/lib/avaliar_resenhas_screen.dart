import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'api_service.dart';
import 'models.dart';
import 'detalhes_resenha_screen.dart';

class AvaliarResenhasScreen extends StatefulWidget {
  const AvaliarResenhasScreen({super.key});

  @override
  State<AvaliarResenhasScreen> createState() => _AvaliarResenhasScreenState();
}

class _AvaliarResenhasScreenState extends State<AvaliarResenhasScreen> {
  late Future<List<Resenha>> _resenhasFuture;

  @override
  void initState() {
    super.initState();
    _loadResenhas();
  }

  void _loadResenhas() {
    final api = Provider.of<ApiService>(context, listen: false);
    setState(() {
      _resenhasFuture = api.getResenhas().then((resenhas) async {
        final futures = resenhas.map((r) async {
          try {
            final leitura = await api.getLeitura(r.leituraId);
            return MapEntry(r, leitura);
          } catch (e) {
            return null;
          }
        });

        final results = await Future.wait(futures);
        return results.where((e) => e != null && e.value.notaResenha == null).map((e) => e!.key).toList();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Avaliar Resenhas'),
        backgroundColor: const Color(0xFF537D96),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Resenha>>(
        future: _resenhasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return const Center(child: Text('Erro ao carregar resenhas.'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Nenhuma resenha encontrada.'));
          }

          final resenhas = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: resenhas.length,
            itemBuilder: (context, index) {
              final resenha = resenhas[index];
              return _ResenhaTile(
                resenha: resenha,
                onAvaliado: _loadResenhas,
              );
            },
          );
        },
      ),
    );
  }
}

class _ResenhaTile extends StatelessWidget {
  final Resenha resenha;
  final VoidCallback onAvaliado;

  const _ResenhaTile({required this.resenha, required this.onAvaliado});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Leitura>(
      future: Provider.of<ApiService>(context, listen: false).getLeitura(resenha.leituraId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(child: ListTile(title: Text('Carregando...')));
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final leitura = snapshot.data!;
        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            title: Text(resenha.titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Aluno: ${leitura.nomeUsuario ?? 'N/A'} - Turma: ${leitura.turma ?? 'N/A'}'),
                Text('Livro: ${leitura.nomeLivro ?? 'N/A'}', style: const TextStyle(fontStyle: FontStyle.italic)),
              ],
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF537D96)),
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetalhesResenhaScreen(resenha: resenha, leitura: leitura),
                ),
              );
              if (result == true) {
                onAvaliado();
              }
            },
          ),
        );
      },
    );
  }
}