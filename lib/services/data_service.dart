import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/model.dart';

/// Semua baca dan tulis ke database Supabase. Tiap tabel memakai
/// Row Level Security, jadi pengguna hanya melihat datanya sendiri.
class DataService {
  DataService._();
  static final DataService i = DataService._();

  SupabaseClient get _db => Supabase.instance.client;
  String get _uid => _db.auth.currentUser!.id;

  // ----- pengaturan -----

  Future<Pengaturan> muatPengaturan(String namaAwal) async {
    final baris = await _db
        .from('pengaturan_pengguna')
        .select()
        .eq('user_id', _uid)
        .maybeSingle();
    if (baris != null) return Pengaturan.dariMap(baris);
    final baru = Pengaturan(nama: namaAwal);
    await _db
        .from('pengaturan_pengguna')
        .insert({...baru.keMap(), 'user_id': _uid});
    return baru;
  }

  Future<void> simpanPengaturan(Pengaturan p) async {
    await _db
        .from('pengaturan_pengguna')
        .upsert({...p.keMap(), 'user_id': _uid});
  }

  // ----- rencana -----

  Future<List<Rencana>> rencanaTanggal(String tanggal) async {
    final r =
        await _db.from('rencana').select().eq('tanggal', tanggal).order('jam');
    return r.map<Rencana>((m) => Rencana.dariMap(m)).toList();
  }

  Future<List<Rencana>> rencanaRentang(String dari, String sampai) async {
    final r = await _db
        .from('rencana')
        .select()
        .gte('tanggal', dari)
        .lte('tanggal', sampai)
        .order('tanggal')
        .order('jam');
    return r.map<Rencana>((m) => Rencana.dariMap(m)).toList();
  }

  Future<void> tambahRencana(String tanggal, String jam, String judul) async {
    await _db
        .from('rencana')
        .insert({'tanggal': tanggal, 'jam': jam, 'judul': judul});
  }

  Future<void> ubahStatus(String id, Status s) async {
    await _db.from('rencana').update({'status': s.name}).eq('id', id);
  }

  Future<void> hapusRencana(String id) async {
    await _db.from('rencana').delete().eq('id', id);
  }

  // ----- materi dan kartu -----

  Future<List<Materi>> daftarMateri() async {
    final r = await _db.from('materi').select().order('dibuat', ascending: false);
    return r.map<Materi>((m) => Materi.dariMap(m)).toList();
  }

  Future<void> tambahMateri(String judul, String isi) async {
    await _db.from('materi').insert({'judul': judul, 'isi': isi});
  }

  Future<void> simpanRingkasan(String id, String ringkasan) async {
    await _db.from('materi').update({'ringkasan': ringkasan}).eq('id', id);
  }

  Future<void> hapusMateri(String id) async {
    await _db.from('materi').delete().eq('id', id);
  }

  Future<void> tambahKartu(String materiId, List<Map<String, dynamic>> kartu) async {
    if (kartu.isEmpty) return;
    await _db.from('kartu').insert([
      for (final k in kartu)
        {
          'materi_id': materiId,
          'depan': k['depan'],
          'belakang': k['belakang'],
        }
    ]);
  }

  Future<int> jumlahKartuMateri(String materiId) async {
    final r = await _db.from('kartu').select('id').eq('materi_id', materiId);
    return r.length;
  }

  Future<List<Kartu>> kartuJatuhTempo({String? materiId}) async {
    var q = _db.from('kartu').select().lte('jatuh_tempo', tgl(hariIni()));
    if (materiId != null) q = q.eq('materi_id', materiId);
    final r = await q.order('jatuh_tempo');
    return r.map<Kartu>((m) => Kartu.dariMap(m)).toList();
  }

  Future<void> nilaiKartu(Kartu k, int intervalBaru, DateTime jatuhTempo) async {
    await _db.from('kartu').update({
      'interval_hari': intervalBaru,
      'jatuh_tempo': tgl(jatuhTempo),
      'ulang': k.ulang + 1,
    }).eq('id', k.id);
  }

  // ----- fokus dan lencana -----

  Future<void> catatSesiFokus(int menit) async {
    await _db.from('sesi_fokus').insert({'menit': menit});
  }

  Future<int> jumlahSesiFokus({DateTime? sejak}) async {
    var q = _db.from('sesi_fokus').select('id');
    if (sejak != null) q = q.gte('mulai', sejak.toUtc().toIso8601String());
    final r = await q;
    return r.length;
  }

  Future<List<String>> daftarLencana() async {
    final r = await _db.from('lencana').select('kode');
    return r.map<String>((m) => m['kode'] as String).toList();
  }

  Future<void> berikanLencana(String kode) async {
    await _db.from('lencana').upsert(
      {'user_id': _uid, 'kode': kode},
      onConflict: 'user_id,kode',
      ignoreDuplicates: true,
    );
  }

  // ----- AI (fungsi Supabase "ringkas" yang memanggil Claude) -----

  Future<Map<String, dynamic>> ai(String mode, String isi) async {
    final r = await _db.functions.invoke('ringkas', body: {
      'mode': mode,
      'isi': isi,
    });
    final d = r.data;
    if (d is Map) return Map<String, dynamic>.from(d);
    throw Exception('Jawaban AI tidak terbaca');
  }
}
