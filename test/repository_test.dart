import 'package:flutter_test/flutter_test.dart';
import 'package:votely/src/data/demo_data.dart';
import 'package:votely/src/data/votely_repository.dart';

void main() {
  group('DemoVotelyRepository', () {
    test('loads the sample election and its candidates', () async {
      final repository = DemoVotelyRepository();
      final election = await repository.loadElection();

      expect(election.id, sampleElection.id);
      expect(election.candidates, hasLength(3));
    });

    test('records one ballot per election in sample mode', () async {
      final repository = DemoVotelyRepository();

      await repository.castVote(
          sampleElection.id, sampleElection.candidates.first.id);
      expect((await repository.loadElection()).hasVoted, isTrue);
      await expectLater(
        repository.castVote(
            sampleElection.id, sampleElection.candidates.last.id),
        throwsA(isA<StateError>()),
      );
    });
  });
}
