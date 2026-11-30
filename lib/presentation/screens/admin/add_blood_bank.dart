import 'package:blood_link/core/service/firestore_service.dart';
import 'package:blood_link/data/models/blood_bank_model.dart';
import 'package:blood_link/presentation/screens/custom_map_picker_dialog.dart';
import 'package:blood_link/presentation/widgets/custom_text_field.dart';
import 'package:blood_link/themes/colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';

class AddBloodBankPage extends StatefulWidget {
  const AddBloodBankPage({super.key});

  @override
  State<AddBloodBankPage> createState() => _AddBloodBankPageState();
}

class _AddBloodBankPageState extends State<AddBloodBankPage> {
  final FirestoreService _firestoreService = FirestoreService();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lngController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  Future<void> _saveBloodBank() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final bloodBank = BloodBank(
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      contact: _contactController.text.trim(),
      email: _emailController.text.trim(),
      latitude: _latController.text.trim().isEmpty
          ? null
          : _latController.text.trim(),
      longitude: _lngController.text.trim().isEmpty
          ? null
          : _lngController.text.trim(),
      createdAt: DateTime.now(),
    );

    try {
      await _firestoreService.saveBloodBank(bloodBank);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Blood Bank added successfully!')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding blood bank: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickLocation() async {
    final result = await showDialog<LatLng>(
      context: context,
      builder: (context) => const MapPickerDialog(),
    );

    if (result != null) {
      setState(() {
        _latController.text = result.latitude.toString();
        _lngController.text = result.longitude.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.backgroundColor,
      appBar: AppBar(
        title:
            const Text("Add Blood Bank", style: TextStyle(color: Colors.white)),
        backgroundColor: MyColors.primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                controller: _nameController,
                hint: "Blood Bank Name",
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _addressController,
                hint: "Address",
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _contactController,
                hint: "Contact Number",
                // keyboardType: TextInputType.phone, // CustomTextField might not support this directly
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _emailController,
                hint: "Email",
                // keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _latController,
                      hint: "Latitude (Optional)",
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextField(
                      controller: _lngController,
                      hint: "Longitude (Optional)",
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _pickLocation,
                icon: const Icon(Icons.map, color: Colors.white),
                label: const Text("Pick from Map",
                    style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: MyColors.secondaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveBloodBank,
                style: ElevatedButton.styleFrom(
                  backgroundColor: MyColors.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Save Blood Bank",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
