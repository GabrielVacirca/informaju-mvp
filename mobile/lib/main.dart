import 'package:flutter/material.dart';
import 'core/formatters/data_formatter.dart';
import 'core/theme.dart';
import 'ui/screens/busca_servicos_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DataFormatter.inicializar();
  runApp(const InformAjuApp());
}

class InformAjuApp extends StatelessWidget {
  const InformAjuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'InformAju',
      theme: AppTheme.lightTheme,
      home: const BuscaServicosScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
