import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'api_service.dart';
import 'models.dart';

class QuizScreen extends StatefulWidget {
  final Leitura leitura;

  const QuizScreen({super.key, required this.leitura});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _finished = false;

  final List<Map<String, Object>> _questions = [
    {
      'question': 'Qual é o tema principal deste livro?',
      'answers': ['Romance', 'Ficção Científica', 'Terror', 'Biografia'],
      'correctIndex': 0,
    },
    {
      'question': 'Quem é o protagonista da história?',
      'answers': ['O vilão', 'O narrador', 'Um personagem secundário', 'Não há protagonista'],
      'correctIndex': 1,
    },
    {
      'question': 'Em que época se passa a história?',
      'answers': ['Futuro', 'Presente', 'Século XIX', 'Idade Média'],
      'correctIndex': 2,
    },
    {
      'question': 'Qual o conflito central?',
      'answers': ['Guerra', 'Amor proibido', 'Traição', 'Vingança'],
      'correctIndex': 2,
    },
    {
      'question': 'Como termina o livro?',
      'answers': ['Final feliz', 'Final trágico', 'Final aberto', 'Cliffhanger'],
      'correctIndex': 2,
    },
    {
      'question': 'Qual a nacionalidade do autor?',
      'answers': ['Brasileira', 'Americana', 'Inglesa', 'Francesa'],
      'correctIndex': 0,
    },
    {
      'question': 'O livro foi adaptado para filme?',
      'answers': ['Sim', 'Não', 'Talvez', 'Em produção'],
      'correctIndex': 0,
    },
    {
      'question': 'Qual o estilo literário?',
      'answers': ['Realismo', 'Romantismo', 'Modernismo', 'Barroco'],
      'correctIndex': 0,
    },
    {
      'question': 'Onde se passa a maior parte da trama?',
      'answers': ['Rio de Janeiro', 'São Paulo', 'Bahia', 'Exterior'],
      'correctIndex': 0,
    },
    {
      'question': 'Você recomendaria este livro?',
      'answers': ['Sim', 'Não', 'Talvez', 'Com certeza'],
      'correctIndex': 3,
    },
  ];

  void _answerQuestion(int selectedIndex) async {
    if (selectedIndex == _questions[_currentQuestionIndex]['correctIndex']) {
      _score++;
    }

    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    } else {
      setState(() {
        _finished = true;
      });
      final api = Provider.of<ApiService>(context, listen: false);
      await api.atualizarNotaAvaliacao(widget.leitura.leituraId, _score);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Quiz: ${widget.leitura.nomeLivro}'),
        backgroundColor: const Color(0xFF537D96),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _finished ? _buildResult() : _buildQuiz(),
      ),
    );
  }

  Widget _buildQuiz() {
    final question = _questions[_currentQuestionIndex];
    final answers = question['answers'] as List<String>;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Questão ${_currentQuestionIndex + 1} de ${_questions.length}',
          style: const TextStyle(fontSize: 18, color: Colors.grey),
        ),
        const SizedBox(height: 16),
        Text(
          question['question'] as String,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        ...answers.asMap().entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: ElevatedButton(
              onPressed: () => _answerQuestion(entry.key),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: const Color(0xFF537D96).withOpacity(0.1),
                foregroundColor: const Color(0xFF537D96),
              ),
              child: Text(entry.value, style: const TextStyle(fontSize: 16)),
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildResult() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.emoji_events, size: 80, color: Color(0xFFEC8F8D)),
          const SizedBox(height: 24),
          const Text('Quiz Finalizado!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Text('Você acertou $_score de ${_questions.length} questões.', style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF537D96), foregroundColor: Colors.white),
            child: const Text('Voltar para Leituras'),
          ),
        ],
      ),
    );
  }
}