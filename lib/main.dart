import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/ledger_provider.dart';
import 'screens/main_screen.dart';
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
        home: const MainScreen(),
      ),
    );
  }
}
