import 'dart:convert';

import 'package:blood_link/data/models/blood_bank_model.dart';
import 'package:blood_link/data/models/blood_model.dart';
import 'package:blood_link/data/models/hospital_blood_model.dart';
import 'package:blood_link/data/models/request_model.dart';
import 'package:blood_link/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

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
    final json = userToSave.toJson();
    _logJson('Save User', json);

    await docRef.set(json);
  }

  Future<UserModel?> getUser(String id) async {
    final doc = await _usersCollection.doc(id).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      _logJson('Get User ($id)', data);
      return UserModel.fromJson(data);
    }
    return null;
  }

  Stream<UserModel?> streamUser(String id) {
    return _usersCollection.doc(id).snapshots().map((doc) {
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        _logJson('Stream User ($id)', data);
        return UserModel.fromJson(data);
      }
      return null;
    });
  }

  Future<List<UserModel>> getAllUsers() async {
    final query = await _usersCollection.get();
    final users = query.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return UserModel.fromJson(data);
    }).toList();
    _logJson('Get All Users', {'count': users.length});
    return users;
  }

  Stream<List<UserModel>> streamAllUsers() {
    return _usersCollection.snapshots().map((query) {
      final users = query.docs
          .map((doc) => UserModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
      _logJson('Stream All Users', {'count': users.length});
      return users;
    });
  }

  Future<void> deleteUser(String id) async {
    await _usersCollection.doc(id).delete();
  }

  // Blood Inventory Methods
  Future<void> saveBlood(Blood blood) async {
    final docRef = blood.id != null
        ? _bloodCollection.doc(blood.id)
        : _bloodCollection.doc();
    final json = blood.toJson();
    _logJson('Save Blood', json);
    await docRef.set(json);
  }

  Future<Blood?> getBlood(String id) async {
    final doc = await _bloodCollection.doc(id).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      data['_id'] = doc.id; // Ensure ID is set from Firestore
      _logJson('Get Blood ($id)', data);
      return Blood.fromJson(data);
    }
    return null;
  }

  Stream<Blood?> streamBlood(String id) {
    return _bloodCollection.doc(id).snapshots().map((doc) {
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['_id'] = doc.id;
        _logJson('Stream Blood ($id)', data);
        return Blood.fromJson(data);
      }
      return null;
    });
  }

  Future<List<Blood>> getAllBlood() async {
    final query = await _bloodCollection.get();
    final results = query.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      data['_id'] = doc.id;
      return Blood.fromJson(data);
    }).toList();
    _logJson('Get All Blood', {'count': results.length});
    return results;
  }

  Stream<List<Blood>> streamAllBlood() {
    return _bloodCollection.snapshots().map((query) {
      final results = query.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['_id'] = doc.id;
        return Blood.fromJson(data);
      }).toList();
      _logJson('Stream All Blood', {'count': results.length});
      return results;
    });
  }

  Stream<List<Blood>> streamBloodByBank(String bloodBankId) {
    return _bloodCollection
        .where('bloodBankId', isEqualTo: bloodBankId)
        .snapshots()
        .map((query) {
      final results = query.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['_id'] = doc.id;
        return Blood.fromJson(data);
      }).toList();
      _logJson(
          'Stream Blood By Bank ($bloodBankId)', {'count': results.length});
      return results;
    });
  }

  Future<void> deleteBlood(String id) async {
    await _bloodCollection.doc(id).delete();
  }

  // Blood Bank Methods
  Future<void> saveBloodBank(BloodBank bloodBank) async {
    final docRef = bloodBank.id != null
        ? _bloodBanksCollection.doc(bloodBank.id)
        : _bloodBanksCollection.doc();
    final json = bloodBank.toJson();
    _logJson('Save Blood Bank', json);
    await docRef.set(json);
  }

  Future<BloodBank?> getBloodBank(String id) async {
    final doc = await _bloodBanksCollection.doc(id).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      data['_id'] = doc.id;
      _logJson('Get Blood Bank ($id)', data);
      return BloodBank.fromJson(data);
    }
    return null;
  }

  Stream<BloodBank?> streamBloodBank(String id) {
    return _bloodBanksCollection.doc(id).snapshots().map((doc) {
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['_id'] = doc.id;
        _logJson('Stream Blood Bank ($id)', data);
        return BloodBank.fromJson(data);
      }
      return null;
    });
  }

  Future<List<BloodBank>> getAllBloodBanks() async {
    final query = await _bloodBanksCollection.get();
    final results = query.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      data['_id'] = doc.id;
      return BloodBank.fromJson(data);
    }).toList();
    _logJson('Get All Blood Banks', {'count': results.length});
    return results;
  }

  Stream<List<BloodBank>> streamAllBloodBanks() {
    return _bloodBanksCollection.snapshots().map((query) {
      final results = query.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['_id'] = doc.id;
        return BloodBank.fromJson(data);
      }).toList();
      _logJson('Stream All Blood Banks', {'count': results.length});
      return results;
    });
  }

  Future<void> deleteBloodBank(String id) async {
    await _bloodBanksCollection.doc(id).delete();
  }

  // Hospital Blood Methods
  Future<void> saveHospitalBlood(HospitalBlood hospitalBlood) async {
    final docRef = hospitalBlood.id != null
        ? _hospitalBloodCollection.doc(hospitalBlood.id)
        : _hospitalBloodCollection.doc();
    final json = hospitalBlood.toJson();
    _logJson('Save Hospital Blood', json);
    await docRef.set(json);
  }

  Future<HospitalBlood?> getHospitalBlood(String id) async {
    final doc = await _hospitalBloodCollection.doc(id).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      data['_id'] = doc.id;
      _logJson('Get Hospital Blood ($id)', data);
      return HospitalBlood.fromJson(data);
    }
    return null;
  }

  Stream<HospitalBlood?> streamHospitalBlood(String id) {
    return _hospitalBloodCollection.doc(id).snapshots().map((doc) {
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['_id'] = doc.id;
        _logJson('Stream Hospital Blood ($id)', data);
        return HospitalBlood.fromJson(data);
      }
      return null;
    });
  }

  Future<List<HospitalBlood>> getAllHospitalBlood() async {
    final query = await _hospitalBloodCollection.get();
    final results = query.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      data['_id'] = doc.id;
      return HospitalBlood.fromJson(data);
    }).toList();
    _logJson('Get All Hospital Blood', {'count': results.length});
    return results;
  }

  Stream<List<HospitalBlood>> streamAllHospitalBlood() {
    return _hospitalBloodCollection.snapshots().map((query) {
      final results = query.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['_id'] = doc.id;
        return HospitalBlood.fromJson(data);
      }).toList();
      _logJson('Stream All Hospital Blood', {'count': results.length});
      return results;
    });
  }

  Future<void> deleteHospitalBlood(String id) async {
    await _hospitalBloodCollection.doc(id).delete();
  }

  // Request Methods
  Future<void> saveRequest(Request request) async {
    final docRef = request.id != null
        ? _requestsCollection.doc(request.id)
        : _requestsCollection.doc();
    final json = request.toJson();
    _logJson('Save Request', json);
    await docRef.set(json);
  }

  Future<Request?> getRequest(String id) async {
    final doc = await _requestsCollection.doc(id).get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      data['_id'] = doc.id;
      _logJson('Get Request ($id)', data);
      return Request.fromJson(data);
    }
    return null;
  }

  Stream<Request?> streamRequest(String id) {
    return _requestsCollection.doc(id).snapshots().map((doc) {
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        data['_id'] = doc.id;
        _logJson('Stream Request ($id)', data);
        return Request.fromJson(data);
      }
      return null;
    });
  }

  Future<List<Request>> getAllRequests() async {
    final query = await _requestsCollection.get();
    final results = query.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      data['_id'] = doc.id;
      return Request.fromJson(data);
    }).toList();
    _logJson('Get All Requests', {'count': results.length});
    return results;
  }

  Stream<List<Request>> streamAllRequests() {
    return _requestsCollection.snapshots().map((query) {
      final results = query.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['_id'] = doc.id;
        return Request.fromJson(data);
      }).toList();
      _logJson('Stream All Requests', {'count': results.length});
      return results;
    });
  }

  Stream<List<Request>> streamRequestsByCriteria(
      String bloodType, String rhFactor) {
    return _requestsCollection
        .where('bloodType', isEqualTo: bloodType)
        .where('rhFactor', isEqualTo: rhFactor)
        .snapshots()
        .map((query) {
      final results = query.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['_id'] = doc.id;
        return Request.fromJson(data);
      }).toList();
      _logJson('Stream Requests By Criteria ($bloodType, $rhFactor)',
          {'count': results.length});
      return results;
    });
  }

  Future<void> deleteRequest(String id) async {
    await _requestsCollection.doc(id).delete();
  }

  void _logJson(String label, Map<String, dynamic>? data) {
    if (kDebugMode && data != null) {
      try {
        // Handle Firestore types that aren't JSON-serializable
        final sanitizedData = _sanitizeForJson(data);
        const encoder = JsonEncoder.withIndent('  ');
        final prettyJson = encoder.convert(sanitizedData);
        debugPrint(
            '--- [Firestore JSON: $label] ---\n$prettyJson\n-----------------------------');
      } catch (e) {
        debugPrint('Error logging Firestore JSON for $label: $e');
      }
    }
  }

  dynamic _sanitizeForJson(dynamic value) {
    if (value is Timestamp) {
      return value.toDate().toIso8601String();
    } else if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), _sanitizeForJson(v)));
    } else if (value is List) {
      return value.map(_sanitizeForJson).toList();
    } else if (value is DocumentReference) {
      return value.path;
    }
    return value;
  }
}
