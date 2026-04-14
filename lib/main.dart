import 'package:flutter/material.dart';
import 'di/service_locator.dart';
import 'pages/quotes_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupServiceLocator();
  runApp(const ApiNinjasApp());
}

class ApiNinjasApp extends StatelessWidget {
  const ApiNinjasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const QuotesPage(),
    );
  }
}