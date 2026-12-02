import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Data nama hari dan bulan bahasa Indonesia untuk kotak judul.
  await initializeDateFormatting('id_ID');
  // Menyambung ke Supabase bila kunci diberikan; bila tidak, mode demo.
  await AuthService.instance.mulai();
  runApp(const LifeLoopApp());
}
