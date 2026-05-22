import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MedicineDetailScreen extends StatefulWidget {
  final Map<String, dynamic> medicine;

  const MedicineDetailScreen({super.key, required this.medicine});

  @override
  State<MedicineDetailScreen> createState() => _MedicineDetailScreenState();
}

class _MedicineDetailScreenState extends State<MedicineDetailScreen> {
  late Map<String, dynamic> _currentMedicine;
  bool _isLoading = false;
  final _quantityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _currentMedicine = widget.medicine;
  }

  
  Future<void> _makeSale() async {
    final int? sellQuantity = int.tryParse(_quantityController.text.trim());
    if (sellQuantity == null || sellQuantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen geçerli bir satış adedi giriniz!'), backgroundColor: Colors.orange),
      );
      return;
    }

    final int currentStock = _currentMedicine['stock_count'] ?? 0;
    if (sellQuantity > currentStock) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stokta bu kadar ilaç bulunmuyor!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);
    final supabase = Supabase.instance.client;

    try {
      final double price = (_currentMedicine['price'] as num).toDouble();
      final double totalPrice = price * sellQuantity;
      final user = supabase.auth.currentUser;

      
      await supabase.from('sales').insert({
        'medicine_id': _currentMedicine['id'],
        'quantity': sellQuantity,
        'total_price': totalPrice,
        'sold_by': user?.id,
      });

      
      final int newStock = currentStock - sellQuantity;
      await supabase
          .from('medicines')
          .update({'stock_count': newStock})
          .eq('id', _currentMedicine['id']);

      if (mounted) {
        setState(() {
          _currentMedicine['stock_count'] = newStock; 
          _isLoading = false;
        });
        _quantityController.clear();
        Navigator.pop(context); 

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('₺$totalPrice tutarında satış başarıyla yapıldı ve stok güncellendi!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Satış esnasında hata oluştu: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  
  void _showSaleDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          top: 20.0,
          left: 20.0,
          right: 20.0,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20.0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Satış Miktarını Giriniz', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal), textAlign: TextAlign.center),
            const SizedBox(height: 15),
            TextFormField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Satılacak Adet', border: OutlineInputBorder(), prefixIcon: Icon(Icons.shopping_basket)),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _makeSale,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, padding: const EdgeInsets.symmetric(vertical: 14)),
              child: const Text('Satışı Onayla ve Stoktan Düş', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int stock = _currentMedicine['stock_count'] ?? 0;
    final bool isStockLow = stock <= 10;

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentMedicine['name'] ?? 'İlaç Detayı'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundColor: Colors.teal.withAlpha(26),
                            child: const Icon(Icons.medication, size: 50, color: Colors.teal),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _currentMedicine['name'] ?? 'İsimsiz İlaç',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.qr_code, color: Colors.teal),
                            title: const Text('Barkod Numarası'),
                            subtitle: Text(_currentMedicine['barcode'] ?? '-', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(Icons.attach_money, color: Colors.teal),
                            title: const Text('Satış Fiyatı'),
                            subtitle: Text('₺${_currentMedicine['price'] ?? '0.0'}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal)),
                          ),
                          const Divider(),
                          ListTile(
                            leading: Icon(Icons.inventory, color: isStockLow ? Colors.red : Colors.green),
                            title: const Text('Mevcut Stok'),
                            subtitle: Text('$stock Adet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isStockLow ? Colors.red : Colors.green)),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: isStockLow ? Colors.red[50] : Colors.green[50],
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                isStockLow ? 'Kritik Seviye' : 'Stok Yeterli',
                                style: TextStyle(color: isStockLow ? Colors.red[700] : Colors.green[700], fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton.icon(
                    onPressed: stock > 0 ? _showSaleDialog : null,
                    icon: const Icon(Icons.point_of_sale, color: Colors.white),
                    label: const Text('Bu İlacın Satışını Yap', style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange[800],
                      disabledBackgroundColor: Colors.grey,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}