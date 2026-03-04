import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../models/user.model.dart';

class UserController extends ChangeNotifier{
   UserModel? _userModel;
   UserModel? get user => _userModel;
   final FirebaseAuth auth = FirebaseAuth.instance;
   UserCredential? userCredential;
   bool _isLoading = false;
   bool get isLoading => _isLoading;
   String? _uid;


   Future<bool> createUser({required String email, required String password}) async{
     try{
    userCredential =  await auth.createUserWithEmailAndPassword(email: email, password: password);
    _uid = auth.currentUser?.uid;
    if(_uid == null){
      return false;
    }

    return true;
     }
     catch(e)
     {
       print("Auth Error $e");
       return false;
     }
   }

   Future<UserModel?> createUserDoc(UserModel user) async {
     try {
       _isLoading = true;
       notifyListeners();

       // Get current user UID
       _uid = auth.currentUser?.uid;
       print("User id: $_uid");

       if (_uid == null) {
         throw Exception("User not logged in");
       }

       // Save user data using UID as document ID
       await FirebaseFirestore.instance
           .collection("User")
           .doc(_uid)
           .set(user.toJson());

       // Update local state
       _userModel = user;
       notifyListeners();

       return user;
     } catch (e) {
       print("Firestore Error: $e");
       return null;
     } finally {
       _isLoading = false;
       notifyListeners();
     }
   }

}