import 'package:flutter/material.dart';
import '../../data/datasources/api_client.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiClient _apiClient = ApiClient();
  bool? _isBackendOnline;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _verificarConexao();
  }

  Future<void> _verificarConexao() async {
    setState(() => _isLoading = true);
    final status = await _apiClient.checkHealth();
    if (mounted) {
      setState(() {
        _isBackendOnline = status;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'InformAju',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Guia de Serviços Públicos',
                style: theme.textTheme.headlineLarge,
              ),
              const SizedBox(height: 12),
              Text(
                'Informações verificadas e acessíveis de Aracaju para você.',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(
                        _isLoading
                            ? Icons.sync
                            : (_isBackendOnline == true
                                ? Icons.check_circle
                                : Icons.warning_amber),
                        color: _isLoading
                            ? Colors.grey
                            : (_isBackendOnline == true
                                ? Colors.green
                                : Colors.amber.shade800),
                        size: 32,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          _isLoading
                              ? 'Verificando conexão...'
                              : (_isBackendOnline == true
                                  ? 'Conectado ao servidor'
                                  : 'Servidor local desconectado'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Recarregar status',
                        icon: const Icon(Icons.refresh),
                        onPressed: _verificarConexao,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
