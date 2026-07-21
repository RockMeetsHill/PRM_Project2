import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _user;
  String? _phoneNumber;
  String _role = 'user';
  bool _isLoading = false;
  String? _error;

  AuthProvider() {
    _user = _auth.currentUser;
    if (_user != null) {
      _fetchUserProfile(_user!.uid);
    }

    _auth.authStateChanges().listen((User? user) {
      _user = user;
      if (user != null) {
        _fetchUserProfile(user.uid);
      } else {
        _phoneNumber = null;
      }
      notifyListeners();
    });
  }

  User? get user => _user;
  String? get phoneNumber => _phoneNumber;
  String get role => _role;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  Future<void> _fetchUserProfile(String uid) async {
    try {
      final snapshot = await FirebaseDatabase.instance.ref('users/$uid/profile').get();
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        _phoneNumber = data['phone']?.toString();
        _role = data['role']?.toString() ?? 'user';
        
        if (!data.containsKey('email') || !data.containsKey('userName') || !data.containsKey('role')) {
          if (_user != null) {
            await FirebaseDatabase.instance.ref('users/$uid/profile').update({
              'email': _user!.email ?? '',
              'userName': _user!.displayName ?? '',
              'role': _role,
            });
          }
        }
        
        notifyListeners();
      } else {
        if (_user != null) {
          await FirebaseDatabase.instance.ref('users/$uid/profile').set({
            'email': _user!.email ?? '',
            'userName': _user!.displayName ?? '',
            'phone': '',
            'role': 'user',
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching profile: $e");
    }
  }

  Future<bool> updateProfile(String name, String phone) async {
    if (_user == null) return false;
    _setLoading(true);
    try {
      await _user!.updateDisplayName(name);
      await FirebaseDatabase.instance.ref('users/${_user!.uid}/profile').update({
        'phone': phone,
        'userName': name,
        'email': _user!.email ?? '',
      });
      _phoneNumber = phone;
      await _user!.reload();
      _user = _auth.currentUser;
      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> reauthenticate(String password) async {
    if (_user == null || _user!.email == null) return false;
    try {
      AuthCredential credential = EmailAuthProvider.credential(email: _user!.email!, password: password);
      await _user!.reauthenticateWithCredential(credential);
      return true;
    } catch (e) {
      _error = 'Incorrect current password.';
      return false;
    }
  }


  Future<bool> updateUserPassword(String currentPassword, String newPassword) async {
    if (_user == null) return false;
    _setLoading(true);
    try {
      bool reauthSuccess = await reauthenticate(currentPassword);
      if (!reauthSuccess) return false;

      await _user!.updatePassword(newPassword);
      _error = null;
      return true;
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'Failed to update password.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      _error = null;
      return true;
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'Authentication failed';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signUp(String email, String password) async {
    _setLoading(true);
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      if (userCredential.user != null) {
        await FirebaseDatabase.instance.ref('users/${userCredential.user!.uid}/profile').set({
          'email': email,
          'userName': '',
          'phone': '',
          'role': 'user',
        });
      }
      _error = null;
      return true;
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'Registration failed';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
