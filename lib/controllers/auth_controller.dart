import '../models/user_model.dart';

class AuthController {
  static UserModel? currentUser;
  static final List<UserModel> registeredUsers = [];

  static void register(UserModel user) {
    registeredUsers.add(user);
  }

  static bool login(String email, String password) {
    for (var user in registeredUsers) {
      if (user.email == email && user.password == password) {
        currentUser = user;
        return true;
      }
    }
    return false;
  }

  static void logout() {
    currentUser = null;
  }
}