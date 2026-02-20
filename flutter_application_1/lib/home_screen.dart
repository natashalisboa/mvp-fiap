import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'api_service.dart';
import 'models.dart';
import 'login_screen.dart';
import 'quiz_screen.dart';
import 'resenha_screen.dart';
import 'desafio_detalhes_screen.dart';
import 'cadastrar_livro_screen.dart';
import 'cadastrar_desafio_screen.dart';
import 'avaliar_resenhas_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 1;
  late Future<List<Livro>> _livrosFuture;
  late Future<List<Leitura>> _leiturasFuture;
  late Future<List<Resenha>> _resenhasFuture;
  late Future<List<Leitura>> _feedFuture;
  late Future<Usuario> _usuarioFuture;
  late Future<Ranking?> _rankingFuture;
  late Future<List<dynamic>> _bibliotecaFuture;
  late Future<List<dynamic>> _leiturasTabFuture;
  
  final _citacaoController = TextEditingController();
  final _descricaoController = TextEditingController();
  bool _isPerfilInitialized = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _citacaoController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  void _loadData() {
    final api = Provider.of<ApiService>(context, listen: false);
    _livrosFuture = api.getLivros();
    _leiturasFuture = api.getMinhasLeituras();
    _resenhasFuture = api.getResenhas();
    _feedFuture = api.getFeed();
    _usuarioFuture = api.getUsuarioLogado();
    
    _bibliotecaFuture = Future.wait([_livrosFuture, _leiturasFuture]);
    _leiturasTabFuture = Future.wait([_leiturasFuture, _resenhasFuture]);
    
    _rankingFuture = _usuarioFuture.then((usuario) async {
      if (usuario.cargoId == 1) return null;
      final desafios = await api.getDesafios();
      if (desafios.isNotEmpty) {
        return api.getRanking(desafios.first.desafioId, usuario.usuarioId);
      }
      return null;
    }).catchError((_) => null);
  }

  void _logout() {
    Provider.of<ApiService>(context, listen: false).logout();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  String _getLivroNome(int id, String? nomeOriginal) {
    const nomes = {
      1: 'Dom Casmurro',
      2: 'O Cortiço',
      3: 'Iracema',
      4: 'Capitães da Areia',
      5: 'Memórias Póstumas de Brás Cubas',
    };
    return nomes[id] ?? nomeOriginal ?? 'Livro $id';
  }

  String _getLivroFoto(int id, String? fotoOriginal) {
    if (fotoOriginal != null && fotoOriginal.isNotEmpty) return fotoOriginal;
    const fotos = {
      1: 'lib/assets/books_covers/dom_casmurro.jpg', 
      2: 'lib/assets/books_covers/o_cortico.jpg', 
      3: 'lib/assets/books_covers/iracema.jpg', 
      4: 'lib/assets/books_covers/capitaes_de_areia.jpg', 
      5: 'lib/assets/books_covers/memorias_postumas.jpg', 
    };
    return fotos[id] ?? '';
  }

  Widget _buildLivroImage(int id, String? fotoOriginal) {
    final path = _getLivroFoto(id, fotoOriginal);
    if (path.isNotEmpty) {
      if (path.startsWith('http')) {
        return Image.network(
          path,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const Icon(Icons.book, color: Colors.grey),
        );
      }
      return Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.book, color: Colors.grey),
      );
    }
    return const Icon(Icons.book, color: Colors.grey);
  }

  void _showUpdateProgressModal(BuildContext context, Leitura leitura) {
    int novoProgresso = leitura.progresso;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  left: 24,
                  right: 24,
                  top: 24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Atualizar Progresso', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 150,
                      width: 100,
                      child: _buildLivroImage(leitura.livroId, null),
                    ),
                    const SizedBox(height: 16),
                    Text(_getLivroNome(leitura.livroId, leitura.nomeLivro), style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 24),
                    Text('$novoProgresso%', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Color(0xFF537D96))),
                    Slider(
                      value: novoProgresso.toDouble(),
                      min: 0,
                      max: 100,
                      divisions: 100,
                      label: novoProgresso.toString(),
                      onChanged: (double value) {
                        setModalState(() {
                          novoProgresso = value.toInt();
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () async {
                        final api = Provider.of<ApiService>(context, listen: false);
                        final success = await api.atualizarProgresso(leitura.leituraId, leitura.livroId, novoProgresso);
                        if (success && mounted) {
                          Navigator.pop(context); 
                          setState(() {
                            _leiturasFuture = api.getMinhasLeituras(); 
                            _leiturasTabFuture = Future.wait([_leiturasFuture, _resenhasFuture]);
                            _feedFuture = api.getFeed();
                          });
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Progresso atualizado!')));
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF537D96),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: const Text('Salvar Progresso'),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Múltipla Escolha'),
        backgroundColor: const Color(0xFF537D96),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        top: false,
        child: _buildBody(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // Necessário para mais de 3 itens
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_events),
            label: 'Desafio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.rss_feed),
            label: 'Feed',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            label: 'Cadastrar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: 'Descubra',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFFEC8F8D),
        backgroundColor: const Color(0xFF537D96),
        unselectedItemColor: Colors.white70,
        onTap: _onItemTapped,
      ),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildDesafioTab();
      case 1:
        return _buildFeedTab();
      case 2:
        return _buildCadastrarTab();
      case 3:
        return _buildDescubraTab();
      case 4:
        return _buildPerfilTab();
      default:
        return _buildDesafioTab();
    }
  }

  // 1. Desafio
  Widget _buildDesafioTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Bem-vindo aos Desafios!',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF537D96)),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          const Text(
            'Participe de competições literárias, acumule pontos lendo livros e suba no ranking da sua turma. Desafie-se a ler mais!',
            style: TextStyle(fontSize: 16, color: Colors.black87),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          const Text(
            'Desafio Ativo',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          FutureBuilder<List<Desafio>>(
            future: Provider.of<ApiService>(context, listen: false).getDesafios(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('Erro ao carregar desafios.')));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('Nenhum desafio ativo no momento.')));
              }

              final desafio = snapshot.data!.first; 
              return GestureDetector(
                onTap: () async {
                  final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => DesafioDetalhesScreen(desafio: desafio)));
                  if (result == 'ir_para_cadastro') {
                    _onItemTapped(2);
                  }
                },
                child: Card(
                  elevation: 4,
                  color: const Color(0xFF537D96),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        const Icon(Icons.emoji_events, size: 50, color: Color(0xFFEC8F8D)),
                        const SizedBox(height: 16),
                        Text(
                          desafio.nome,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Toque para ver detalhes',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // 2. Feed
  Widget _buildFeedTab() {
    return Column(
      children: [
        _buildUserInfoCard(),
        Expanded(
          child: FutureBuilder<List<Leitura>>(
            future: _feedFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
              if (snapshot.hasError) return const Center(child: Text('Erro ao carregar feed.'));
              if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('Nenhuma atividade recente.'));

              return ListView.builder(
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  final item = snapshot.data![index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF537D96),
                      child: Text(item.nomeUsuario?.substring(0, 1).toUpperCase() ?? 'U', style: const TextStyle(color: Colors.white)),
                    ),
                    title: RichText(
                      text: TextSpan(
                        style: const TextStyle(color: Colors.black),
                        children: [
                          TextSpan(text: item.nomeUsuario ?? 'Alguém', style: const TextStyle(fontWeight: FontWeight.bold)),
                          const TextSpan(text: ' atualizou o progresso em '),
                          TextSpan(text: item.nomeLivro ?? 'um livro', style: const TextStyle(fontStyle: FontStyle.italic)),
                        ],
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        LinearProgressIndicator(value: item.progresso / 100, color: const Color(0xFF44A194), backgroundColor: Colors.grey[200]),
                        Text('${item.progresso}%', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                    trailing: SizedBox(width: 45, height: 70, child: _buildLivroImage(item.livroId, null)),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildUserInfoCard() {
    return FutureBuilder<Usuario>(
      future: _usuarioFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final usuario = snapshot.data!;
        
        return Card(
          margin: const EdgeInsets.all(16),
          color: const Color(0xFF537D96).withOpacity(0.1),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF537D96),
                  child: Text(usuario.nome.isNotEmpty ? usuario.nome[0].toUpperCase() : 'U', style: const TextStyle(color: Colors.white)),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(usuario.nome, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    if (usuario.cargoId == 1)
                      const Text('Docente', style: TextStyle(fontSize: 14, color: Colors.grey))
                    else
                      FutureBuilder<Ranking?>(
                        future: _rankingFuture,
                        builder: (context, rankingSnapshot) {
                          if (rankingSnapshot.connectionState == ConnectionState.waiting) {
                            return const Text('Carregando posição...', style: TextStyle(fontSize: 14, color: Colors.grey));
                          }
                          if (rankingSnapshot.hasData && rankingSnapshot.data != null) {
                            return Text('Posição no Ranking: ${rankingSnapshot.data!.posicao}º', style: const TextStyle(fontSize: 14, color: Color(0xFF537D96)));
                          }
                          return const Text('Não classificado', style: TextStyle(fontSize: 14, color: Colors.grey));
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 3. Cadastrar
  Widget _buildCadastrarTab() {
    return FutureBuilder<Usuario>(
      future: _usuarioFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return const Center(child: Text('Erro ao carregar perfil.'));
        }

        final usuario = snapshot.data!;

        if (usuario.cargoId == 1) {
          // Visão do Professor
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Painel do Professor',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF537D96)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                _buildProfessorCard(
                  icon: Icons.book,
                  title: 'Cadastrar Livro',
                  color: const Color(0xFF537D96),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const CadastrarLivroScreen()));
                  },
                ),
                const SizedBox(height: 16),
                _buildProfessorCard(
                  icon: Icons.emoji_events,
                  title: 'Cadastrar Desafio',
                  color: const Color(0xFF44A194),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const CadastrarDesafioScreen()));
                  },
                ),
                const SizedBox(height: 16),
                _buildProfessorCard(
                  icon: Icons.rate_review,
                  title: 'Avaliar Resenha',
                  color: const Color(0xFFEC8F8D),
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const AvaliarResenhasScreen()));
                  },
                ),
              ],
            ),
          );
        }

        // Visão do Aluno (Padrão)
        return DefaultTabController(
          length: 2,
          child: Column(
            children: [
              const TabBar(
                labelColor: Color(0xFF537D96),
                tabs: [
                  Tab(text: 'Em Andamento'),
                  Tab(text: 'Nova Leitura'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildLeiturasTab(), 
                    _buildBibliotecaTab(), 
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfessorCard({required IconData icon, required String title, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        color: color,
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Row(
            children: [
              Icon(icon, size: 40, color: Colors.white),
              const SizedBox(width: 24),
              Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const Spacer(),
              const Icon(Icons.arrow_forward_ios, color: Colors.white70),
            ],
          ),
        ),
      ),
    );
  }

  // 4. Descubra - Fakedoor
  Widget _buildDescubraTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.rocket_launch, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Novidades em breve!',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Estamos preparando uma experiência incrível de descoberta de livros para você.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  // 5. Perfil
  Widget _buildPerfilTab() {
    return FutureBuilder<Usuario>(
      future: _usuarioFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return const Center(child: Text('Erro ao carregar perfil.'));
        
        final usuario = snapshot.data!;
        
        if (!_isPerfilInitialized) {
          _citacaoController.text = usuario.citacao;
          _descricaoController.text = usuario.descricao;
          _isPerfilInitialized = true;
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const CircleAvatar(radius: 50, backgroundColor: Color(0xFF537D96), child: Icon(Icons.person, size: 50, color: Colors.white)),
              const SizedBox(height: 16),
              Text(usuario.nome, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Text(usuario.cargoId == 1 ? 'Docente' : 'Turma: ${usuario.turma}', style: const TextStyle(fontSize: 16, color: Colors.grey)),
              const Divider(height: 32),
              TextFormField(
                controller: _citacaoController,
                decoration: const InputDecoration(
                  labelText: 'Citação Favorita',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.format_quote),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descricaoController,
                decoration: const InputDecoration(
                  labelText: 'Sobre Mim',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.info_outline),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  final api = Provider.of<ApiService>(context, listen: false);
                  final success = await api.atualizarUsuario(
                    usuario.usuarioId,
                    usuario.nome,
                    usuario.email,
                    usuario.cargoId,
                    usuario.disciplina,
                    usuario.turma,
                    _citacaoController.text,
                    _descricaoController.text,
                    usuario.foto,
                  );
                  if (success && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Perfil atualizado com sucesso!')),
                    );
                  } else if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Erro ao atualizar perfil.')),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF44A194),
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text('Salvar Alterações'),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: const Text('Sair'),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEC8F8D), foregroundColor: Colors.white),
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildBibliotecaTab() {
    return FutureBuilder<List<dynamic>>(
      future: _bibliotecaFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Erro: ${snapshot.error}'));
        } else if (!snapshot.hasData || (snapshot.data![0] as List<Livro>).isEmpty) {
          return const Center(child: Text('Nenhum livro disponível.'));
        }

        final livros = snapshot.data![0] as List<Livro>;
        final leituras = snapshot.data![1] as List<Leitura>;
        final livrosLendoIds = leituras.map((l) => l.livroId).toSet();
        final livrosDisponiveis = livros.where((l) => !livrosLendoIds.contains(l.livroId)).toList();

        if (livrosDisponiveis.isEmpty) {
          return const Center(child: Text('Você já está lendo todos os livros disponíveis!'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: livrosDisponiveis.length,
          itemBuilder: (context, index) {
            final livro = livrosDisponiveis[index];
            return Card(
              elevation: 4,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: Container(
                  width: 50,
                  height: 80,
                  color: Colors.grey[300],
                  child: _buildLivroImage(livro.livroId, null),
                ),
                title: Text(_getLivroNome(livro.livroId, livro.nome), style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${livro.autor} • ${livro.anoPublicacao}'),
                trailing: ElevatedButton(
                  onPressed: () async {
                    final api = Provider.of<ApiService>(context, listen: false);
                    final success = await api.iniciarLeitura(livro.livroId);
                    if (success && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Você começou a ler ${livro.nome}!')),
                      );
                      setState(() {
                        _leiturasFuture = api.getMinhasLeituras(); 
                        _bibliotecaFuture = Future.wait([_livrosFuture, _leiturasFuture]);
                        _leiturasTabFuture = Future.wait([_leiturasFuture, _resenhasFuture]);
                        _feedFuture = api.getFeed();
                      });
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF537D96)),
                  child: const Text('Ler', style: TextStyle(color: Colors.white)),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLeiturasTab() {
    return FutureBuilder<List<dynamic>>(
      future: _leiturasTabFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Erro ao carregar leituras.'));
        } else if (!snapshot.hasData || (snapshot.data![0] as List<Leitura>).isEmpty) {
          return const Center(child: Text('Você ainda não iniciou nenhuma leitura.'));
        }

        final leituras = snapshot.data![0] as List<Leitura>;
        final resenhas = snapshot.data![1] as List<Resenha>;

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: leituras.length,
          itemBuilder: (context, index) {
            final leitura = leituras[index];
            final temResenha = resenhas.any((r) => r.leituraId == leitura.leituraId);

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 60,
                      height: 90,
                      margin: const EdgeInsets.only(right: 12),
                      color: Colors.grey[200],
                      child: _buildLivroImage(leitura.livroId, null),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_getLivroNome(leitura.livroId, leitura.nomeLivro), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: leitura.progresso / 100,
                            backgroundColor: Colors.grey[200],
                            color: const Color(0xFF44A194),
                            minHeight: 10,
                          ),
                          const SizedBox(height: 8),
                          Text('${leitura.progresso}% Concluído'),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (leitura.progresso >= 100)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        if (leitura.notaAvaliacao != null) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Você já realizou este teste!')),
                                          );
                                          return;
                                        }
                                        Navigator.push(context, MaterialPageRoute(builder: (context) => QuizScreen(leitura: leitura))).then((_) {
                                          setState(() {
                                            final api = Provider.of<ApiService>(context, listen: false);
                                            _leiturasFuture = api.getMinhasLeituras();
                                            _leiturasTabFuture = Future.wait([_leiturasFuture, _resenhasFuture]);
                                            _feedFuture = api.getFeed();
                                          });
                                        });
                                      },
                                      icon: const Icon(Icons.quiz, size: 18),
                                      label: const Text('Teste seus conhecimentos'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: leitura.notaAvaliacao != null ? Colors.grey : const Color(0xFFEC8F8D),
                                        foregroundColor: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    ElevatedButton.icon(
                                      onPressed: () {
                                        if (leitura.notaResenha != null || temResenha) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Você já enviou sua resenha!')),
                                          );
                                          return;
                                        }
                                        Navigator.push(context, MaterialPageRoute(builder: (context) => ResenhaScreen(leitura: leitura))).then((_) {
                                          setState(() {
                                            final api = Provider.of<ApiService>(context, listen: false);
                                            _leiturasFuture = api.getMinhasLeituras();
                                            _resenhasFuture = api.getResenhas();
                                            _leiturasTabFuture = Future.wait([_leiturasFuture, _resenhasFuture]);
                                            _feedFuture = api.getFeed();
                                          });
                                        });
                                      },
                                      icon: const Icon(Icons.rate_review, size: 18),
                                      label: const Text('Envie sua resenha'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: (leitura.notaResenha != null || temResenha) ? Colors.grey : const Color(0xFF537D96),
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  ],
                                )
                              else
                                ElevatedButton(
                                  onPressed: () => _showUpdateProgressModal(context, leitura),
                                  child: const Text('Atualizar Progresso'),
                                ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}