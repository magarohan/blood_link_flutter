import 'package:blood_link/data/models/blood_bank_model.dart';
import 'package:blood_link/data/models/blood_model.dart';
import 'package:blood_link/data/models/hospital_blood_model.dart';
import 'package:blood_link/data/models/request_model.dart';
import 'package:blood_link/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Collection References
  CollectionReference get _usersCollection => _db.collection('users');
  CollectionReference get _bloodCollection => _db.collection('blood_inventory');
  CollectionReference get _bloodBanksCollection =>
      _db.collection('blood_banks');
  CollectionReference get _hospitalBloodCollection =>
      _db.collection('hospital_blood_inventory');
  CollectionReference get _requestsCollection => _db.collection('requests');

  // User Methods
  Future<void> saveUser(UserModel user) async {
    final docRef = user.id.isNotEmpty
        ? _usersCollection.doc(user.id)
        : _usersCollection.doc();

    final userToSave = user.id.isEmpty ? user.copyWith(id: docRef.id) : user;

    await docRef.set(userToSave.toJson());
  }

  Future<UserModel?> getUser(String id) async {
    final doc = await _usersCollection.doc(id).get();
    if (doc.exists) {
      return UserModel.fromJson(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  Stream<UserModel?> streamUser(String id) {
    return _usersCollection.doc(id).snapshots().map((doc) {
      if (doc.exists) {
        return UserModel.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    });
  }

  Future<List<UserModel>> getAllUsers() async {
    final query = await _usersCollection.get();
    return query.docs
        .map((doc) => UserModel.fromJson(doc.data() as Map<String, dynamic>))
        .toList();
  }

  Stream<List<UserModel>> streamAllUsers() {
    return _usersCollection.snapshots().map((query) => query.docs
        .map((doc) => UserModel.fromJson(doc.data() as Map<String, dynamic>))
        .toList());
  }

  Future<void> deleteUser(String id) async {
    await _usersCollection.doc(id).delete();
  }

  // Blood Inventory Methods
  Future<void> saveBlood(Blood blood) async {
    final docRef = blood.id != null
        ? _bloodCollection.doc(blood.id)
        : _bloodCollection.doc();
    await docRef.set(blood.toJson());
  }

  Future<Blood?> getBlood(String id) async {
    final doc = await _bloodCollection.doc(id).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      data['_id'] = doc.id; // Ensure ID is set from Firestore
      return Blood.fromJson(data);
    }
    return null;
  }

  Stream<Blood?> streamBlood(String id) {
    return _bloodCollection.doc(id).snapshots().map((doc) {
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['_id'] = doc.id;
        return Blood.fromJson(data);
      }
      return null;
    });
  }

  Future<List<Blood>> getAllBlood() async {
    final query = await _bloodCollection.get();
    return query.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      data['_id'] = doc.id;
      return Blood.fromJson(data);
    }).toList();
  }

  Stream<List<Blood>> streamAllBlood() {
    return _bloodCollection.snapshots().map((query) => query.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          data['_id'] = doc.id;
          return Blood.fromJson(data);
        }).toList());
  }

  Stream<List<Blood>> streamBloodByBank(String bloodBankId) {
    return _bloodCollection
        .where('bloodBankId', isEqualTo: bloodBankId)
        .snapshots()
        .map((query) => query.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              data['_id'] = doc.id;
              return Blood.fromJson(data);
            }).toList());
  }

  Future<void> deleteBlood(String id) async {
    await _bloodCollection.doc(id).delete();
  }

  // Blood Bank Methods
  Future<void> saveBloodBank(BloodBank bloodBank) async {
    final docRef = bloodBank.id != null
        ? _bloodBanksCollection.doc(bloodBank.id)
        : _bloodBanksCollection.doc();
    await docRef.set(bloodBank.toJson());
  }

  Future<BloodBank?> getBloodBank(String id) async {
    final doc = await _bloodBanksCollection.doc(id).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      data['_id'] = doc.id;
      return BloodBank.fromJson(data);
    }
    return null;
  }

  Stream<BloodBank?> streamBloodBank(String id) {
    return _bloodBanksCollection.doc(id).snapshots().map((doc) {
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['_id'] = doc.id;
        return BloodBank.fromJson(data);
      }
      return null;
    });
  }

  Future<List<BloodBank>> getAllBloodBanks() async {
    final query = await _bloodBanksCollection.get();
    return query.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      data['_id'] = doc.id;
      return BloodBank.fromJson(data);
    }).toList();
  }

  Stream<List<BloodBank>> streamAllBloodBanks() {
    return _bloodBanksCollection
        .snapshots()
        .map((query) => query.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              data['_id'] = doc.id;
              return BloodBank.fromJson(data);
            }).toList());
  }

  Future<void> deleteBloodBank(String id) async {
    await _bloodBanksCollection.doc(id).delete();
  }

  // Hospital Blood Methods
  Future<void> saveHospitalBlood(HospitalBlood hospitalBlood) async {
    final docRef = hospitalBlood.id != null
        ? _hospitalBloodCollection.doc(hospitalBlood.id)
        : _hospitalBloodCollection.doc();
    await docRef.set(hospitalBlood.toJson());
  }

  Future<HospitalBlood?> getHospitalBlood(String id) async {
    final doc = await _hospitalBloodCollection.doc(id).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      data['_id'] = doc.id;
      return HospitalBlood.fromJson(data);
    }
    return null;
  }

  Stream<HospitalBlood?> streamHospitalBlood(String id) {
    return _hospitalBloodCollection.doc(id).snapshots().map((doc) {
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['_id'] = doc.id;
        return HospitalBlood.fromJson(data);
      }
      return null;
    });
  }

  Future<List<HospitalBlood>> getAllHospitalBlood() async {
    final query = await _hospitalBloodCollection.get();
    return query.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      data['_id'] = doc.id;
      return HospitalBlood.fromJson(data);
    }).toList();
  }

  Stream<List<HospitalBlood>> streamAllHospitalBlood() {
    return _hospitalBloodCollection
        .snapshots()
        .map((query) => query.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              data['_id'] = doc.id;
              return HospitalBlood.fromJson(data);
            }).toList());
  }

  Future<void> deleteHospitalBlood(String id) async {
    await _hospitalBloodCollection.doc(id).delete();
  }

  // Request Methods
  Future<void> saveRequest(Request request) async {
    final docRef = request.id != null
        ? _requestsCollection.doc(request.id)
        : _requestsCollection.doc();
    await docRef.set(request.toJson());
  }

  Future<Request?> getRequest(String id) async {
    final doc = await _requestsCollection.doc(id).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      data['_id'] = doc.id;
      return Request.fromJson(data);
    }
    return null;
  }

  Stream<Request?> streamRequest(String id) {
    return _requestsCollection.doc(id).snapshots().map((doc) {
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['_id'] = doc.id;
        return Request.fromJson(data);
      }
      return null;
    });
  }

  Future<List<Request>> getAllRequests() async {
    final query = await _requestsCollection.get();
    return query.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      data['_id'] = doc.id;
      return Request.fromJson(data);
    }).toList();
  }

  Stream<List<Request>> streamAllRequests() {
    return _requestsCollection.snapshots().map((query) => query.docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          data['_id'] = doc.id;
          return Request.fromJson(data);
        }).toList());
  }

  Stream<List<Request>> streamRequestsByCriteria(
      String bloodType, String rhFactor) {
    return _requestsCollection
        .where('bloodType', isEqualTo: bloodType)
        .where('rhFactor', isEqualTo: rhFactor)
        .snapshots()
        .map((query) => query.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              data['_id'] = doc.id;
              return Request.fromJson(data);
            }).toList());
  }

  Future<void> deleteRequest(String id) async {
    await _requestsCollection.doc(id).delete();
  }
}
