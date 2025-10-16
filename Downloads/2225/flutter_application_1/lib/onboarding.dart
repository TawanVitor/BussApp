import 'package:flutter/material.dart';

import 'routes.dart';

// Onboarding Flow
class OnboardingFlow extends StatefulWidget {
  final VoidCallback onThemeToggle;
  final ThemeMode themeMode;
  const OnboardingFlow({
    super.key,
    required this.onThemeToggle,
    required this.themeMode,
  });

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int _page = 0;
  bool _lgpdAccepted = false;

  void _next() {
    setState(() {
      _page++;
    });
  }

  void _acceptLGPD(bool? value) {
    setState(() {
      _lgpdAccepted = value ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _OnboardingPage(
        title: 'Bem-vindo ao Buss!',
        description:
            'Registre e visualize suas rotas de ônibus facilmente. Ideal para estudantes que dependem de transporte público.',
        icon: Icons.directions_bus,
        color: Theme.of(context).colorScheme.primary,
        onNext: _next,
        onThemeToggle: widget.onThemeToggle,
        themeMode: widget.themeMode,
      ),
      _OnboardingPage(
        title: 'Como funciona?',
        description:
            'Cadastre manualmente suas rotas, horários, trajetos e paradas. A localização é opcional e você pode adicionar quantas rotas quiser!',
        icon: Icons.route,
        color: Theme.of(context).colorScheme.secondary,
        onNext: _next,
        onThemeToggle: widget.onThemeToggle,
        themeMode: widget.themeMode,
      ),
      _LGPDPage(
        accepted: _lgpdAccepted,
        onAccept: _acceptLGPD,
        onContinue: _lgpdAccepted
            ? () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => RouteListPage(
                      onThemeToggle: widget.onThemeToggle,
                      themeMode: widget.themeMode,
                    ),
                  ),
                );
              }
            : null,
        onThemeToggle: widget.onThemeToggle,
        themeMode: widget.themeMode,
      ),
    ];

    return pages[_page];
  }
}

class _OnboardingPage extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback onNext;
  final VoidCallback onThemeToggle;
  final ThemeMode themeMode;

  const _OnboardingPage({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.onNext,
    required this.onThemeToggle,
    required this.themeMode,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        actions: [
          IconButton(
            icon: Icon(
              themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
              color: Theme.of(context).colorScheme.secondary,
            ),
            tooltip: 'Trocar tema',
            onPressed: onThemeToggle,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 80, color: color),
              const SizedBox(height: 32),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onBackground,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Text(
                description,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onBackground,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: onNext,
                child: const Text('Próximo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LGPDPage extends StatelessWidget {
  final bool accepted;
  final ValueChanged<bool?> onAccept;
  final VoidCallback? onContinue;
  final VoidCallback onThemeToggle;
  final ThemeMode themeMode;

  const _LGPDPage({
    required this.accepted,
    required this.onAccept,
    required this.onContinue,
    required this.onThemeToggle,
    required this.themeMode,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LGPD'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(
              themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
              color: Theme.of(context).colorScheme.secondary,
            ),
            tooltip: 'Trocar tema',
            onPressed: onThemeToggle,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.privacy_tip,
              size: 80,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 32),
            Text(
              'Termos de Privacidade (LGPD)',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.onBackground,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  'Este aplicativo armazena apenas as rotas, horários e paradas que você cadastrar manualmente. Nenhum dado pessoal sensível é coletado ou compartilhado. '
                  'Ao continuar, você concorda com o uso das informações fornecidas para funcionamento do app, conforme a Lei Geral de Proteção de Dados (LGPD).',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onBackground,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            Row(
              children: [
                Checkbox(
                  value: accepted,
                  onChanged: onAccept,
                  activeColor: Theme.of(context).colorScheme.primary,
                ),
                const Expanded(
                  child: Text(
                    'Li e aceito os termos de privacidade',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: onContinue,
              child: const Text('Continuar'),
            ),
          ],
        ),
      ),
    );
  }
}
