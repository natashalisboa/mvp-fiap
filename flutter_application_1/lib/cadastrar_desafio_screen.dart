import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'api_service.dart';
import 'package:intl/intl.dart';

class CadastrarDesafioScreen extends StatefulWidget {
  const CadastrarDesafioScreen({super.key});

  @override
  State<CadastrarDesafioScreen> createState() => _CadastrarDesafioScreenState();
}

class _CadastrarDesafioScreenState extends State<CadastrarDesafioScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _descricaoController = TextEditingController();
  final _dtInicioController = TextEditingController();
  final _dtFimController = TextEditingController();
  
  DateTime? _dtInicio;
  DateTime? _dtFim;
  bool _isLoading = false;

  Future<void> _selectDate(BuildContext context, bool isInicio) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        if (isInicio) {
          _dtInicio = picked;
          _dtInicioController.text = DateFormat('dd/MM/yyyy').format(picked);
        } else {
          _dtFim = picked;
          _dtFimController.text = DateFormat('dd/MM/yyyy').format(picked);
        }
      });
    }
  }

  void _cadastrar() async {
    if (_formKey.currentState!.validate()) {
      if (_dtInicio == null || _dtFim == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selecione as datas de início e fim.')),
        );
        return;
      }

      setState(() => _isLoading = true);
      final api = Provider.of<ApiService>(context, listen: false);
      
      final success = await api.cadastrarDesafio(
        _nomeController.text,
        _descricaoController.text,
        _dtInicio!,
        _dtFim!,
      );

      setState(() => _isLoading = false);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Desafio cadastrado com sucesso!')),
        );
        Navigator.pop(context);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erro ao cadastrar desafio.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cadastrar Novo Desafio'),
        backgroundColor: const Color(0xFF537D96),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nomeController,
                decoration: const InputDecoration(labelText: 'Nome do Desafio', border: OutlineInputBorder()),
                validator: (value) => value == null || value.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descricaoController,
                decoration: const InputDecoration(labelText: 'Descrição', border: OutlineInputBorder(), alignLabelWithHint: true),
                maxLines: 3,
                validator: (value) => value == null || value.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dtInicioController,
                decoration: const InputDecoration(labelText: 'Data de Início', border: OutlineInputBorder(), suffixIcon: Icon(Icons.calendar_today)),
                readOnly: true,
                onTap: () => _selectDate(context, true),
                validator: (value) => value == null || value.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dtFimController,
                decoration: const InputDecoration(labelText: 'Data de Fim', border: OutlineInputBorder(), suffixIcon: Icon(Icons.calendar_today)),
                readOnly: true,
                onTap: () => _selectDate(context, false),
                validator: (value) => value == null || value.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _cadastrar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF537D96),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('CADASTRAR', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}