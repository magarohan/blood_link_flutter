import 'package:blood_link/core/service/firestore_service.dart';
import 'package:blood_link/data/models/hospital_blood_model.dart';
import 'package:blood_link/presentation/screens/auth/login.dart';
import 'package:blood_link/presentation/screens/inventory/update_hospital_inventory.dart';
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
      appBar: AppBar(title: const Text("Admin Panel")),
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

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.6,
                children: [
                  _buildFeatureCard(context, Icons.people_outline, "Staff",
                      '/staffManagementPage'),
                  _buildFeatureCard(context, Icons.volunteer_activism_outlined,
                      "Donors", '/donorManagementPage'),
                  _buildFeatureCard(context, Icons.notifications_none,
                      "Requests", '/bloodRequestsPage'),
                  _buildFeatureCard(context, Icons.local_hospital_outlined,
                      "Blood banks", '/bloodBankList'),
                ],
              ),
              const SizedBox(height: 24),
              Text("Blood inventory",
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              if (bloodInventory.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: Text('No blood inventory available')),
                ),
              for (final item in bloodInventory) _buildInventoryCard(item),
            ],
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 1) {
            Navigator.pushNamed(context, '/bloodBankList');
          } else if (index == 2) {
            _logout();
          }
        },
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: "Home"),
          NavigationDestination(icon: Icon(Icons.search), label: "Search"),
          NavigationDestination(icon: Icon(Icons.logout), label: "Log out"),
        ],
      ),
    );
  }

  Widget _buildInventoryCard(HospitalBlood hospitalBlood) {
    final scheme = Theme.of(context).colorScheme;
    final c = hospitalBlood.components;
    Widget row(String k, String v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(k, style: TextStyle(color: scheme.onSurfaceVariant)),
              Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${hospitalBlood.bloodType}${hospitalBlood.rhFactor}',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: scheme.primary),
                ),
              ),
              const SizedBox(height: 12),
              row('Whole blood', '${c.wholeBlood} pints'),
              row('RBC', '${c.redBloodCells} ml'),
              row('WBC', '${c.whiteBloodCells} ml'),
              row('Platelets', '${c.platelets} ml'),
              row('Plasma', '${c.plasma} ml'),
              row('Cryoprecipitate', '${c.cryoprecipitate} ml'),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => UpdateHospitalInventory(
                          hospitalBlood: hospitalBlood),
                    );
                  },
                  child: const Text('Update'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard(
      BuildContext context, IconData icon, String title, String route) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: scheme.primary, size: 28),
              const SizedBox(height: 8),
              Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
  }
}
