import 'package:blood_link/core/service/firestore_service.dart';
import 'package:blood_link/data/models/blood_bank_model.dart' as model;
import 'package:blood_link/presentation/screens/custom_map_picker_dialog.dart';
import 'package:blood_link/presentation/screens/inventory/blood_bank_inventory.dart';
import 'package:blood_link/themes/colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:latlong2/latlong.dart';

class BloodBankList extends StatefulWidget {
  const BloodBankList({super.key});

  @override
  State<BloodBankList> createState() => _BloodBankListState();
}

class _BloodBankListState extends State<BloodBankList> {
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: MyColors.primaryColor,
        elevation: 2,
        title: const Text(
          "Blood Banks",
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
        ),
      ),
      body: StreamBuilder<List<model.BloodBank>>(
        stream: _firestoreService.streamAllBloodBanks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final bloodBanks = snapshot.data ?? [];
          if (bloodBanks.isEmpty) {
            return const Center(child: Text('No blood banks available'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: bloodBanks.length,
            itemBuilder: (context, index) {
              return _buildBloodBankCard(bloodBanks[index]);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/addBloodBank');
        },
        backgroundColor: MyColors.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildBloodBankCard(model.BloodBank bloodBank) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: MyColors.primaryColor),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(51),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  bloodBank.name,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: MyColors.primaryColor),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _showEditDialog(bloodBank),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: MyColors.primaryColor),
                    onPressed: () async {
                      try {
                        await _firestoreService.deleteBloodBank(bloodBank.id!);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Blood bank deleted")),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Error: $e")),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text('Address: ${bloodBank.address}'),
          Text('Contact: ${bloodBank.contact}'),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BloodBankInventoryScreen(
                        bloodBankId: bloodBank.id!,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: MyColors.primaryColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('View Inventory',
                    style: TextStyle(color: Colors.white)),
              ),
              ElevatedButton(
                onPressed: () {
                  double? lat = bloodBank.latitude != null
                      ? double.tryParse(bloodBank.latitude!)
                      : null;
                  double? lng = bloodBank.longitude != null
                      ? double.tryParse(bloodBank.longitude!)
                      : null;

                  showDialog(
                    context: context,
                    builder: (context) => MapPickerDialog(
                      initialLocation: (lat != null && lng != null)
                          ? LatLng(lat, lng)
                          : null,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('View Location',
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditDialog(model.BloodBank bloodBank) {
    final nameController = TextEditingController(text: bloodBank.name);
    final addressController = TextEditingController(text: bloodBank.address);
    final contactController = TextEditingController(text: bloodBank.contact);
    final emailController = TextEditingController(text: bloodBank.email);
    final latitudeController =
        TextEditingController(text: bloodBank.latitude ?? "");
    final longitudeController =
        TextEditingController(text: bloodBank.longitude ?? "");

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Blood Bank"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: "Name")),
                TextField(
                    controller: addressController,
                    decoration: const InputDecoration(labelText: "Address")),
                TextField(
                    controller: contactController,
                    decoration: const InputDecoration(labelText: "Contact")),
                TextField(
                    controller: emailController,
                    decoration: const InputDecoration(labelText: "Email")),
                TextField(
                    controller: latitudeController,
                    decoration: const InputDecoration(labelText: "Latitude")),
                TextField(
                    controller: longitudeController,
                    decoration: const InputDecoration(labelText: "Longitude")),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel")),
            TextButton(
              onPressed: () async {
                final updatedBloodBank = bloodBank.copyWith(
                  name: nameController.text,
                  address: addressController.text,
                  contact: contactController.text,
                  email: emailController.text,
                  latitude: latitudeController.text,
                  longitude: longitudeController.text,
                );
                await _firestoreService.saveBloodBank(updatedBloodBank);
                if (mounted) Navigator.pop(context);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }
}
