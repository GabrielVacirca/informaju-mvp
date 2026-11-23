import 'dart:async';
import 'package:flutter/material.dart';
import 'core/formatters/data_formatter.dart';
import 'core/theme.dart';
import 'core/theme/escala_texto_notifier.dart';
import 'data/datasources/catalogo_api_client.dart';
import 'ui/screens/busca_servicos_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DataFormatter.inicializar();
  final escalaNotifier = EscalaTextoNotifier();
  await escalaNotifier.carregar();
  runApp(InformAjuApp(escalaNotifier: escalaNotifier));
}

class InformAjuApp extends StatefulWidget {
  final EscalaTextoNotifier? escalaNotifier;
  final CatalogoApiClient? apiClient;

  const InformAjuApp({
    super.key,
    this.escalaNotifier,
    this.apiClient,
  });

  @override
  State<InformAjuApp> createState() => _InformAjuAppState();
}

class _InformAjuAppState extends State<InformAjuApp> {
  late final EscalaTextoNotifier _escalaNotifier;
  late final bool _gerenciaNotifier;

  @override
  void initState() {
    super.initState();
    if (widget.escalaNotifier != null) {
      _escalaNotifier = widget.escalaNotifier!;
      _gerenciaNotifier = false;
    } else {
      _escalaNotifier = EscalaTextoNotifier();
      _gerenciaNotifier = true;
      unawaited(_escalaNotifier.carregar());
    }
  }

  @override
  void dispose() {
    if (_gerenciaNotifier) {
      _escalaNotifier.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return EscalaTextoScope(
      notifier: _escalaNotifier,
      child: MaterialApp(
        title: 'InformAju',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        builder: (context, child) {
          return ListenableBuilder(
            listenable: _escalaNotifier,
            builder: (context, _) {
              final mediaQuery = MediaQuery.of(context);
              final fatorSistema = mediaQuery.textScaler.scale(1.0);
              final fatorEfetivo =
                  (fatorSistema * _escalaNotifier.fatorEscala).clamp(1.0, 2.6);
              return MediaQuery(
                data: mediaQuery.copyWith(
                  textScaler: TextScaler.linear(fatorEfetivo),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
          );
        },
        home: BuscaServicosScreen(apiClient: widget.apiClient),
      ),
    );
  }
}
