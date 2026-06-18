import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:dambertrack/screens/isi_jurnal_screen.dart';
import 'package:dambertrack/screens/riwayat_jurnal_screen.dart';
import 'package:dambertrack/screens/login_screen.dart';
import 'package:dambertrack/screens/tambah_ember_screen.dart';

class BerandaWargaScreen extends StatefulWidget {
  const BerandaWargaScreen({super.key});

  @override
  State<BerandaWargaScreen> createState() => _BerandaWargaScreenState();
}

class _BerandaWargaScreenState extends State<BerandaWargaScreen> {
  int _selectedIndex = 0;

  static const Color _navy = Color(0xFF1A237E);

  // List Halaman
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      _buildBerandaContent(),
      const MyCropsScreen(),
      const PanduanScreen(),
      const PengaturanScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],

      // ── AppBar Dinamis (Hanya tampil di tab Beranda) ───────────────────
      appBar: _selectedIndex == 0
          ? AppBar(
              backgroundColor: Colors.white,
              elevation: 0.5,
              centerTitle: true,
              title: const Text(
                'Beranda Warga',
                style: TextStyle(
                  color: _navy,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedIndex = 3;
                      });
                    },
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: _navy.withOpacity(0.12),
                      child: const Icon(Icons.person, color: _navy, size: 20),
                    ),
                  ),
                ),
              ],
            )
          : null,

      // ── Body Dinamis ───────────────────────────────────────────────────
      body: _pages[_selectedIndex],

      // ── Bottom Navigation Bar ───────────────────────────────────────────
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: _navy,
        unselectedItemColor: Colors.grey[500],
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 12,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.water_outlined),
            activeIcon: Icon(Icons.water),
            label: 'My Crops',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined),
            activeIcon: Icon(Icons.menu_book),
            label: 'Panduan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Pengaturan',
          ),
        ],
      ),
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton(
              backgroundColor: _navy,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TambahEmberScreen(),
                  ),
                );
              },
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  // ── Konten Utama Beranda Warga ──────────────────────────────────────────
  Widget _buildBerandaContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header (Dinamis mengambil nama Warga)
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('warga')
                .doc(FirebaseAuth.instance.currentUser?.uid)
                .snapshots(),
            builder: (context, snapshot) {
              String nama = 'Warga';
              if (snapshot.hasData && snapshot.data!.exists) {
                final map = snapshot.data!.data() as Map<String, dynamic>?;
                if (map != null) {
                  nama = map['nama'] ?? 'Warga';
                }
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, $nama! 👋',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: _navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Selamat datang di DamberTrack.',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 24),

          // Kartu Status Ember (Dinamis dari Jurnal Harian Terakhir)
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('jurnal_harian')
                .where('uid', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Container(
                  width: double.infinity,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(_navy),
                    ),
                  ),
                );
              }

              if (snapshot.hasError || !snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return _buildStatusEmberCard(
                  statusText: 'Belum ada data',
                  icon: Icons.info_outline,
                  bgColor: Colors.grey[100]!,
                  textColor: Colors.grey[700]!,
                  iconBgColor: Colors.grey[300]!,
                  iconColor: Colors.grey[600]!,
                );
              }

              final docs = List<QueryDocumentSnapshot>.from(snapshot.data!.docs);
              docs.sort((a, b) {
                final aData = a.data() as Map<String, dynamic>;
                final bData = b.data() as Map<String, dynamic>;
                final Timestamp? aTime = aData['tanggal'] as Timestamp?;
                final Timestamp? bTime = bData['tanggal'] as Timestamp?;
                if (aTime == null && bTime == null) return 0;
                if (aTime == null) return 1;
                if (bTime == null) return -1;
                return bTime.compareTo(aTime);
              });

              final doc = docs.first;
              final data = doc.data() as Map<String, dynamic>;
              final String visualAir = data['visual_air'] ?? 'Bening';

              if (visualAir == 'Bening') {
                return _buildStatusEmberCard(
                  statusText: 'Aman',
                  icon: Icons.check_circle,
                  bgColor: const Color(0xFFE8F5E9),
                  textColor: const Color(0xFF2E7D32),
                  iconBgColor: const Color(0xFF66BB6A),
                  iconColor: Colors.white,
                );
              } else {
                return _buildStatusEmberCard(
                  statusText: 'Perlu Perhatian!',
                  icon: Icons.warning_rounded,
                  bgColor: const Color(0xFFFFEBEE),
                  textColor: const Color(0xFFC62828),
                  iconBgColor: const Color(0xFFEF5350),
                  iconColor: Colors.white,
                );
              }
            },
          ),

          const SizedBox(height: 24),

          // Aksi Utama
          const Text(
            'Aksi Cepat',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: _navy,
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              // Kotak kiri — navy (Isi Jurnal)
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1.0,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const IsiJurnalScreen(),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: _navy,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: _navy.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_circle_outline,
                            color: Colors.white,
                            size: 36,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Isi Jurnal\nHarian',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 14),

              // Kotak kanan — putih border navy (Riwayat Data)
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1.0,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RiwayatJurnalScreen(),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: _navy, width: 1.8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.list_alt, color: _navy, size: 36),
                          SizedBox(height: 10),
                          Text(
                            'Riwayat\nData',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _navy,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Helper: Status Ember Card
  Widget _buildStatusEmberCard({
    required String statusText,
    required IconData icon,
    required Color bgColor,
    required Color textColor,
    required Color iconBgColor,
    required Color iconColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: textColor.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Status Ember',
                  style: TextStyle(
                    fontSize: 13,
                    color: textColor.withOpacity(0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      icon,
                      color: textColor,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon == Icons.check_circle ? Icons.check : icon,
              color: iconColor,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }
}

// ── 3 Halaman Tambahan (Placeholder) ───────────────────────────────────

// ── Halaman MyCropsScreen ───────────────────────────────────────────
class MyCropsScreen extends StatelessWidget {
  const MyCropsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        title: const Text(
          'My Crops',
          style: TextStyle(
            color: Color(0xFF1A237E),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('budidaya')
            .where('uid', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1A237E)),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Terjadi kesalahan: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.water_drop_outlined,
                      size: 72,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Belum ada ember terdaftar, tekan '+' untuk menambahkan.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final docs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final namaEmber = data['nama_ember'] ?? 'Ember Tanpa Nama';
              final rawTanggal = data['tanggal_tebar'];

              DateTime tanggalTebar;
              if (rawTanggal is Timestamp) {
                tanggalTebar = rawTanggal.toDate();
              } else if (rawTanggal is String) {
                tanggalTebar = DateTime.tryParse(rawTanggal) ?? DateTime.now();
              } else {
                tanggalTebar = DateTime.now();
              }

              final now = DateTime.now();
              final difference = DateTime(now.year, now.month, now.day)
                  .difference(DateTime(tanggalTebar.year, tanggalTebar.month, tanggalTebar.day))
                  .inDays;

              final prediksiPanen = tanggalTebar.add(const Duration(days: 75));
              final DateFormat formatter = DateFormat('dd MMMM yyyy');
              final formattedPanen = formatter.format(prediksiPanen);

              return _buildEmberCard(
                namaEmber: namaEmber,
                usiaHari: difference,
                prediksiPanen: formattedPanen,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmberCard({
    required String namaEmber,
    required int usiaHari,
    required String prediksiPanen,
  }) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.water_drop,
            color: Colors.blue,
            size: 26,
          ),
        ),
        title: Text(
          namaEmber,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A237E),
            fontSize: 15,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Usia: $usiaHari hari",
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                "Prediksi Panen Lele: $prediksiPanen",
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      ),
    );
  }
}

// ── Halaman PanduanScreen ───────────────────────────────────────────
class PanduanScreen extends StatelessWidget {
  const PanduanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        title: const Text(
          'Panduan',
          style: TextStyle(
            color: Color(0xFF1A237E),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildExpansionTile(
            title: "1. Cara Memulai (Menu My Crops)",
            content: "Buka tab 'My Crops' dan tekan tombol '+' di pojok kanan bawah. Masukkan nama ember dan pilih 'Tanggal Tebar Benih'. Aplikasi akan otomatis menghitung kapan lele dan kangkung Anda siap dipanen!",
            icon: Icons.water_drop,
          ),
          const SizedBox(height: 12),
          _buildExpansionTile(
            title: "2. Cara Lapor Harian (Menu Jurnal)",
            content: "Setiap hari, tekan tombol 'Isi Jurnal Harian' di Beranda. Masukkan takaran pakan dan pilih kondisi air. Jika Anda memilih air 'Keruh' atau 'Berbau', Koordinator akan otomatis menerima sinyal bahaya untuk membantu Anda.",
            icon: Icons.edit_document,
          ),
          const SizedBox(height: 12),
          _buildExpansionTile(
            title: "3. Tips Kapan Harus Ganti Air?",
            content: "Tidak perlu bingung. Cukup rutin isi Jurnal Harian. Jika air mulai berbau busuk, kuras 30% air lama dan ganti dengan air baru. Jangan lupa update jurnal Anda setelah mengganti air!",
            icon: Icons.info_outline,
          ),
        ],
      ),
    );
  }

  Widget _buildExpansionTile({
    required String title,
    required String content,
    required IconData icon,
  }) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(icon, color: const Color(0xFF1A237E)),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A237E),
            fontSize: 15,
          ),
        ),
        iconColor: const Color(0xFF1A237E),
        collapsedIconColor: Colors.grey,
        childrenPadding: const EdgeInsets.all(16),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              content,
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Halaman PengaturanScreen ─────────────────────────────────────────
class PengaturanScreen extends StatelessWidget {
  const PengaturanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        title: const Text(
          'Pengaturan',
          style: TextStyle(
            color: Color(0xFF1A237E),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: uid == null
          ? _buildContent(context, 'Pengguna Warga', 'Alamat belum diatur')
          : FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance.collection('warga').doc(uid).get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1A237E)),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return _buildContent(context, 'Pengguna Warga', 'Alamat belum diatur');
                }

                String nama = 'Pengguna Warga';
                String alamat = 'Alamat belum diatur';

                if (snapshot.hasData && snapshot.data!.exists) {
                  final data = snapshot.data!.data() as Map<String, dynamic>?;
                  if (data != null) {
                    nama = data['nama'] ?? 'Pengguna Warga';
                    alamat = data['alamat'] ?? 'Alamat belum diatur';
                  }
                }

                return _buildContent(context, nama, alamat);
              },
            ),
    );
  }

  Widget _buildContent(BuildContext context, String nama, String alamat) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.grey[300],
              child: const Icon(
                Icons.person,
                size: 64,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              nama,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A237E),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              alamat,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 48),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  if (context.mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  }
                },
                icon: const Icon(Icons.logout, color: Colors.white),
                label: const Text(
                  'Keluar Akun',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[700],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
