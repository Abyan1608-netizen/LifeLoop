import 'package:flutter/material.dart';

import '../theme/palet.dart';
import '../theme/tema.dart';

/// Tampil bila aplikasi dijalankan tanpa kunci Supabase.
class SetupApp extends StatelessWidget {
  const SetupApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTema(Palet.pinkHijau),
      home: const Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Supabase belum dihubungkan',
                    style:
                        TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                SizedBox(height: 12),
                Text(
                  'Jalankan aplikasi dengan kunci proyek Supabase kamu:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 12),
                SelectableText(
                  'flutter run \\\n'
                  '  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \\\n'
                  '  --dart-define=SUPABASE_ANON_KEY=kunci-anon',
                  style: TextStyle(fontFamily: 'monospace', fontSize: 14),
                ),
                SizedBox(height: 12),
                Text('Langkah lengkapnya ada di README.',
                    style: TextStyle(fontSize: 15)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
