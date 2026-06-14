import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../app_state.dart';
import 'login_screen.dart'; // Çıkış için eklendi

class CourierScreen extends StatefulWidget {
  const CourierScreen({super.key});

  @override
  State<CourierScreen> createState() => _CourierScreenState();
}

class _CourierScreenState extends State<CourierScreen> {
  Future<void> _launchNavigation() async {
    final Uri url = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=restaurant_location');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _logout() {
    context.read<AppState>().logout();
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    var state = context.watch<AppState>();
    var activeDeliveryRequests = state.customerRequests.where((r) => r.status == 'courier_called' || r.status == 'on_the_way').toList();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(state.currentUser?.name ?? 'Kurye Paneli', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.exit_to_app), tooltip: 'Çıkış Yap', onPressed: _logout),
        ],
      ),
      body: Column(
        children: [
          GestureDetector(
            onTap: _launchNavigation,
            child: Container(
              height: 90,
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.orange.shade200), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)]),
              child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.map_outlined, size: 32, color: Colors.orange), SizedBox(height: 6), Text('Haritayı / Navigasyonu Aç', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold))]),
            ),
          ),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 16.0), child: Align(alignment: Alignment.centerLeft, child: Text('Aktif Teslimat Görevleri', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
          const SizedBox(height: 10),
          Expanded(
            child: activeDeliveryRequests.isEmpty
                ? const Center(child: Text("Şu an aktif teslimat görevi bulunmuyor.", style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: activeDeliveryRequests.length,
                    itemBuilder: (context, index) {
                      var req = activeDeliveryRequests[index];
                      bool isOnTheWay = req.status == 'on_the_way';
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [const Icon(Icons.delivery_dining, color: Colors.orange, size: 26), const SizedBox(width: 8), Expanded(child: Text(req.requestedFoodName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))]),
                              const Divider(height: 20),
                              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.store, color: Colors.grey, size: 18), const SizedBox(width: 8), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Alınacak Konum (Restoran)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.grey)), Text(req.restaurantName, style: const TextStyle(fontWeight: FontWeight.w600)), Text(state.restaurantAddress.isNotEmpty ? state.restaurantAddress : 'Restoran adresi girilmedi', style: TextStyle(color: Colors.grey[800], fontSize: 13))]))]),
                              const SizedBox(height: 12),
                              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.person_pin_circle, color: Colors.blue, size: 18), const SizedBox(width: 8), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Teslim Edilecek Konum (Müşteri)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.grey)), Text('Alıcı: ${req.customerName}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)), Text(req.address, style: TextStyle(color: Colors.grey[800], fontSize: 13))]))]),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: isOnTheWay ? Colors.grey[200] : Colors.orange, foregroundColor: isOnTheWay ? Colors.grey[700] : Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), onPressed: isOnTheWay ? null : () => state.updateRequestStatus(req.id, 'on_the_way'), child: Text(isOnTheWay ? 'Yola Çıkıldı' : 'Yola Çık'))),
                                  const SizedBox(width: 12),
                                  Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: isOnTheWay ? Colors.green : Colors.grey[200], foregroundColor: isOnTheWay ? Colors.white : Colors.grey[500], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), onPressed: !isOnTheWay ? null : () { state.updateRequestStatus(req.id, 'delivered'); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Teslimat başarıyla tamamlandı!'))); }, child: const Text('Teslim Et'))),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}