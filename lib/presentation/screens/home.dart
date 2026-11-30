import 'package:blood_link/core/service/firestore_service.dart';
import 'package:blood_link/data/models/request_model.dart';
import 'package:blood_link/presentation/screens/auth/login.dart';
import 'package:blood_link/themes/colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? donorName;
  String? donorBloodType;
  String? donorRhFactor;
  bool isLoading = true;
  final FirestoreService _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('donorToken');

    if (token != null && token.isNotEmpty) {
      _loadDonorInfo();
    } else {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  Future<void> _loadDonorInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('donorName');
    final bloodType = prefs.getString('donorBloodType');
    final rhFactor = prefs.getString('donorRhFactor');

    if (name != null && bloodType != null && rhFactor != null) {
      setState(() {
        donorName = name;
        donorBloodType = bloodType;
        donorRhFactor = rhFactor;
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No donor info found. Please log in again.')),
      );
    }
  }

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
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: MyColors.backgroundColor,
      appBar: AppBar(
        title: Text(
          donorName != null ? 'Welcome, $donorName!' : 'Welcome!',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: MyColors.primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: (donorBloodType != null && donorRhFactor != null)
          ? StreamBuilder<List<Request>>(
              stream: _firestoreService.streamRequestsByCriteria(
                  donorBloodType!, donorRhFactor!),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final requests = snapshot.data ?? [];
                if (requests.isEmpty) {
                  return const Center(
                      child: Text('No matching blood requests found.'));
                }
                return ListView.builder(
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final request = requests[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 16),
                      elevation: 2,
                      child: ListTile(
                        title: Text('Requested by: ${request.name}'),
                        subtitle: Text('Location: ${request.location}'),
                        trailing: Text(
                          '${request.bloodType} ${request.rhFactor}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: MyColors.primaryColor,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            )
          : const Center(child: Text('Please update your profile info.')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(builder: (context) => const DonationPage()),
          // );
        },
        label: const Text('Donate'),
        icon: const Icon(Icons.favorite),
        backgroundColor: MyColors.primaryColor,
        foregroundColor: Colors.white,
      ),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: MyColors.primaryColor,
        unselectedItemColor: Colors.grey,
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            Navigator.pushNamed(context, '/bloodBankList');
          } else if (index == 2) {
            Navigator.pushNamed(context, '/profile');
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: "Search"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
