import 'package:blood_link/core/service/firestore_service.dart';
import 'package:blood_link/data/models/blood_bank_model.dart' as model;
import 'package:flutter/material.dart';
import 'package:blood_link/themes/colors.dart';
import 'package:blood_link/presentation/screens/inventory/blood_bank_inventory.dart';
import 'package:blood_link/presentation/screens/map_page.dart';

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
          Text(
            bloodBank.name,
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: MyColors.primaryColor),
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

                  if (lat != null && lng != null && lat != 0.0 && lng != 0.0) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MapPage(
                          name: bloodBank.name,
                          latitude: lat,
                          longitude: lng,
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Invalid location data')),
                    );
                  }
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
}
