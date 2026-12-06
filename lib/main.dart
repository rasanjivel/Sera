import 'package:fvp/fvp.dart' as fvp;
import 'package:material_ui/material_ui.dart';

import 'screens/welcome_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  fvp.registerWith();
  runApp(const SeraApp());
}

const Color _kSeedColor = Color(0xFF86B1C6);

class SeraApp extends StatelessWidget {
  const SeraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SERA',
      themeMode: ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: _kSeedColor,
        scaffoldBackgroundColor: const Color(0xFFF8F7F5),
        fontFamily: 'sans-serif',
      ),
      home: const SeraEntry(),
    );
  }
}
