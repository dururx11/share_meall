import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import 'login_screen.dart'; // Çıkış için eklendi

class RestaurantScreen extends StatefulWidget {
  const RestaurantScreen({super.key});

  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen> {
  final TextEditingController _foodController = TextEditingController();
  final TextEditingController _portionController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      var state = context.read<AppState>();
      _addressController.text = state.restaurantAddress;
    });
  }

  void _logout() {
    context.read<AppState>().logout();
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    var state = context.watch<AppState>();
    var pendingRequests = state.customerRequests.where((r) => r.status == 'pending').toList();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(state.currentUser?.name ?? 'Restoran Paneli', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.exit_to_app),
            tooltip: 'Çıkış Yap',
            onPressed: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)]),
              child: TextField(
                controller: _addressController,
                decoration: InputDecoration(
                  hintText: 'Restoranınızın Açık Adresini Yazın',
                  prefixIcon: const Icon(Icons.location_on, color: Colors.grey),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.save, color: Colors.orange),
                    onPressed: () {
                      state.setRestaurantAddress(_addressController.text);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Adres kaydedildi!')));
                      FocusScope.of(context).unfocus();
                    },
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                ),
                onChanged: (val) => state.setRestaurantAddress(val),
              ),
            ),
            const SizedBox(height: 20),

            const Text('Canlı Bildirimler', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade300)),
              child: Column(
                children: [
                  if (state.customerRequests.where((r) => r.status != 'pending').isEmpty && state.askidaBildirimleri.isEmpty)
                    const Text('Yeni bildirim bulunmuyor.', style: TextStyle(color: Colors.grey)),
                  ...state.askidaBildirimleri.map((bildirim) {
                    return _buildNotificationItem(Icons.card_giftcard, Colors.purple, bildirim);
                  }),
                  ...state.customerRequests.where((r) => r.status != 'pending').map((req) {
                    if (req.status == 'delivered') {
                      return _buildNotificationItem(Icons.check_circle, Colors.green, "Teslimat Başarılı: Kurye, ${req.requestedFoodName} siparişini müşteriye teslim etti.");
                    } else if (req.status == 'on_the_way') {
                      return _buildNotificationItem(Icons.navigation, Colors.blue, "Kurye Yolda: ${req.requestedFoodName} siparişi müşteriye götürülüyor.");
                    } else if (req.status == 'courier_called') {
                      return _buildNotificationItem(Icons.electric_moped, Colors.orange, "Kurye Tetiklendi: ${req.requestedFoodName} siparişi için restorana geliyor.");
                    }
                    return const SizedBox.shrink();
                  }),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text('Gelen Yemek Talepleri', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade300)),
              child: pendingRequests.isEmpty 
                  ? const Text('Bekleyen müşteri talebi yok.', style: TextStyle(color: Colors.grey))
                  : Column(
                      children: pendingRequests.map((req) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: Colors.blue.withOpacity(0.05), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blue.shade200)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${req.customerName} talebi:", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              Text("İstenen: ${req.requestedFoodName}"),
                              Text("Adres: ${req.address}", style: TextStyle(color: Colors.grey[700], fontSize: 13)),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                                  onPressed: () {
                                    state.approveRequestAndCallCourier(req.id);
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Onaylandı! Kurye çağrılıyor...')));
                                  },
                                  child: const Text('Onayla ve Kurye Çağır', style: TextStyle(color: Colors.white)),
                                ),
                              )
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
            const SizedBox(height: 20),

            const Text('Menüye Yemek Ekle', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(flex: 3, child: TextField(controller: _foodController, decoration: InputDecoration(hintText: 'Yemek Adı', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none)))),
                const SizedBox(width: 8),
                Expanded(flex: 2, child: TextField(controller: _portionController, keyboardType: TextInputType.number, decoration: InputDecoration(hintText: 'Fazla Pors.', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none)))),
                const SizedBox(width: 8),
                Expanded(flex: 2, child: TextField(controller: _priceController, keyboardType: TextInputType.number, decoration: InputDecoration(hintText: 'Fiyat (₺)', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none)))),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                onPressed: () {
                  if (_foodController.text.isNotEmpty && _priceController.text.isNotEmpty) {
                    int porsiyon = _portionController.text.isEmpty ? 0 : int.parse(_portionController.text);
                    double fiyat = double.parse(_priceController.text);
                    state.addFoodPost(_foodController.text, porsiyon, fiyat);
                    _foodController.clear(); _portionController.clear(); _priceController.clear();
                    FocusScope.of(context).unfocus();
                  }
                },
                child: const Text('Menüye Ekle', style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 20),

            const Text('Menüdeki Yemekler', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.activePosts.length,
              itemBuilder: (context, index) {
                var post = state.activePosts[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text('${post.foodDetails} (${post.price} ₺)', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Kalan Fazlalık: ${post.portions} porsiyon\nAskıdaki Yemek: ${post.askidaPortions} porsiyon'),
                    trailing: const Icon(Icons.fastfood, color: Colors.orange),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationItem(IconData icon, Color color, String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: color.withOpacity(0.05), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withOpacity(0.2))),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: TextStyle(color: Colors.grey[800], fontSize: 13))),
        ],
      ),
    );
  }
}