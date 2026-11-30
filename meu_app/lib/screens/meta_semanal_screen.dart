import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Tela de Meta Semanal: mostra o resumo da semana, o progresso das metas concluídas
// e uma estimativa de economia em kWh com base no que foi salvo na Home.
class MetaSemanalScreen extends StatefulWidget {
  const MetaSemanalScreen({super.key});

  @override
  State<MetaSemanalScreen> createState() => _MetaSemanalScreenState();
}

class _MetaSemanalScreenState extends State<MetaSemanalScreen> {
  // Mesma chave usada na HomeScreen para ler a lista de metas persistida.
  static const String _chaveMetas = 'metas_ecoenergia';

  // Variáveis que armazenam os números calculados a partir das metas salvas.
  int _totalMetas = 0;
  int _metasConcluidas = 0;
  double _progresso = 0.0;
  double _economiaKwh = 0.0;

  @override
  void initState() {
    super.initState();
    // Quando a tela abre, já carregamos os dados salvos para calcular o resumo.
    _carregarProgresso();
  }

  // Como os dados são carregados nesta tela:
  // Leio a chave 'metas_ecoenergia' do SharedPreferences.
  // Se ainda não tiver nada salvo, deixo tudo zerado.
  // Se tiver metas, conto o total e quantas estão concluídas ('concluida' == true),
  // calculo a porcentagem de progresso (0.0 a 1.0) e estimo 1,5 kWh por meta concluída.
  Future<void> _carregarProgresso() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_chaveMetas);

    if (jsonString == null) {
      if (!mounted) return;
      setState(() {
        _totalMetas = 0;
        _metasConcluidas = 0;
        _progresso = 0.0;
        _economiaKwh = 0.0;
      });
      return;
    }

    final List<dynamic> decodificado = jsonDecode(jsonString) as List<dynamic>;
    final int total = decodificado.length;
    final int concluidas = decodificado
        .where((item) => (item['concluida'] as bool?) == true)
        .length;
    final double progressoCalculado = total == 0 ? 0.0 : concluidas / total;

    if (!mounted) return;
    setState(() {
      _totalMetas = total;
      _metasConcluidas = concluidas;
      _progresso = progressoCalculado;
      _economiaKwh = concluidas * 1.5;
    });
  }

  // Formata a fração de progresso (ex.: 0.6) em porcentagem inteira (ex.: "60%").
  String get _textoProgresso {
    final int porcentagem = (_progresso * 100).round();
    return '$porcentagem%';
  }

  // Formata a economia estimada usando vírgula para ficar natural em português.
  String get _textoEconomia {
    final String valorFormatado = _economiaKwh
        .toStringAsFixed(1)
        .replaceAll('.', ',');
    return '$valorFormatado kWh';
  }

  // Escolhe a mensagem de status de acordo com o andamento das metas do usuário.
  String get _mensagemStatus {
    if (_totalMetas == 0) {
      return 'Cadastre metas na tela inicial para acompanhar seu progresso semanal.';
    }
    if (_metasConcluidas == _totalMetas) {
      return 'Excelente! Você concluiu 100% das metas cadastradas.';
    }
    final int restantes = _totalMetas - _metasConcluidas;
    return 'Bom ritmo! Conclua mais $restantes ${restantes == 1 ? 'meta' : 'metas'} para atingir 100%.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Voltar',
          // Mesmo ícone espelhado da Home para manter o padrão visual do app.
          icon: Transform.flip(
            flipX: true,
            child: const Icon(Icons.logout),
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text('Meta Semanal'),
        centerTitle: true,
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            // Mantém a mesma largura máxima (520px) da HomeScreen para ficar uniforme.
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.eco_rounded,
                        color: Colors.green,
                        size: 26,
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Resumo da sua semana',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Acompanhe o impacto das suas ações concluídas',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Colors.black54),
                  ),
                  const SizedBox(height: 24),

                  // Card principal com percentual, barra de progresso e contagem.
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Flexible(
                                child: Text(
                                  'Progresso Semanal',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _textoProgresso,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: _progresso,
                              minHeight: 12,
                              backgroundColor: Colors.grey.shade200,
                              color: Colors.green.shade700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '$_metasConcluidas de $_totalMetas metas concluídas',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Cards lado a lado com total concluído e economia estimada em kWh.
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  color: Colors.green.shade700,
                                  size: 28,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '$_metasConcluidas',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Concluídas',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.bolt_rounded,
                                  color: Colors.amber.shade700,
                                  size: 28,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _textoEconomia,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Economia estimada',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Card com mensagem de incentivo conforme o progresso atual.
                  Card(
                    elevation: 0,
                    color: Colors.green.shade50,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.green.shade200),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Icon(
                            Icons.tips_and_updates_outlined,
                            color: Colors.green.shade700,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _mensagemStatus,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Botão para retornar à lista de metas na HomeScreen.
                  OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Voltar para Minhas Metas'),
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