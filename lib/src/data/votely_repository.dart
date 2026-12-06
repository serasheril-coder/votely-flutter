import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models.dart';
import 'demo_data.dart';

abstract class VotelyRepository {
  Future<bool> signIn(String email, String password);
  Future<void> register(String name, String email, String password);
  Future<void> signOut();
  Future<String?> currentName();
  Future<void> castVote(String electionId, String candidateId);
  Future<bool> hasVoted(String electionId);
  Future<Election> loadElection();
}

class DemoVotelyRepository extends DemoVotelyRepositoryBase
    implements VotelyRepository {
  String? _name;
  String? _votedElection;
  @override
  Future<bool> signIn(String email, String password) async {
    _name = email.split('@').first;
    return true;
  }

  @override
  Future<void> register(String name, String email, String password) async {
    _name = name;
  }

  @override
  Future<void> signOut() async {
    _name = null;
  }

  @override
  Future<String?> currentName() async => _name;
  @override
  Future<Election> loadElection() async => Election(
        id: sampleElection.id,
        title: sampleElection.title,
        organization: sampleElection.organization,
        description: sampleElection.description,
        closesAt: sampleElection.closesAt,
        candidates: sampleElection.candidates,
        hasVoted: _votedElection == sampleElection.id,
      );
  @override
  Future<void> castVote(String electionId, String candidateId) async {
    if (_votedElection == electionId) {
      throw StateError('You have already voted in this election.');
    }
    _votedElection = electionId;
  }

  @override
  Future<bool> hasVoted(String electionId) async =>
      _votedElection == electionId;
}

class FirebaseVotelyRepository implements VotelyRepository {
  FirebaseVotelyRepository(this._auth, this._db);
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  @override
  Future<bool> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return true;
  }

  @override
  Future<void> register(String name, String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await credential.user?.updateDisplayName(name.trim());
    if (credential.user != null) {
      await _db.collection('users').doc(credential.user!.uid).set({
        'name': name.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
  @override
  Future<String?> currentName() async =>
      _auth.currentUser?.displayName ??
      _auth.currentUser?.email?.split('@').first;
  @override
  Future<void> castVote(String electionId, String candidateId) async {
    final result = await FirebaseFunctions.instance
        .httpsCallable('castVote')
        .call({'electionId': electionId, 'candidateId': candidateId});
    if (result.data is Map && result.data['ok'] != true) {
      throw StateError('Your vote could not be recorded.');
    }
  }

  @override
  Future<bool> hasVoted(String electionId) async {
    final result = await FirebaseFunctions.instance
        .httpsCallable('getBallotStatus')
        .call({'electionId': electionId});
    return result.data is Map && result.data['hasVoted'] == true;
  }

  @override
  Future<Election> loadElection() async {
    final snapshot =
        await _db.collection('elections').doc(sampleElection.id).get();
    if (!snapshot.exists || snapshot.data() == null) return sampleElection;
    final data = snapshot.data()!;
    final candidatesSnapshot = await _db
        .collection('elections')
        .doc(sampleElection.id)
        .collection('candidates')
        .get();
    final candidates = candidatesSnapshot.docs.map((doc) {
      final item = doc.data();
      return Candidate(
        id: doc.id,
        name: item['name'] as String? ?? 'Candidate',
        role: item['role'] as String? ?? 'Candidate',
        tagline: item['tagline'] as String? ?? '',
        color: item['color'] as int? ?? 0xFF7255D9,
        positions: Map<String, int>.from(item['positions'] as Map? ?? const {}),
        votes: item['votes'] as int? ?? 0,
      );
    }).toList();
    final hasVoted = await this.hasVoted(sampleElection.id);
    return Election(
      id: sampleElection.id,
      title: data['title'] as String? ?? sampleElection.title,
      organization:
          data['organization'] as String? ?? sampleElection.organization,
      description: data['description'] as String? ?? sampleElection.description,
      closesAt:
          (data['closesAt'] as Timestamp?)?.toDate() ?? sampleElection.closesAt,
      candidates: candidates.isEmpty ? sampleElection.candidates : candidates,
      hasVoted: hasVoted,
    );
  }
}
