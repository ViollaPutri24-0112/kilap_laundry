import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../data/format.dart';
import '../models/order.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ui_dasar.dart';

// =====================================================================
//  CHAT PER PESANAN
//  Pelanggan  <->  admin & kurir, langsung di dalam aplikasi.
//  Disimpan di Firestore: order/{id}/chat/{pesan}
// =====================================================================

class ChatPage extends StatefulWidget {
  final OrderLaundry order;
  const ChatPage({super.key, required this.order});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _teks = TextEditingController();
  final _gulir = ScrollController();

  CollectionReference<Map<String, dynamic>> get _chat => FirebaseFirestore.instance
      .collection('order')
      .doc(widget.order.id)
      .collection('chat');

  @override
  void dispose() {
    _teks.dispose();
    _gulir.dispose();
    super.dispose();
  }

  void _kirim([String? isi]) {
    final t = (isi ?? _teks.text).trim();
    final a = AuthService.instance.akun;
    if (t.isEmpty || a == null) return;
    _chat.add({
      'uid': a.uid,
      'nama': a.nama,
      'peran': a.pelanggan ? 'Pelanggan' : (a.kurir ? 'Kurir' : 'Admin'),
      'teks': t.length > 500 ? t.substring(0, 500) : t,
      'waktu': DateTime.now().millisecondsSinceEpoch,
    }).catchError((Object e) {
      if (mounted) tampilkanPesan(context, 'Gagal mengirim: $e');
      return _chat.doc();
    });
    _teks.clear();
  }

  @override
  Widget build(BuildContext context) {
    final saya = AuthService.instance.akun;
    final pelanggan = saya?.pelanggan ?? true;
    final o = widget.order;
    final saran = pelanggan
        ? ['Halo, cucian saya sudah sampai mana?', 'Bisa dijemput lebih cepat?', 'Terima kasih 🙏']
        : ['Halo, cucianmu sedang kami proses 😊', 'Kurir segera berangkat', 'Sudah siap, ya!'];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(children: [
          CircleAvatar(
            backgroundColor: Warna.hijauMuda,
            child: Icon(pelanggan ? Icons.local_laundry_service_rounded : Icons.person_rounded,
                color: Warna.hijau),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(pelanggan ? 'KILAP Laundry' : o.nama,
                  style: Huruf.isi(16, tebal: FontWeight.w700), overflow: TextOverflow.ellipsis),
              Text('Pesanan ${o.kode}', style: Huruf.isi(12, warna: Warna.abu)),
            ]),
          ),
        ]),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _chat.orderBy('waktu').limitToLast(200).snapshots(),
              builder: (context, snap) {
                if (snap.hasError) {
                  return PesanKosong('Chat belum bisa dibuka.\n${snap.error}');
                }
                if (!snap.hasData) {
                  return Center(child: CircularProgressIndicator(color: Warna.hijau));
                }
                final pesan = snap.data!.docs.map((d) => d.data()).toList();
                if (pesan.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(color: Warna.hijauMuda, shape: BoxShape.circle),
                          child: Icon(Icons.forum_rounded, size: 46, color: Warna.hijau),
                        ),
                        const SizedBox(height: 14),
                        Text('Mulai percakapan', style: Huruf.judul(20)),
                        const SizedBox(height: 4),
                        Text(
                          pelanggan
                              ? 'Tanya apa saja tentang pesanan ${o.kode}.'
                              : 'Kirim kabar ke ${o.nama} tentang pesanan ${o.kode}.',
                          textAlign: TextAlign.center,
                          style: Huruf.isi(14, warna: Warna.abu),
                        ),
                      ]),
                    ),
                  );
                }
                // Gulir ke pesan paling baru.
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_gulir.hasClients) {
                    _gulir.animateTo(_gulir.position.maxScrollExtent,
                        duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
                  }
                });
                return ListView.builder(
                  controller: _gulir,
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                  itemCount: pesan.length,
                  itemBuilder: (context, i) => _Gelembung(pesan[i], milikSaya: pesan[i]['uid'] == saya?.uid),
                );
              },
            ),
          ),

          // ---------- Saran balasan cepat ----------
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final s in saran)
                  Padding(
                    padding: const EdgeInsets.only(right: 8, bottom: 6),
                    child: ActionChip(
                      label: Text(s, style: Huruf.isi(12.5, warna: Warna.hijauTua)),
                      backgroundColor: Warna.hijauMuda,
                      side: BorderSide.none,
                      onPressed: () => _kirim(s),
                    ),
                  ),
              ],
            ),
          ),

          // ---------- Kolom ketik ----------
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 10),
              decoration: BoxDecoration(
                color: Warna.kartu,
                border: Border(top: BorderSide(color: Warna.garis)),
              ),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: _teks,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _kirim(),
                    style: Huruf.isi(15),
                    decoration: InputDecoration(
                      hintText: 'Tulis pesan...',
                      filled: true,
                      fillColor: Warna.krem,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.filled(
                  onPressed: _kirim,
                  style: IconButton.styleFrom(backgroundColor: Warna.hijau),
                  icon: const Icon(Icons.send_rounded, color: Colors.white),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _Gelembung extends StatelessWidget {
  final Map<String, dynamic> p;
  final bool milikSaya;
  const _Gelembung(this.p, {required this.milikSaya});

  @override
  Widget build(BuildContext context) {
    final waktu = DateTime.fromMillisecondsSinceEpoch((p['waktu'] as num?)?.toInt() ?? 0);
    return Align(
      alignment: milikSaya ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
        decoration: BoxDecoration(
          color: milikSaya ? Warna.hijau : Warna.kartu,
          border: milikSaya ? null : Border.all(color: Warna.garis),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(milikSaya ? 18 : 4),
            bottomRight: Radius.circular(milikSaya ? 4 : 18),
          ),
        ),
        child: Column(
          crossAxisAlignment: milikSaya ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!milikSaya)
              Text('${p['nama'] ?? ''} · ${p['peran'] ?? ''}',
                  style: Huruf.isi(11.5, tebal: FontWeight.w700, warna: Warna.hijau)),
            Text(p['teks'] as String? ?? '',
                style: Huruf.isi(14.5, warna: milikSaya ? Colors.white : Warna.teks, tinggi: 1.35)),
            const SizedBox(height: 2),
            Text(jam(waktu),
                style: Huruf.isi(10.5, warna: milikSaya ? Colors.white70 : Warna.abu)),
          ],
        ),
      ),
    );
  }
}
