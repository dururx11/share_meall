class AppUser {
  final String id;
  final String name;
  final String role; 
  final String password; // Güvenlik için şifre eklendi
  int points;

  AppUser({required this.id, required this.name, required this.role, required this.password, this.points = 0});
}

class FoodPost {
  final String id;
  final String restaurantName;
  final String foodDetails;
  int portions; 
  int askidaPortions; 
  double price; 
  String status; 

  FoodPost({
    required this.id,
    required this.restaurantName,
    required this.foodDetails,
    required this.portions,
    this.askidaPortions = 0,
    required this.price,
    this.status = 'available',
  });
}

class CustomerRequest {
  final String id;
  final String customerName;
  final String address;
  final String requestedFoodId;
  final String requestedFoodName;
  final String restaurantName;
  String status; 

  CustomerRequest({
    required this.id,
    required this.customerName,
    required this.address,
    required this.requestedFoodId,
    required this.requestedFoodName,
    required this.restaurantName,
    this.status = 'pending',
  });
}