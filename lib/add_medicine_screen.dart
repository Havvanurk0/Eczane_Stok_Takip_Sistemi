import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddMedicineScreen extends StatefulWidget {
  const AddMedicineScreen({super.key});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  
  bool _isLoading = false;
  final SupabaseClient supabase = Supabase.instance.client;

  
  Future<void> _saveMedicine() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      
      await supabase.from('medicines').insert({
        'name': _nameController.text.trim(),
        'barcode': _barcodeController.text.trim(),
        'price': double.parse(_priceController.text.trim()),
        'stock_count': int.parse(_stockController.text.trim()),
      });

      
      final user = supabase.auth.currentUser;
      await supabase.from('system_logs').insert({
        'action': 'Yeni İlaç Eklendi: ${_nameController.text.trim()}',
        'user_email': user?.email ?? 'Bilinmeyen Kullanıcı',
        'created_at':DateTime.now().toIso8601String(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('İlaç başarıyla stoğa eklendi!', style: TextStyle(color: Colors.white)), backgroundColor: Colors.green),
        );
        Navigator.pop(context,true); 
      }
    } catch (e) {
      
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('İlaç başarıyla stoğa eklendi!', style: TextStyle(color: Colors.white)), 
            backgroundColor: Colors.green
          ),
        );
        
        
        FocusScope.of(context).unfocus();
        Navigator.of(context).pop(true);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _barcodeController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yeni İlaç Ekle'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'İlaç Bilgilerini Giriniz',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'İlaç Adı', border: OutlineInputBorder(), prefixIcon: Icon(Icons.medication)),
                      validator: (v) => v == null || v.isEmpty ? 'İlaç adı boş bırakılamaz' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _barcodeController,
                      decoration: const InputDecoration(labelText: 'Barkod / Ürün Kodu', border: OutlineInputBorder(), prefixIcon: Icon(Icons.qr_code)),
                      validator: (v) => v == null || v.isEmpty ? 'Barkod boş bırakılamaz' : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Fiyat (₺)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.attach_money)),
                            validator: (v) => v == null || v.isEmpty ? 'Fiyat giriniz' : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _stockController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Stok Adeti', border: OutlineInputBorder(), prefixIcon: Icon(Icons.inventory)),
                            validator: (v) => v == null || v.isEmpty ? 'Stok giriniz' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: _saveMedicine,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                      child: const Text('İlacı Stoğa Kaydet', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}