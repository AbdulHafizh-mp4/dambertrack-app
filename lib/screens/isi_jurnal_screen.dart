import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class IsiJurnalScreen extends StatefulWidget {
  const IsiJurnalScreen({super.key});

  @override
  State<IsiJurnalScreen> createState() => _IsiJurnalScreenState();
}

class _IsiJurnalScreenState extends State<IsiJurnalScreen> {
  static const Color _navy = Color(0xFF1A237E);

  final TextEditingController _pakanController = TextEditingController();
  final TextEditingController _catatanController = TextEditingController();
  final TextEditingController _ikanMatiController = TextEditingController(text: '0');

  // Pilihan kondisi visual air
  final List<String> _kondisiOptions = ['Bening', 'Keruh', 'Berbau'];
  String _selectedKondisi = 'Bening';

  bool _isLoading = false;

  @override
  void dispose() {
    _pakanController.dispose();
    _catatanController.dispose();
    _ikanMatiController.dispose();
    super.dispose();
  }

  // ── Simpan data ke Firestore ──────────────────────────────────────────
  Future<void> _simpanData() async {
    setState(() => _isLoading = true);

    try {
      final String? uid = FirebaseAuth.instance.currentUser?.uid;
      String namaUser = 'Warga';

      if (uid != null) {
        final DocumentSnapshot doc =
            await FirebaseFirestore.instance.collection('warga').doc(uid).get();
        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>?;
          if (data != null) {
            namaUser = data['nama'] ?? 'Warga';
          }
        }
      }

      await FirebaseFirestore.instance.collection('jurnal_harian').add({
        'uid': uid,
        'nama_warga': namaUser,
        'pakan_gram': int.tryParse(_pakanController.text.trim()) ?? 0,
        'visual_air': _selectedKondisi,
        'catatan': _catatanController.text.trim(),
        'ikan_mati': int.parse(_ikanMatiController.text.trim().isEmpty ? '0' : _ikanMatiController.text.trim()),
        'tanggal': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data berhasil disimpan!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // ── AppBar ───────────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        leading: const BackButton(color: _navy),
        title: const Text(
          'Isi Jurnal Perawatan',
          style: TextStyle(
            color: _navy,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),

      // ── Body ─────────────────────────────────────────────────────────
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),

            // ── 1. Takaran Pakan ──────────────────────────────────────
            _buildSectionLabel('Takaran Pakan', isRequired: true),
            const SizedBox(height: 8),
            TextField(
              controller: _pakanController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Takaran Pakan (gram)',
                hintText: 'Masukkan angka',
                prefixIcon: const Icon(Icons.scale_outlined, color: _navy),
                labelStyle: const TextStyle(color: _navy),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _navy, width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.grey[300]!, width: 1.5),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),

            const SizedBox(height: 28),

            // ── 2. Kondisi Visual Air ─────────────────────────────────
            _buildSectionLabel('Kondisi Visual Air', isRequired: true),
            const SizedBox(height: 12),
            Row(
              children: _kondisiOptions.map((option) {
                final bool isSelected = _selectedKondisi == option;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: option != _kondisiOptions.last ? 10 : 0,
                    ),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedKondisi = option),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        decoration: BoxDecoration(
                          color: isSelected ? _navy : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? _navy : Colors.grey[300]!,
                            width: 1.8,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: _navy.withValues(alpha: 0.25),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  )
                                ]
                              : [],
                        ),
                        child: Column(
                          children: [
                            Icon(
                              _kondisiIcon(option),
                              color: isSelected ? Colors.white : Colors.grey[500],
                              size: 22,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              option,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.grey[700],
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 28),

            // ── 3. Ikan Mati Hari Ini ─────────────────────────────────
            _buildSectionLabel('Ikan Mati Hari Ini (Ekor)', isRequired: false),
            const SizedBox(height: 8),
            TextField(
              controller: _ikanMatiController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Ikan Mati Hari Ini (Ekor)',
                hintText: 'Masukkan angka',
                prefixIcon: const Icon(Icons.heart_broken, color: _navy),
                labelStyle: const TextStyle(color: _navy),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _navy, width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.grey[300]!, width: 1.5),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),

            const SizedBox(height: 28),

            // ── 4. Catatan Tambahan ───────────────────────────────────
            _buildSectionLabel('Catatan Tambahan', isRequired: false),
            const SizedBox(height: 8),
            TextField(
              controller: _catatanController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Catatan Tambahan (Opsional)',
                hintText: 'Tuliskan observasi lainnya...',
                alignLabelWithHint: true,
                labelStyle: const TextStyle(color: _navy),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: _navy, width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Colors.grey[300]!, width: 1.5),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),

            const SizedBox(height: 40),

            // ── Tombol Simpan ─────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _simpanData,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.save_alt_rounded, color: Colors.white),
                label: const Text(
                  'Simpan Data',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _navy,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 4,
                  shadowColor: _navy.withValues(alpha: 0.4),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ── Helper: Label bagian form ─────────────────────────────────────────
  Widget _buildSectionLabel(String label, {required bool isRequired}) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A237E),
          ),
        ),
        if (isRequired) ...[
          const SizedBox(width: 4),
          const Text(
            '*',
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ],
    );
  }

  // ── Helper: Ikon per kondisi air ──────────────────────────────────────
  IconData _kondisiIcon(String kondisi) {
    switch (kondisi) {
      case 'Bening':
        return Icons.water_drop_outlined;
      case 'Keruh':
        return Icons.cloudy_snowing;
      case 'Berbau':
        return Icons.warning_amber_outlined;
      default:
        return Icons.help_outline;
    }
  }
}
