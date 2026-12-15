import 'package:blood_link/core/constants/enums.dart';
import 'package:blood_link/core/service/firestore_service.dart';
import 'package:blood_link/data/models/user_model.dart';
import 'package:blood_link/presentation/widgets/custom_button_widget.dart';
import 'package:blood_link/presentation/widgets/custom_text_field.dart';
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
  bool _isEditing = false;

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
            _fillControllers(user);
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

  void _fillControllers(UserModel user) {
    nameController.text = user.name;
    emailController.text = user.email;
    bloodTypeController.text = user.bloodType ?? '';
    rhFactorController.text = user.rhFactor ?? '';
    locationController.text = user.location;
  }

  void _cancelEdit() {
    if (_user != null) _fillControllers(_user!);
    setState(() => _isEditing = false);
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
          setState(() {
            _user = updatedUser;
            _isEditing = false;
          });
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
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    bloodTypeController.dispose();
    rhFactorController.dispose();
    locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final name = _user?.name ?? '';
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Profile' : 'My Profile'),
        actions: [
          if (!_isEditing && _user != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit profile',
              onPressed: () => setState(() => _isEditing = true),
            ),
        ],
      ),
      body: FutureBuilder<AppConfig>(
        future: _configFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: scheme.primaryContainer,
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                CustomTextField(
                    label: "Name",
                    controller: nameController,
                    enabled: _isEditing),
                const SizedBox(height: 16),
                CustomTextField(
                    label: "Email",
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    enabled: _isEditing),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: CustomTextField(
                          label: "Blood type",
                          controller: bloodTypeController,
                          enabled: _isEditing),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                          label: "Rh factor",
                          controller: rhFactorController,
                          enabled: _isEditing),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CustomTextField(
                    label: "Location",
                    controller: locationController,
                    enabled: _isEditing),
                const SizedBox(height: 28),
                if (_isEditing) ...[
                  CustomButton(
                    type: ButtonType.text,
                    title: "Save Profile",
                    color: scheme.primary,
                    onPressed: _saveProfile,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _cancelEdit,
                    child: const Text("Cancel"),
                  ),
                ] else
                  CustomButton(
                    type: ButtonType.text,
                    title: "Edit Profile",
                    color: scheme.primary,
                    onPressed: () => setState(() => _isEditing = true),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
