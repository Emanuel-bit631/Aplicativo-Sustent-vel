import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
import 'meta_semanal_screen.dart';
import 'dart:convert';

// Tela principal onde o usuário cria, conclui e remove suas metas de economia de energia.

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Controla o campo de texto onde a pessoa escreve uma nova meta.
  final TextEditingController _metaController = TextEditingController();

  // Lista em memória com as metas (cada item tem 'titulo' e 'concluida').
  // Começa vazia para quem entra pela primeira vez não ver metas já criadas.
  final List _metas = [];

  // Chave usada no SharedPreferences para salvar e ler a lista de metas.
  static const String _chaveMetas = 'metas_ecoenergia';

  @override
  void initState() {
    super.initState();
    // Assim que a tela abre, carreguei as metas que já ficaram salvas antes.
    _carregarMetas();
  }

  // Como os dados são carregados quando o app abre:
  // Busquei a string salva na chave 'metas_ecoenergia' do SharedPreferences.
  // Se não houver nada salvo (null), saío deixando a lista vazia.
  // Se houver, converto o texto JSON de volta para lista com jsonDecode
  // e atualizo _metas na tela com setState.
  Future<void> _carregarMetas() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_chaveMetas);

    if (jsonString == null) {
      return;
    }

    final List<dynamic> decodificado = jsonDecode(jsonString) as List<dynamic>;
    if (!mounted) return;

    setState(() {
      _metas
        ..clear()
        ..addAll(
          decodificado.map(
            (item) => {
              'titulo': item['titulo'] as String,
              'concluida': item['concluida'] as bool,
            },
          ),
        );
    });
  }

  // Como os dados são salvos:
  // Peguei a lista _metas, transformei em texto JSON com jsonEncode
  // e gravei no SharedPreferences na chave 'metas_ecoenergia'.
  Future<void> _salvarMetas() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chaveMetas, jsonEncode(_metas));
  }

  // Adiciona uma nova meta se o campo não estiver em branco, limpa o input
  // e salva a lista atualizada no armazenamento local.
  void _adicionarMeta(){
    final texto = _metaController.text.trim();
    if(texto.isEmpty) return;

    setState(() {
      _metas.add({
        'titulo': texto,
        'concluida': false,
      });
    });

    _metaController.clear();
    _salvarMetas();
  }

  // Alterna entre concluída e pendente e já salva para não perder o estado.
  void _alternarConclusao(int index){
    setState(() {
      _metas[index]['concluida'] = !(_metas[index]['concluida'] as bool);
    });
    _salvarMetas();
  }

  // Remove a meta da posição escolhida e atualiza o que está salvo.
  void _removerMeta(int index){
    setState(() {
      _metas.removeAt(index);
    });
    _salvarMetas();
  }

  @override
  void dispose(){
    _metaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
        tooltip: 'Sair',
        // Espelha o ícone para representar a saída da conta no topo esquerdo.
        icon: Transform.flip(
            flipX: true,
            child: const Icon(Icons.logout),
          ),
        onPressed: () async {
          // Marca que o usuário saiu e volta para a tela de login.
         final prefs = await SharedPreferences.getInstance();
         await prefs.setBool('usuario_logado', false);

         if (!context.mounted) return;

         Navigator.pushReplacement(
           context,
           MaterialPageRoute(builder: (context) => const LoginScreen()),
         );
       },
     ),
        title: const Text('EcoEnergia'),
        centerTitle: true,
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.bolt_rounded,
                        color: Colors.green,
                        size: 24,
                      ),
                      SizedBox(width: 8),
                      Flexible(
                      child: Text(
                      'Metas de economia em casa',
                       textAlign: TextAlign.center,
                       style: TextStyle(
                       fontSize: 20,
                       fontWeight: FontWeight.bold,
                     ),
                      ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6,),
                  const Text(
                    'Acompanhe suas ações diárias para reduzir o consumo',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Colors.black54),
                  ),
                  const SizedBox(height: 24,),
                  Row(
                    children: [
                       Expanded(
                        child: TextField(
                          controller: _metaController,
                          decoration: InputDecoration(
                            labelText: 'Nova Meta',
                            prefixIcon: Icon(Icons.eco_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12,),
                      FilledButton(
                        onPressed: _adicionarMeta,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.green.shade700,
                          side: const BorderSide(color: Colors.black26, width: 1),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 16,
                          ),
                        ),
                       child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add),
                            SizedBox(width: 6),
                            Text('Adicionar'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24,),
                  const Text(
                    'Sua lista de metas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12,),
                  // Lista dinâmica que monta um card para cada meta cadastrada.
                  Expanded(
                    child: ListView.builder(
                      itemCount: _metas.length,
                      itemBuilder: (context, index) {
                        final meta = _metas[index];
                        final bool concluida = meta['concluida'] as bool;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: Colors.grey.shade300),
                            ),
                            child: ListTile(
                             leading: IconButton(
                                tooltip: concluida
                                    ? 'Marcar como pendente'
                                    : 'Marcar como concluída',
                                onPressed: () => _alternarConclusao(index),
                                icon: Icon(
                                  concluida
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                  color: Colors.green,
                                ),
                              ),
                              title: Text(
                                meta['titulo'] as String,
                                style: TextStyle(
                                  decoration: concluida
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                  color: concluida
                                      ? Colors.black54
                                      : Colors.black87,
                                ),
                              ),
                              subtitle: Text(
                                concluida ? 'Concluída' : 'Pendente',
                              ),
                             trailing: IconButton(
                                tooltip: 'Remover meta',
                                onPressed: () => _removerMeta(index),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Abre a segunda tela (Meta Semanal) para ver o resumo do progresso.
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MetaSemanalScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.calendar_view_week_outlined),
                    label: const Text(
                      'Ver Meta Semanal',
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}