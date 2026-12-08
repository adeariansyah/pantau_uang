import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/ledger_provider.dart';
import 'screens/main_screen.dart';

void main() {
  runApp(const PantauUangApp());
}

class PantauUangApp extends StatelessWidget {
  const PantauUangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LedgerProvider(),
      child: MaterialApp(
        title: 'PantauUangku',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
        home: const MainScreen(),
      ),
    );
  }
}
