import 'package:blood_link/core/service/firestore_service.dart';
import 'package:blood_link/data/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Repository {
  final FirestoreService _firestoreService = FirestoreService();

  Repository();

  Future<String?> loginAdmin(String email, String password) async {
    if (email == "admin" && password == "admin") {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('adminToken', 'admin_token_placeholder');
      return "admin";
    }
    return null;
  }

  // NOTE: Ideally, login should be handled by FirebaseAuthService.
  // This is a simplified version using Firestore to simulate donor/bloodbank checks.
  Future<Map<String, dynamic>?> loginDonor(
      String email, String password) async {
    // In a real app, you'd use Firebase Auth.
    // Here we'll just check if a user with this email exists in Firestore for demonstration.
    final users = await _firestoreService.getAllUsers();
    final donor = users.where((u) => u.email == email).firstOrNull;

    if (donor != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('donorId', donor.id);
      await prefs.setString('donorName', donor.name);
      await prefs.setString('donorBloodType', donor.bloodType ?? '');
      await prefs.setString('donorRhFactor', donor.rhFactor ?? '');
      await prefs.setString('donorEmail', donor.email);
      await prefs.setString('donorLocation', donor.location);
      await prefs.setString('donorToken', 'firebase_token_placeholder');

      return {
        "type": "donor",
        "data": donor.toJson(),
      };
    }
    return null;
  }

  Future<Map<String, dynamic>?> loginBloodBank(
      String email, String password) async {
    final bloodBanks = await _firestoreService.getAllBloodBanks();
    final bloodBank = bloodBanks.where((bb) => bb.email == email).firstOrNull;

    if (bloodBank != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('bloodBankToken', 'firebase_token_placeholder');
      await prefs.setString('bloodBankId', bloodBank.id!);

      return {
        "type": "bloodBank",
        "data": bloodBank.toJson(),
      };
    }
    return null;
  }

  Future<void> registerDonor(UserModel donor, String password) async {
    await _firestoreService.saveUser(donor);
  }

  Future<Map<String, String?>> getStoredSession() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      "donorToken": prefs.getString('donorToken'),
      "bloodBankToken": prefs.getString('bloodBankToken'),
      "bloodBankId": prefs.getString('bloodBankId'),
      "adminToken": prefs.getString('adminToken'),
    };
  }

  Future<void> createDonor(UserModel model) async {
    await _firestoreService.saveUser(model);
  }

  Future<List<UserModel>> fetchDonors() async {
    return await _firestoreService.getAllUsers();
  }

  Future<UserModel?> getDonor(String id) async {
    return await _firestoreService.getUser(id);
  }

  Future<void> deleteDonor(String id) async {
    await _firestoreService.deleteUser(id);
  }

  Future<void> updateDonor(String donorId, UserModel model) async {
    await _firestoreService.saveUser(model);
  }
}
