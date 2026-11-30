import 'package:blood_link/core/constants/enums.dart';
import 'package:blood_link/core/service/firestore_service.dart';
import 'package:blood_link/data/models/user_model.dart';
import 'package:blood_link/presentation/widgets/custom_button_widget.dart';
import 'package:blood_link/presentation/widgets/custom_text_field.dart';
import 'package:blood_link/themes/colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../config/app_config.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  ProfilePageState createState() => ProfilePageState();
}

class ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController bloodTypeController;
  late TextEditingController rhFactorController;
  late TextEditingController locationController;

  String? donorId;
  late Future<AppConfig> _configFuture;
  final FirestoreService _firestoreService = FirestoreService();
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    emailController = TextEditingController();
    bloodTypeController = TextEditingController();
    rhFactorController = TextEditingController();
    locationController = TextEditingController();

    _configFuture = AppConfig.loadFromAsset();
    _loadDonorInfo();
  }

  Future<void> _loadDonorInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('donorId');
    setState(() {
      donorId = id;
    });

    if (id != null && id.isNotEmpty) {
      try {
        final UserModel? user = await _firestoreService.getUser(id);
        if (user != null) {
          setState(() {
            _user = user;
            nameController.text = user.name;
            emailController.text = user.email;
            bloodTypeController.text = user.bloodType ?? '';
            rhFactorController.text = user.rhFactor ?? '';
            locationController.text = user.location;
          });
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error loading profile: $e")),
          );
        }
      }
    }
  }

  Future<void> _saveProfile() async {
    if (_user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User data not loaded")),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      try {
        final updatedUser = _user!.copyWith(
          name: nameController.text,
          email: emailController.text,
          bloodType: bloodTypeController.text,
          rhFactor: rhFactorController.text,
          location: locationController.text,
        );

        await _firestoreService.saveUser(updatedUser);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("✅ Profile updated successfully")),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("❌ Error saving profile: $e")),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.backgroundColor,
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: MyColors.primaryColor,
      ),
      body: FutureBuilder<AppConfig>(
        future: _configFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final config = snapshot.data!;
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  CustomTextField(hint: "Name", controller: nameController),
                  CustomTextField(hint: "Email", controller: emailController),
                  CustomTextField(
                      hint: "Blood Type", controller: bloodTypeController),
                  CustomTextField(
                      hint: "Rh Factor", controller: rhFactorController),
                  CustomTextField(
                      hint: "Location", controller: locationController),
                  const SizedBox(height: 20),
                  CustomButton(
                    type: ButtonType.text,
                    title: "Save Profile",
                    onPressed: _saveProfile,
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
