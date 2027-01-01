import 'package:material_ui/material_ui.dart';
import '../login/begin.dart';

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: BeginPage(),
    ),
  );
}

//起動時は flutter run -d chrome -t lib/screens/dev/beginPage_test.dart