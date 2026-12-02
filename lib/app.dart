import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'rute.dart';
import 'screens/beranda_screen.dart';
import 'screens/daftar_screen.dart';
import 'screens/masuk_screen.dart';
import 'services/auth_service.dart';
import 'services/notif_service.dart';
import 'services/pengaturan_store.dart';
import 'theme/tema.dart';

class LifeLoopApp extends StatefulWidget {
  const LifeLoopApp({super.key});

  @override
  State<LifeLoopApp> createState() => _LifeLoopAppState();
}

class _LifeLoopAppState extends State<LifeLoopApp> {
  final _tema = TemaController();
  final _nav = GlobalKey<NavigatorState>();
  StreamSubscription<AuthState>? _langganan;
  late bool _diBeranda;

  @override
  void initState() {
    super.initState();
    _diBeranda = AuthService.instance.sudahMasuk;
    // Satu-satunya tempat yang berpindah layar saat masuk atau keluar,
    // jadi login email dan login Google berperilaku sama.
    _langganan = AuthService.instance.perubahan.listen((state) {
      final nav = _nav.currentState;
      if (nav == null) return;
      if (state.session != null && !_diBeranda) {
        _diBeranda = true;
        nav.pushNamedAndRemoveUntil(Rute.beranda, (_) => false);
      } else if (state.event == AuthChangeEvent.signedOut && _diBeranda) {
        _diBeranda = false;
        PengaturanStore.i.bersihkan();
        NotifService.i.batalSemua();
        nav.pushNamedAndRemoveUntil(Rute.masuk, (_) => false);
      }
    });
  }

  @override
  void dispose() {
    _langganan?.cancel();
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
            navigatorKey: _nav,
            title: 'LifeLoop',
            debugShowCheckedModeBanner: false,
            theme: buildTema(_tema.palet),
            initialRoute: _diBeranda ? Rute.beranda : Rute.masuk,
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
