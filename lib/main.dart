import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/data/votely_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  VotelyRepository? repository;
  const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  const appId = String.fromEnvironment('FIREBASE_APP_ID');
  const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  const senderId = String.fromEnvironment('FIREBASE_SENDER_ID');
  if ([projectId, appId, apiKey, senderId].every((value) => value.isNotEmpty)) {
    try {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: apiKey,
          appId: appId,
          messagingSenderId: senderId,
          projectId: projectId,
        ),
      );
      repository = FirebaseVotelyRepository(
        FirebaseAuth.instance,
        FirebaseFirestore.instance,
      );
    } catch (error) {
      debugPrint('Firebase unavailable; opening sample mode: $error');
    }
  }
  runApp(VotelyApp(repository: repository ?? DemoVotelyRepository()));
}
