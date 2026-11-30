import 'package:blood_link/core/service/firestore_service.dart';
import 'package:blood_link/data/models/blood_model.dart';
import 'package:blood_link/presentation/screens/auth/login.dart';
import 'package:blood_link/presentation/screens/inventory/update_blood_inventory.dart';
import 'package:blood_link/presentation/widgets/custom_dropdown_widget.dart';
import 'package:blood_link/presentation/widgets/custom_text_field.dart';
import 'package:blood_link/themes/colors.dart';
import 'package:material_ui/material_ui.dart';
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

  void _showAddInventoryDialog() {
    String selectedBloodType = 'A';
    String selectedRhFactor = '+';
    final TextEditingController wholeBloodController = TextEditingController();
    final TextEditingController rbcController = TextEditingController();
    final TextEditingController wbcController = TextEditingController();
    final TextEditingController plateletsController = TextEditingController();
    final TextEditingController plasmaController = TextEditingController();
    final TextEditingController cryoController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Blood Inventory'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomDropdownWidget(
                      label: 'Blood Type',
                      items: const ['A', 'B', 'AB', 'O'],
                      value: selectedBloodType,
                      onChanged: (value) {
                        setDialogState(() {
                          selectedBloodType = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    CustomDropdownWidget(
                      label: 'Rh Factor',
                      items: const ['+', '-'],
                      value: selectedRhFactor,
                      onChanged: (value) {
                        setDialogState(() {
                          selectedRhFactor = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      label: 'Whole Blood (Pints)',
                      controller: wholeBloodController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      label: 'RBC (ml)',
                      controller: rbcController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      label: 'WBC (ml)',
                      controller: wbcController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      label: 'Platelets (ml)',
                      controller: plateletsController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      label: 'Plasma (ml)',
                      controller: plasmaController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      label: 'Cryoprecipitate (ml)',
                      controller: cryoController,
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final blood = Blood(
                      bloodBankId: widget.bloodBankId,
                      bloodType: selectedBloodType,
                      rhFactor: selectedRhFactor,
                      components: BloodComponents(
                        wholeBlood:
                            int.tryParse(wholeBloodController.text) ?? 0,
                        redBloodCells: int.tryParse(rbcController.text) ?? 0,
                        whiteBloodCells: int.tryParse(wbcController.text) ?? 0,
                        platelets: int.tryParse(plateletsController.text) ?? 0,
                        plasma: int.tryParse(plasmaController.text) ?? 0,
                        cryoprecipitate: int.tryParse(cryoController.text) ?? 0,
                      ),
                      createdAt: DateTime.now(),
                    );
                    await _firestoreService.saveBlood(blood);
                    if (context.mounted) Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MyColors.primaryColor,
                  ),
                  child:
                      const Text('Save', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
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
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddInventoryDialog,
        backgroundColor: MyColors.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
