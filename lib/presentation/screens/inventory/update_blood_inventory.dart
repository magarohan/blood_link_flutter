// CLEAN START
import 'package:blood_link/core/service/firestore_service.dart';
import 'package:blood_link/data/models/blood_model.dart';
import 'package:blood_link/themes/colors.dart';
import 'package:material_ui/material_ui.dart';

class UpdateBloodInventory extends StatefulWidget {
  final Blood blood;

  const UpdateBloodInventory({super.key, required this.blood});

  @override
  State<UpdateBloodInventory> createState() => _UpdateBloodInventoryState();
}

class _UpdateBloodInventoryState extends State<UpdateBloodInventory> {
  final FirestoreService _firestoreService = FirestoreService();

  late TextEditingController wholeBloodController;
  late TextEditingController rbcController;
  late TextEditingController wbcController;
  late TextEditingController plateletsController;
  late TextEditingController plasmaController;
  late TextEditingController cryoController;

  @override
  void initState() {
    super.initState();
    wholeBloodController =
        TextEditingController(text: widget.blood.components.wholeBlood.toString());
    rbcController =
        TextEditingController(text: widget.blood.components.redBloodCells.toString());
    wbcController =
        TextEditingController(text: widget.blood.components.whiteBloodCells.toString());
    plateletsController =
        TextEditingController(text: widget.blood.components.platelets.toString());
    plasmaController =
        TextEditingController(text: widget.blood.components.plasma.toString());
    cryoController =
        TextEditingController(text: widget.blood.components.cryoprecipitate.toString());
  }

  @override
  void dispose() {
    wholeBloodController.dispose();
    rbcController.dispose();
    wbcController.dispose();
    plateletsController.dispose();
    plasmaController.dispose();
    cryoController.dispose();
    super.dispose();
  }

  int _parseValue(String value) {
    return int.tryParse(value.replaceAll(RegExp(r'[^\d]'), '')) ?? 0;
  }

  Future<void> _updateInventory() async {
    final updatedBlood = widget.blood.copyWith(
      components: BloodComponents(
        wholeBlood: _parseValue(wholeBloodController.text),
        redBloodCells: _parseValue(rbcController.text),
        whiteBloodCells: _parseValue(wbcController.text),
        platelets: _parseValue(plateletsController.text),
        plasma: _parseValue(plasmaController.text),
        cryoprecipitate: _parseValue(cryoController.text),
      ),
    );

    try {
      await _firestoreService.saveBlood(updatedBlood);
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
    return Scaffold(
      backgroundColor: MyColors.backgroundColor,
      appBar: AppBar(
        title: const Text('Update Blood Inventory',
            style: TextStyle(color: Colors.white)),
        backgroundColor: MyColors.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Updating: ${widget.blood.bloodType}${widget.blood.rhFactor}',
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red),
            ),
            const SizedBox(height: 20),
            _buildTextField('Whole Blood (Pints)', wholeBloodController),
            _buildTextField('Red Blood Cells (ml)', rbcController),
            _buildTextField('White Blood Cells (ml)', wbcController),
            _buildTextField('Platelets (ml)', plateletsController),
            _buildTextField('Plasma (ml)', plasmaController),
            _buildTextField('Cryoprecipitate (ml)', cryoController),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _updateInventory,
              style: ElevatedButton.styleFrom(
                backgroundColor: MyColors.primaryColor,
                padding: const EdgeInsets.symmetric(
                    horizontal: 40, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Update Inventory',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        keyboardType: TextInputType.number,
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
        ),
      ),
    );
  }
}
