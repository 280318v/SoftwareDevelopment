import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:8000',
);

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: HealthPage());
  }
}

class HealthPage extends StatefulWidget {
  const HealthPage({super.key});

  @override
  State<HealthPage> createState() => _HealthPageState();
}

class _HealthPageState extends State<HealthPage> {
  String message = '未確認';

  Future<void> checkConnection() async {
    setState(() => message = '確認中...');

    String result;

    try {
      final response = await http
          .get(Uri.parse('$apiBaseUrl/api/health/'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        result = 'API: ${data['status']} / DB: ${data['database']}';
      } else {
        result = 'HTTP ${response.statusCode}';
      }
    } catch (e) {
      result = '接続失敗: $e';
    }

    if (mounted) {
      setState(() => message = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('でんサポ 開発環境確認')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: checkConnection,
              child: const Text('接続確認'),
            ),
            const SizedBox(height: 20),
            Text(message),
          ],
        ),
      ),
    );
  }
}
