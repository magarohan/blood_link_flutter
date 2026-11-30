import 'package:blood_link/core/service/firestore_service.dart';
import 'package:blood_link/data/models/hospital_blood_model.dart';
import 'package:blood_link/themes/colors.dart';
import 'package:material_ui/material_ui.dart';

class UpdateHospitalInventory extends StatefulWidget {
  final HospitalBlood hospitalBlood;

  const UpdateHospitalInventory({super.key, required this.hospitalBlood});

  @override
  State<UpdateHospitalInventory> createState() =>
      _UpdateHospitalInventoryState();
}

class _UpdateHospitalInventoryState extends State<UpdateHospitalInventory> {
  final FirestoreService _firestoreService = FirestoreService();
  late HospitalBlood _currentBlood;

  @override
  void initState() {
    super.initState();
    _currentBlood = widget.hospitalBlood;
  }

  Future<void> _updateInventory() async {
    try {
      await _firestoreService.saveHospitalBlood(_currentBlood);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Inventory updated successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Error: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Update ${_currentBlood.bloodType}${_currentBlood.rhFactor}',
        style: TextStyle(color: MyColors.primaryColor),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildComponentRow(
                'Whole Blood', _currentBlood.components.wholeBlood, (val) {
              setState(() {
                _currentBlood = _currentBlood.copyWith(
                  components:
                      _currentBlood.components.copyWith(wholeBlood: val),
                );
              });
            }),
            _buildComponentRow(
                'Red Blood Cells', _currentBlood.components.redBloodCells,
                (val) {
              setState(() {
                _currentBlood = _currentBlood.copyWith(
                  components:
                      _currentBlood.components.copyWith(redBloodCells: val),
                );
              });
            }),
            _buildComponentRow(
                'White Blood Cells', _currentBlood.components.whiteBloodCells,
                (val) {
              setState(() {
                _currentBlood = _currentBlood.copyWith(
                  components:
                      _currentBlood.components.copyWith(whiteBloodCells: val),
                );
              });
            }),
            _buildComponentRow('Platelets', _currentBlood.components.platelets,
                (val) {
              setState(() {
                _currentBlood = _currentBlood.copyWith(
                  components: _currentBlood.components.copyWith(platelets: val),
                );
              });
            }),
            _buildComponentRow('Plasma', _currentBlood.components.plasma,
                (val) {
              setState(() {
                _currentBlood = _currentBlood.copyWith(
                  components: _currentBlood.components.copyWith(plasma: val),
                );
              });
            }),
            _buildComponentRow(
                'Cryoprecipitate', _currentBlood.components.cryoprecipitate,
                (val) {
              setState(() {
                _currentBlood = _currentBlood.copyWith(
                  components:
                      _currentBlood.components.copyWith(cryoprecipitate: val),
                );
              });
            }),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _updateInventory,
          style: ElevatedButton.styleFrom(
            backgroundColor: MyColors.primaryColor,
          ),
          child: const Text(
            "Save Changes",
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildComponentRow(String label, int value, Function(int) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          Row(
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => onChanged(value > 0 ? value - 1 : 0),
                icon:
                    const Icon(Icons.remove_circle_outline, color: Colors.red),
              ),
              SizedBox(
                width: 40,
                child: Text(
                  '$value',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => onChanged(value + 1),
                icon: const Icon(Icons.add_circle_outline, color: Colors.green),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
