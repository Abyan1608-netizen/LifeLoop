import 'package:flutter/material.dart';

import 'rute.dart';
import 'screens/beranda_screen.dart';
import 'screens/daftar_screen.dart';
import 'screens/masuk_screen.dart';
import 'services/auth_service.dart';
import 'theme/tema.dart';

class LifeLoopApp extends StatefulWidget {
  const LifeLoopApp({super.key});

  @override
  State<LifeLoopApp> createState() => _LifeLoopAppState();
}

class _LifeLoopAppState extends State<LifeLoopApp> {
  final _tema = TemaController();

  @override
  void dispose() {
    _tema.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TemaScope(
      controller: _tema,
      child: ListenableBuilder(
        listenable: _tema,
        builder: (context, _) {
          return MaterialApp(
            title: 'LifeLoop',
            debugShowCheckedModeBanner: false,
            theme: buildTema(_tema.palet),
            initialRoute:
                AuthService.instance.sudahMasuk ? Rute.beranda : Rute.masuk,
            routes: {
              Rute.masuk: (_) => const MasukScreen(),
              Rute.daftar: (_) => const DaftarScreen(),
              Rute.beranda: (_) => const BerandaScreen(),
            },
          );
        },
      ),
    );
  }
}
