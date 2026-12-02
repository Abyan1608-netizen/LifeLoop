import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'screens/setup_screen.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Nama hari dan bulan bahasa Indonesia untuk kotak judul.
  await initializeDateFormatting('id_ID');
  if (!AuthService.terhubung) {
    runApp(const SetupApp());
    return;
  }
  await AuthService.instance.mulai();
  runApp(const LifeLoopApp());
}
