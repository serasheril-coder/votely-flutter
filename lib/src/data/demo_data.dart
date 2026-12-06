import '../models.dart';

const issueLabels = <String, String>{
  'campus': 'Campus life & facilities',
  'wellbeing': 'Student wellbeing',
  'sustainability': 'Sustainability',
};

final sampleElection = Election(
  id: 'student-council-2026',
  title: 'Student Council Election',
  organization: 'Northstar University',
  description: 'Choose the student voice for the year ahead.',
  closesAt: DateTime(2026, 12, 18, 17),
  candidates: const [
    Candidate(
      id: 'maya',
      name: 'Maya Chen',
      role: 'Candidate for President',
      tagline: 'A campus that works for everyone.',
      color: 0xFF7255D9,
      positions: {'campus': 5, 'wellbeing': 4, 'sustainability': 4},
      votes: 43,
    ),
    Candidate(
      id: 'leo',
      name: 'Leo Morgan',
      role: 'Candidate for President',
      tagline: 'Better spaces. Brighter ideas.',
      color: 0xFF328A83,
      positions: {'campus': 4, 'wellbeing': 3, 'sustainability': 5},
      votes: 36,
    ),
    Candidate(
      id: 'amira',
      name: 'Amira Patel',
      role: 'Candidate for President',
      tagline: 'Wellbeing belongs at the heart of campus.',
      color: 0xFFE28A53,
      positions: {'campus': 3, 'wellbeing': 5, 'sustainability': 3},
      votes: 28,
    ),
  ],
);

abstract class DemoVotelyRepositoryBase {
  Future<bool> signIn(String email, String password) async => true;
  Future<void> register(String name, String email, String password) async {}
  Future<void> signOut() async {}
  Future<String?> currentName() async => null;
  Future<void> castVote(String electionId, String candidateId) async {}
  Future<Election> loadElection() async => sampleElection;
}
