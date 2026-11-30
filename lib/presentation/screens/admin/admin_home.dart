import 'package:blood_link/core/service/firestore_service.dart';
import 'package:blood_link/data/models/hospital_blood_model.dart';
import 'package:blood_link/presentation/screens/auth/login.dart';
import 'package:blood_link/presentation/screens/inventory/update_hospital_inventory.dart';
import 'package:blood_link/themes/colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  final FirestoreService _firestoreService = FirestoreService();

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: MyColors.primaryColor,
        elevation: 2,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Admin Panel",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 10),
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildFeatureCard(context, Icons.people, "Staffs",
                          '/staffManagementPage'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildFeatureCard(context, Icons.person, "Donors",
                          '/donorManagementPage'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildFeatureCard(context, Icons.doorbell,
                          "Requests", '/bloodRequestsPage'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildFeatureCard(context, Icons.local_hospital,
                          "Banks", '/bloodBankList'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(30),
          ),
        ),
        toolbarHeight: 250, // Increased height for two rows
      ),
      body: StreamBuilder<List<HospitalBlood>>(
        stream: _firestoreService.streamAllHospitalBlood(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final bloodInventory = snapshot.data ?? [];

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Text(
                  "Blood Inventory",
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: MyColors.primaryColor),
                ),
                const SizedBox(height: 10),
                bloodInventory.isEmpty
                    ? const Center(child: Text('No blood inventory available'))
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: bloodInventory.length,
                        itemBuilder: (context, index) {
                          return _buildInventoryCard(bloodInventory[index]);
                        },
                      ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: MyColors.primaryColor,
        unselectedItemColor: Colors.grey,
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            Navigator.pushNamed(context, '/bloodBankList');
          } else if (index == 2) {
            _logout();
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: "Search"),
          BottomNavigationBarItem(icon: Icon(Icons.logout), label: "Logout"),
        ],
      ),
    );
  }

  Widget _buildInventoryCard(HospitalBlood hospitalBlood) {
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
            '${hospitalBlood.bloodType}${hospitalBlood.rhFactor}',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: MyColors.primaryColor),
          ),
          const SizedBox(height: 10),
          Text('Whole blood: ${hospitalBlood.components.wholeBlood} Pints'),
          Text('RBC: ${hospitalBlood.components.redBloodCells} ml'),
          Text('WBC: ${hospitalBlood.components.whiteBloodCells} ml'),
          Text('Platelets: ${hospitalBlood.components.platelets} ml'),
          Text('Plasma: ${hospitalBlood.components.plasma} ml'),
          Text(
              'Cryoprecipitate: ${hospitalBlood.components.cryoprecipitate} ml'),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) =>
                    UpdateHospitalInventory(hospitalBlood: hospitalBlood),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: MyColors.primaryColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Update', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(
      BuildContext context, IconData icon, String title, String route) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, route);
      },
      child: Container(
        height: 100,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: MyColors.primaryColor),
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(
              color: Colors.grey,
              spreadRadius: 2,
              blurRadius: 5,
              offset: Offset(0, 3),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: MyColors.primaryColor, size: 30),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: MyColors.primaryColor),
            ),
          ],
        ),
      ),
    );
  }
}
