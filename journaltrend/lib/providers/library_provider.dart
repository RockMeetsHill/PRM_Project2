import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/publication.dart';

class LibraryProvider with ChangeNotifier {
  List<Publication> _savedPublications = [];
  static const String _prefsKey = 'saved_publications';

  List<Publication> get savedPublications => _savedPublications;

  LibraryProvider() {
    _loadLibrary();
    try {
      FirebaseAuth.instance.authStateChanges().listen((user) {
        _loadLibrary();
      });
    } catch (e) {
      debugPrint('Firebase Auth not available: $e');
    }
  }

  Future<void> _loadLibrary() async {
    User? user;
    try {
      user = FirebaseAuth.instance.currentUser;
    } catch (_) {
      user = null;
    }

    if (user != null) {
      // Load from Firebase Realtime Database
      try {
        final snapshot = await FirebaseDatabase.instance.ref('users/${user.uid}/library').get();
        if (snapshot.exists && snapshot.value != null) {
          final data = snapshot.value as Map<dynamic, dynamic>;
          _savedPublications = data.values.map((item) {
            return Publication.fromMap(Map<String, dynamic>.from(item));
          }).toList();
        } else {
          _savedPublications = [];
        }
      } catch (e) {
        debugPrint('Error loading cloud library: $e');
        _savedPublications = [];
      }
    } else {
      // Fallback: Load from SharedPreferences
      try {
        final prefs = await SharedPreferences.getInstance();
        final String? publicationsJson = prefs.getString(_prefsKey);
        
        if (publicationsJson != null) {
          final List<dynamic> decoded = jsonDecode(publicationsJson);
          _savedPublications = decoded.map((item) => Publication.fromMap(item)).toList();
        } else {
          _savedPublications = [];
        }
      } catch (e) {
        debugPrint('Error loading local library: $e');
        _savedPublications = [];
      }
    }
    notifyListeners();
  }

  bool isSaved(String id) {
    return _savedPublications.any((pub) => pub.id == id);
  }

  Future<void> toggleSaved(Publication publication) async {
    final bool currentlySaved = isSaved(publication.id);
    
    if (currentlySaved) {
      _savedPublications.removeWhere((pub) => pub.id == publication.id);
    } else {
      _savedPublications.add(publication);
    }
    
    notifyListeners();
    
    User? user;
    try {
      user = FirebaseAuth.instance.currentUser;
    } catch (_) {
      user = null;
    }

    if (user != null) {
      // Save to Firebase Realtime Database
      try {
        final Map<String, dynamic> mappedData = {};
        for (var pub in _savedPublications) {
          final safeKey = pub.id.replaceAll(RegExp(r'[.#$\[\]]'), '_');
          mappedData[safeKey] = pub.toMap();
        }
        await FirebaseDatabase.instance.ref('users/${user.uid}/library').set(mappedData);
      } catch (e) {
        debugPrint('Error saving to cloud library: $e');
      }
    } else {
      // Fallback: Save to SharedPreferences
      try {
        final prefs = await SharedPreferences.getInstance();
        final List<Map<String, dynamic>> mappedList = _savedPublications.map((pub) => pub.toMap()).toList();
        final String jsonString = jsonEncode(mappedList);
        await prefs.setString(_prefsKey, jsonString);
      } catch (e) {
        debugPrint('Error saving local library: $e');
      }
    }
  }
}
