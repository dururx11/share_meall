import 'package:flutter/material.dart';
import 'models.dart';

class AppState extends ChangeNotifier {
  AppUser? currentUser;
  
  bool isCourierAvailable = true;
  List<FoodPost> activePosts = [];
  List<CustomerRequest> customerRequests = []; 
  String restaurantAddress = ""; 
  List<String> askidaBildirimleri = []; 

  // YENİ: Kayıtlı Kullanıcılar Veritabanı (Uygulama açık kaldıkça hafızada tutar)
  List<AppUser> registeredUsers = [];

  // Giriş Yapma Mantığı
  String login(String name, String password, String role) {
    try {
      var user = registeredUsers.firstWhere((u) => u.name == name && u.role == role);
      if (user.password == password) {
        currentUser = user;
        notifyListeners();
        return 'success';
      } else {
        return 'Hatalı şifre girdiniz!';
      }
    } catch (e) {
      return 'Kullanıcı bulunamadı. Lütfen önce kayıt olun.';
    }
  }

  // Kayıt Olma Mantığı
  String register(String name, String password, String role) {
    if (registeredUsers.any((u) => u.name == name && u.role == role)) {
      return 'Bu isimde bir kullanıcı zaten var. Lütfen giriş yapın.';
    }
    var newUser = AppUser(id: DateTime.now().toString(), name: name, role: role, password: password);
    registeredUsers.add(newUser);
    currentUser = newUser;
    notifyListeners();
    return 'success';
  }

  // Çıkış Yapma Mantığı
  void logout() {
    currentUser = null;
    notifyListeners();
  }

  void setRestaurantAddress(String address) {
    restaurantAddress = address;
    notifyListeners();
  }

  void addAskidaYemek(String foodId, String donorName) {
    var post = activePosts.firstWhere((p) => p.id == foodId);
    post.askidaPortions++;
    askidaBildirimleri.insert(0, "Askıya Yemek Bırakıldı: $donorName, '${post.foodDetails}' yemeğinden 1 porsiyon bağışladı.");
    notifyListeners();
  }

  void requestSpecificFood(String foodId, String foodName, String restName, String address) {
    customerRequests.add(CustomerRequest(
      id: DateTime.now().toString(),
      customerName: currentUser?.name ?? 'Müşteri',
      address: address,
      requestedFoodId: foodId,
      requestedFoodName: foodName,
      restaurantName: restName,
      status: 'pending',
    ));
    notifyListeners();
  }

  void approveRequestAndCallCourier(String requestId) {
    var request = customerRequests.firstWhere((r) => r.id == requestId);
    var post = activePosts.firstWhere((p) => p.id == request.requestedFoodId);
    
    if (post.askidaPortions > 0) {
      post.askidaPortions--;
      request.status = 'courier_called';
      post.status = 'courier_called';
      notifyListeners();
    } else if (post.portions > 0) {
      post.portions--;
      request.status = 'courier_called';
      post.status = 'courier_called';
      notifyListeners();
    }
  }

  void updateRequestStatus(String requestId, String newStatus) {
    var request = customerRequests.firstWhere((r) => r.id == requestId);
    request.status = newStatus;
    
    if (newStatus == 'delivered') {
      var post = activePosts.firstWhere((p) => p.id == request.requestedFoodId);
      if (post.portions == 0 && post.askidaPortions == 0) {
        post.status = 'finished';
      }
    }
    notifyListeners();
  }

  void addFoodPost(String details, int portions, double price) {
    activePosts.add(FoodPost(
      id: DateTime.now().toString(),
      restaurantName: currentUser?.name ?? 'Bilinmeyen',
      foodDetails: details,
      portions: portions,
      price: price,
    ));
    notifyListeners();
  }
}