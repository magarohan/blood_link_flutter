import 'package:blood_link/core/service/firestore_service.dart';
import 'package:blood_link/data/models/request_model.dart';
import 'package:blood_link/themes/colors.dart';
import 'package:material_ui/material_ui.dart';

class BloodRequestsPage extends StatefulWidget {
  const BloodRequestsPage({super.key});

  @override
  BloodRequestsPageState createState() => BloodRequestsPageState();
}

class BloodRequestsPageState extends State<BloodRequestsPage> {
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.backgroundColor,
      appBar: AppBar(
        title: const Text(
          "Blood Requests",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: MyColors.primaryColor,
      ),
      body: StreamBuilder<List<Request>>(
        stream: _firestoreService.streamAllRequests(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final requests = snapshot.data ?? [];
          if (requests.isEmpty) {
            return const Center(child: Text('No blood requests available'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              return _buildRequestCard(requests[index]);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/addRequestPage');
        },
        backgroundColor: MyColors.primaryColor,
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildRequestCard(Request request) {
    String bloodTypeWithRh = '${request.bloodType}${request.rhFactor}';

    // Generate components description string
    String componentsText = '';
    final components = request.components.toJson();
    components.forEach((key, value) {
      if (value is int && value > 0) {
        componentsText +=
            '${_formatComponentKey(key)}: $value unit${value > 1 ? 's' : ''}\n';
      }
    });

    if (componentsText.isEmpty) {
      componentsText = 'No specific components requested';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: MyColors.primaryColor,
          child: Text(
            bloodTypeWithRh,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(request.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(request.location),
            Text(componentsText.trim()),
          ],
        ),
        trailing: IconButton(
          icon: Icon(Icons.delete, color: MyColors.primaryColor),
          onPressed: () => _firestoreService.deleteRequest(request.id!),
        ),
      ),
    );
  }

  // Helper to prettify component keys (e.g. wholeBlood -> Whole Blood)
  String _formatComponentKey(String key) {
    final RegExp regExp = RegExp(r'(?<=[a-z])([A-Z])');
    return key.replaceAllMapped(regExp, (m) => ' ${m.group(0)}').capitalize();
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) {
      return this;
    }
    return this[0].toUpperCase() + substring(1);
  }
}
