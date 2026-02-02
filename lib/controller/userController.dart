
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:toko_merchandise/models/user.dart';
import 'package:http/http.dart' as http;

class UserController {

  // Register user menggunakan SharedPreferences (untuk web compatibility)
  Future<String> registerUser(User user) async {
    String message = "Registration Failed";

    try {
      final pref = await SharedPreferences.getInstance();
      
      // Get existing users list
      String? usersJson = pref.getString("users_list");
      List<dynamic> users = usersJson != null ? jsonDecode(usersJson) : [];
      
      // Check if email already exists
      bool emailExists = users.any((u) => u['email'] == user.email);
      if (emailExists) {
        return "Email already registered";
      }
      
      // Add new user
      users.add({
        'id': users.length + 1,
        'nama': user.nama,
        'email': user.email,
        'password': user.password
      });
      
      // Save back to SharedPreferences
      await pref.setString("users_list", jsonEncode(users));
      message = "Registration Successful";
    } catch (e) {
      print("Register error: $e");
      message = "Registration Failed: $e";
    }

    return message;
  }

  // Login user menggunakan SharedPreferences (untuk web compatibility)
  Future<String> loginUser(User user) async {
    String message = "Login Failed";
    
    try {
      final pref = await SharedPreferences.getInstance();
      
      // Get existing users list
      String? usersJson = pref.getString("users_list");
      if (usersJson == null) {
        return "User not found";
      }
      
      List<dynamic> users = jsonDecode(usersJson);
      
      // Find user by email
      var existingUser = users.firstWhere(
        (u) => u['email'] == user.email,
        orElse: () => null
      );
      
      if (existingUser != null) {
        if (existingUser['password'] == user.password) {
          message = "Login Successful";
          await pref.setString("nama", existingUser['nama']);
          await pref.setString("email", existingUser['email']);
        } else {
          message = "Incorrect Password or Email";
        }
      } else {
        message = "User not found";
      }
    } catch (e) {
      print("Login error: $e");
      message = "Login Failed: $e";
    }
    
    return message;
  }

  Future<String> loginWithApi(String email, String password) async {
    String message = "Login Failed";

    try {
      // Coba login dengan API terlebih dahulu
      final response = await http.post(
        Uri.parse("http://10.202.0.119/api_toko_hmif/login.php"),
        body: {
          "email": email,
          "password": password
        }
      ).timeout(Duration(seconds: 5));

      if (response.statusCode == 200) {
        Map json = jsonDecode(response.body);
        if (json['status'] == "success") {
          message = "Login Successful";
          final pref = await SharedPreferences.getInstance();
          await pref.setString("nama", json['data']['nama']);
          await pref.setString("email", json['data']['email']);
        } else {
          message = json['message'];
        }
      }
    } catch (e) {
      // Jika API gagal, gunakan login lokal
      print("API login failed, using local login: $e");
      message = await loginUser(User(id: 0, nama: "", email: email, password: password));
    }

    return message;
  }

  Future<bool> checkSession() async {
    final pref = await SharedPreferences.getInstance();
    String? email = pref.getString("email");
    if (email != null && email.isNotEmpty) {
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    final pref = await SharedPreferences.getInstance();
    await pref.remove("nama");
    await pref.remove("email");
  }
}