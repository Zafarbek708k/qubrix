import 'package:flutter/widgets.dart';
import 'app/qubrix_app.dart';
import 'core/utils/di.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  runApp(const QubrixApp());
}
