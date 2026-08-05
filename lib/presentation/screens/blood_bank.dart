import 'package:blood_link/core/service/firestore_service.dart';
import 'package:blood_link/data/models/blood_model.dart';
import 'package:blood_link/presentation/screens/auth/login.dart';
import 'package:blood_link/themes/colors.dart';
import 'package:blood_link/presentation/screens/inventory/update_blood_inventory.dart';
import 'package:flutter/material.dart';
import 'package:pie_chart/pie_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BloodBankDashboard extends StatefulWidget {
  final String bloodBankId;

  const BloodBankDashboard({super.key, required this.bloodBankId});

  @override
  State<BloodBankDashboard> createState() => _BloodBankDashboardState();
}

class _BloodBankDashboardState extends State<BloodBankDashboard> {
  final FirestoreService _firestoreService = FirestoreService();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('bloodBankToken');

    if (token == null || token.isEmpty) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  Map<String, double> getPieChartData(List<Blood> inventory) {
    Map<String, double> dataMap = {};
    for (var item in inventory) {
      String type = '${item.bloodType}${item.rhFactor}';
      double quantity = item.components.wholeBlood.toDouble();
      if (quantity > 0) {
        dataMap[type] = quantity;
      }
    }
    return dataMap.isEmpty ? {'No Data': 1} : dataMap;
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
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: MyColors.backgroundColor,
      appBar: AppBar(
        title: const Text('Blood Inventory',
            style: TextStyle(color: Colors.white)),
        backgroundColor: MyColors.primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: StreamBuilder<List<Blood>>(
        stream: _firestoreService.streamBloodByBank(widget.bloodBankId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final inventory = snapshot.data ?? [];
          if (inventory.isEmpty) {
            return const Center(
              child: Text(
                'No blood inventory available',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),
                PieChart(
                  dataMap: getPieChartData(inventory),
                  chartRadius: MediaQuery.of(context).size.width / 2.5,
                  colorList: const [
                    Colors.red,
                    Colors.blue,
                    Colors.green,
                    Colors.orange,
                    Colors.purple,
                    Colors.yellow
                  ],
                  legendOptions: const LegendOptions(
                    showLegendsInRow: false,
                    legendPosition: LegendPosition.right,
                  ),
                  chartValuesOptions: const ChartValuesOptions(
                    showChartValuesInPercentage: true,
                    showChartValuesOutside: true,
                  ),
                ),
                const SizedBox(height: 20),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(10),
                  itemCount: inventory.length,
                  itemBuilder: (context, index) {
                    final blood = inventory[index];
                    return Container(
                      padding: const EdgeInsets.all(16.0),
                      margin: const EdgeInsets.symmetric(vertical: 8.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.red),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withAlpha(51),
                            spreadRadius: 2,
                            blurRadius: 5,
                            offset: const Offset(0, 3),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${blood.bloodType}${blood.rhFactor}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                              'Whole Blood: ${blood.components.wholeBlood} Pints'),
                          Text('RBC: ${blood.components.redBloodCells} ml'),
                          Text('WBC: ${blood.components.whiteBloodCells} ml'),
                          Text('Platelets: ${blood.components.platelets} ml'),
                          Text('Plasma: ${blood.components.plasma} ml'),
                          Text(
                              'Cryoprecipitate: ${blood.components.cryoprecipitate} ml'),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      UpdateBloodInventory(blood: blood),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: MyColors.primaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text('Update',
                                style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
