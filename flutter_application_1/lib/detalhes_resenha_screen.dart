import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'api_service.dart';
import 'models.dart';

class DetalhesResenhaScreen extends StatefulWidget {
  final Resenha resenha;
  final Leitura leitura;

  const DetalhesResenhaScreen({super.key, required this.resenha, required this.leitura});

  @override
  State<DetalhesResenhaScreen> createState() => _DetalhesResenhaScreenState();
}

class _DetalhesResenhaScreenState extends State<DetalhesResenhaScreen> {
  final _notaController = TextEditingController();
  bool _isLoading = false;

  void _avaliar() async {
    final nota = int.tryParse(_notaController.text);
    if (nota == null || nota < 0 || nota > 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Insira uma nota válida (0-10).')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final api = Provider.of<ApiService>(context, listen: false);
    final success = await api.atualizarNotaResenha(widget.resenha.leituraId, nota);
    
    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nota atribuída com sucesso!')),
        );
        Navigator.pop(context, true); 
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao atribuir nota.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Avaliar Resenha'),
        backgroundColor: const Color(0xFF537D96),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Aluno: ${widget.leitura.nomeUsuario ?? 'Desconhecido'}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('Turma: ${widget.leitura.turma ?? 'N/A'}', style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 8),
                    Text('Livro: ${widget.leitura.nomeLivro ?? 'Desconhecido'}', style: const TextStyle(fontStyle: FontStyle.italic)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(widget.resenha.titulo, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF537D96))),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(widget.resenha.resenha, style: const TextStyle(fontSize: 16, height: 1.5)),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _notaController,
              decoration: const InputDecoration(
                labelText: 'Nota (0-10)',
                border: OutlineInputBorder(),
                helperText: 'Atribua uma nota de 0 a 10 para esta resenha.',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _avaliar,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF537D96),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('CONFIRMAR NOTA', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}