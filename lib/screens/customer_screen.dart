import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import 'login_screen.dart'; // Çıkış için eklendi

class CustomerScreen extends StatefulWidget {
  const CustomerScreen({super.key});

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cardNameController = TextEditingController();
  final TextEditingController _cardNoController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  bool _is3DSecureChecked = true;

  void _logout() {
    context.read<AppState>().logout();
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    var state = context.watch<AppState>();
    var availableFoods = state.activePosts.where((p) => (p.portions + p.askidaPortions) > 0).toList();
    var allMenuFoods = state.activePosts;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: Text('Hoş Geldin, ${state.currentUser?.name ?? "Müşteri"}', style: const TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
          actions: [
            IconButton(icon: const Icon(Icons.exit_to_app), tooltip: 'Çıkış Yap', onPressed: _logout),
          ],
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            tabs: [Tab(text: "Yemek Talep Et"), Tab(text: "Askıya Yemek Bırak")],
          ),
        ),
        body: TabBarView(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(controller: _addressController, decoration: InputDecoration(hintText: 'Teslimat Adresinizi Yazın (Zorunlu)', prefixIcon: const Icon(Icons.location_on, color: Colors.grey), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none))),
                  const SizedBox(height: 16),
                  const Text('Talep Edilebilecek Yemekler', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Expanded(
                    child: availableFoods.isEmpty
                        ? const Center(child: Text("Şu an mevcut veya askıda yemek bulunmuyor.", style: TextStyle(color: Colors.grey)))
                        : ListView.builder(
                            itemCount: availableFoods.length,
                            itemBuilder: (context, index) {
                              var food = availableFoods[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  title: Text(food.foodDetails, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text('${food.restaurantName}\n(Fazla: ${food.portions}, Askıda: ${food.askidaPortions})'),
                                  trailing: ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                                    onPressed: () {
                                      if (_addressController.text.isEmpty) {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen önce adresinizi yazın!')));
                                        return;
                                      }
                                      state.requestSpecificFood(food.id, food.foodDetails, food.restaurantName, _addressController.text);
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Talebiniz restorana iletildi. Onay bekleniyor.')));
                                    },
                                    child: const Text('Bunu İstiyorum', style: TextStyle(color: Colors.white)),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Güvenli Online Ödeme Bilgileri', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  TextField(controller: _cardNameController, decoration: InputDecoration(labelText: 'Kart Sahibinin Adı Soyadı', prefixIcon: const Icon(Icons.person), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none))),
                  const SizedBox(height: 10),
                  TextField(controller: _cardNoController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Kart Numarası', prefixIcon: const Icon(Icons.credit_card), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none))),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _expiryController, decoration: InputDecoration(labelText: 'Son Kul. Tarihi (AA/YY)', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none)))),
                      const SizedBox(width: 10),
                      Expanded(child: TextField(controller: _cvvController, obscureText: true, decoration: InputDecoration(labelText: 'CVC / CVV', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none)))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Checkbox(value: _is3DSecureChecked, activeColor: Colors.green, onChanged: (val) => setState(() => _is3DSecureChecked = val ?? true)),
                      const Text('3D Secure Güvenli Ödeme Protokolü Aktif', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.green)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Restoran Menüsünden Askıya Yemek Seçin', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Expanded(
                    child: allMenuFoods.isEmpty
                        ? const Center(child: Text("Sistemde henüz restoran menüsü yok.", style: TextStyle(color: Colors.grey)))
                        : ListView.builder(
                            itemCount: allMenuFoods.length,
                            itemBuilder: (context, index) {
                              var menuFood = allMenuFoods[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  title: Text(menuFood.foodDetails, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  subtitle: Text('Restoran: ${menuFood.restaurantName}'),
                                  trailing: ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                    onPressed: () {
                                      if (_cardNameController.text.isEmpty || _cardNoController.text.isEmpty || _expiryController.text.isEmpty || _cvvController.text.isEmpty) {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen tüm ödeme bilgilerini eksiksiz doldurun!')));
                                        return;
                                      }
                                      state.addAskidaYemek(menuFood.id, _cardNameController.text);
                                      String doneeName = _cardNameController.text;
                                      _cardNameController.clear(); _cardNoController.clear(); _expiryController.clear(); _cvvController.clear();
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sayın $doneeName, ${menuFood.foodDetails} başarıyla askıya bırakıldı!')));
                                    },
                                    child: Text('Öde ve Bırak (${menuFood.price} ₺)', style: const TextStyle(color: Colors.white)),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}