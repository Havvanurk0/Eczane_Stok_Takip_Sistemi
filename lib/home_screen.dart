import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_screen.dart';
import 'add_medicine_screen.dart';
import 'medicine_detail_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SupabaseClient supabase = Supabase.instance.client;
  List<dynamic> _medicines = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMedicines();
    _addLog(); 
  }

  
  Future<void> _fetchMedicines() async {
    try {
      final data = await supabase
          .from('medicines')
          .select()
          .order('name', ascending: true);
      setState(() {
        _medicines = data;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Veriler çekilirken hata oluştu: $e')),
        );
      }
    }
  }

  
  Future<void> _addLog() async {
    try {
      final user = supabase.auth.currentUser;
      await supabase.from('system_logs').insert({
        'action': 'Kullanıcı Ana Sayfaya Giriş Yaptı',
        'user_email': user?.email ?? 'Bilinmeyen Kullanıcı',
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Log hatası: $e');
    }
  }

  
  Future<void> _signOut() async {
    await supabase.auth.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Eczane Stok Yönetimi', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Çıkış Yap',
            onPressed: _signOut,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : _medicines.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'Stokta hiç ilaç bulunmuyor.',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 8),
                      const Text('Sağ alttaki butondan ilk ilacı ekleyin.', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _medicines.length,
                  itemBuilder: (context, index) {
                    final medicine = _medicines[index];
                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MedicineDetailScreen(medicine: medicine),
                            ),
                          );
                        },
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: Colors.teal.withAlpha(26),
                          child: const Icon(Icons.medication, color: Colors.teal),
                        ),
                        title: Text(
                          medicine['name'] ?? 'İsimsiz İlaç',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text('Barkod: ${medicine['barcode'] ?? '-'}'),
                            Text('Fiyat: ₺${medicine['price'] ?? '0.0'}', style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: (medicine['stock_count'] ?? 0) > 10 ? Colors.green[50] : Colors.red[50],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Stok: ${medicine['stock_count'] ?? 0}',
                            style: TextStyle(
                              color: (medicine['stock_count'] ?? 0) > 10 ? Colors.green[700] : Colors.red[700],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddMedicineScreen()),
          );
          if (result == true) {
            _fetchMedicines(); 
          }
        },
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}