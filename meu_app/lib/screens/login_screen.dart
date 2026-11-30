import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Tela inicial do EcoEnergia onde o usuário faz o login para acessar as metas.

class LoginScreen extends StatefulWidget {
const LoginScreen({super.key});

@override
State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controladores para pegar o que o usuário digita nos campos de e-mail e senha.
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  // Guarda o texto de erro quando algo não passa na validação; se for null, não mostra erro.
  String? _erroMensagem;

  @override
  void dispose() {
    // Limpa os controladores da memória quando a tela é descartada.
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _aoClicarEntrar() async {
    // Remove espaços extras no começo/fim do e-mail; na senha mantive como foi digitada.
    final email = _emailController.text.trim();
    final senha = _senhaController.text;

    // Validação simples para garantir um e-mail com formato básico e senha com pelo menos 6 caracteres.
    final emailValido = email.contains('@') && email.contains('.');
    final senhaValida = senha.length >= 6;

    if (!emailValido) {
      setState(() {
        _erroMensagem = 'Digite um e-mail e Senha válidos.';
      });
      return;
    }

    if (!senhaValida) {
      setState(() {
        _erroMensagem = 'A senha deve ter pelo menos 6 caracteres.';
      });
      return;
    }

    // Se passou nas validações, limpa qualquer mensagem de erro anterior.
    setState(() {
      _erroMensagem = null;
    });

    // Persistência da sessão: peguei o SharedPreferences e salvei o e-mail
    // e a marcação 'usuario_logado' = true no armazenamento local.
    // Assim, o app guarda que o usuário entrou mesmo se fechar ou recarregar.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('usuario_email', email);
    await prefs.setBool('usuario_logado', true);

    // Garante que a tela ainda está ativa antes de navegar após o await.
    if (!mounted) return;

    // Troca para a HomeScreen substituindo a tela de login na pilha de navegação.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
  }

@override
Widget build(BuildContext context){
  return Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          // Limita a largura em telas maiores para manter o visual organizado.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.bolt_rounded,
                  size: 72,
                  color: Colors.green,
                ),
                const SizedBox(height: 12,),
                const Text(
                  'EcoEnergia',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold
                  ),
                ),
                const SizedBox(height: 6,),
                const Text(
                  'Economia de energia em casa',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
                const SizedBox(height: 32,),
                 TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'E-mail',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16,),
                 TextField(
                  controller: _senhaController,
                  obscureText: true,
                  decoration: InputDecoration(
                      labelText: 'Senha',
                      prefixIcon: Icon(Icons.lock_outline),
                      border: OutlineInputBorder(),
                    ),
                ),
                // Exibe a mensagem de erro apenas quando _erroMensagem não está vazio/nulo.
                if (_erroMensagem != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _erroMensagem!,
                      style: const TextStyle(color: Colors.red, fontSize: 14),
                    ),
                  ],
                const SizedBox(height: 24,),
                FilledButton(
                 onPressed: _aoClicarEntrar,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Entrar',
                    style: TextStyle(fontSize: 16),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    ),
  );
 }
}