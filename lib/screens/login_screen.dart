import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import 'restaurant_screen.dart';
import 'courier_screen.dart';
import 'customer_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String selectedRole = 'Restoran';
  bool isLoginMode = true; // Giriş mi Kayıt mı?
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void _submit() {
    if (_nameController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen isim ve şifre alanlarını doldurun!')));
      return;
    }

    var state = context.read<AppState>();
    String userRole = selectedRole == 'Restoran' ? 'restaurant' : selectedRole == 'Kurye' ? 'courier' : 'user';
    
    String result = isLoginMode 
        ? state.login(_nameController.text, _passwordController.text, userRole)
        : state.register(_nameController.text, _passwordController.text, userRole);

    if (result == 'success') {
      _passwordController.clear();
      if (selectedRole == 'Restoran') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RestaurantScreen()));
      } else if (selectedRole == 'Kurye') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CourierScreen()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CustomerScreen()));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.delivery_dining, size: 80, color: Colors.orange),
              const SizedBox(height: 16),
              const Text('Share Meal', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 12),
              Text('İsrafın önüne geç, fazlasını paylaş.\nYardımlaşma ağına katılarak umut ol.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey[600], height: 1.4)),
              const SizedBox(height: 30),

              Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)]),
                child: Row(
                  children: ['Müşteri', 'Kurye', 'Restoran'].map((role) {
                    bool isSelected = selectedRole == role;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => selectedRole = role),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(color: isSelected ? Colors.orange : Colors.transparent, borderRadius: BorderRadius.circular(30)),
                          child: Text(role, textAlign: TextAlign.center, style: TextStyle(color: isSelected ? Colors.white : Colors.grey[700], fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),

              Text(isLoginMode ? 'Sisteme Giriş Yap' : 'Yeni Hesap Oluştur', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: selectedRole == 'Restoran' ? 'Restoran Adı' : selectedRole == 'Kurye' ? 'Kurye Adı / Plaka' : 'Adınız Soyadınız',
                  prefixIcon: const Icon(Icons.person, color: Colors.orange),
                  filled: true, fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: 'Şifreniz',
                  prefixIcon: const Icon(Icons.lock, color: Colors.orange),
                  filled: true, fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                  onPressed: _submit,
                  child: Text(isLoginMode ? 'Giriş Yap' : 'Kayıt Ol', style: const TextStyle(fontSize: 18, color: Colors.white)),
                ),
              ),
              const SizedBox(height: 16),

              TextButton(
                onPressed: () => setState(() => isLoginMode = !isLoginMode),
                child: Text(isLoginMode ? 'Hesabınız yok mu? Kayıt Ol' : 'Zaten hesabınız var mı? Giriş Yap', style: const TextStyle(color: Colors.blue)),
              )
            ],
          ),
        ),
      ),
    );
  }
}