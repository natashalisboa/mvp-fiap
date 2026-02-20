import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'api_service.dart';
import 'models.dart';

class ResenhaScreen extends StatefulWidget {
  final Leitura leitura;

  const ResenhaScreen({super.key, required this.leitura});

  @override
  State<ResenhaScreen> createState() => _ResenhaScreenState();
}

class _ResenhaScreenState extends State<ResenhaScreen> {
  final _tituloController = TextEditingController();
  final _resenhaController = TextEditingController();
  bool _isLoading = false;

  void _enviarResenha() async {
    if (_tituloController.text.isEmpty || _resenhaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha todos os campos.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final api = Provider.of<ApiService>(context, listen: false);
    final success = await api.enviarResenha(
      widget.leitura.leituraId,
      _tituloController.text,
      _resenhaController.text,
    );

    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Resenha enviada com sucesso!')),
      );
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao enviar resenha.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Resenha: ${widget.leitura.nomeLivro}'),
        backgroundColor: const Color(0xFF537D96),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _tituloController,
              decoration: const InputDecoration(
                labelText: 'Título da Resenha',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _resenhaController,
              decoration: const InputDecoration(
                labelText: 'Sua opinião sobre o livro',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 8,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _enviarResenha,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF537D96),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('ENVIAR RESENHA', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}