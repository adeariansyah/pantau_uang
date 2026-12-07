import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/ledger_provider.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PantauUangApp());
}

class PantauUangApp extends StatelessWidget {
  const PantauUangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LedgerProvider()..loadAllData(),
      child: MaterialApp(
        title: 'PantauUang',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _TemporaryHomeScreen(),
      ),
    );
  }
}

class _TemporaryHomeScreen extends StatelessWidget {
  const _TemporaryHomeScreen();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LedgerProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Pantau Uang')),
      body: Center(
        child: provider.isLoading
            ? const CircularProgressIndicator()
            : Text(
                'Database Siap: ${provider.accounts.length} Akun, '
                '${provider.categories.length} Kategori',
                textAlign: .center,
              ),
      ),
    );
  }
}
