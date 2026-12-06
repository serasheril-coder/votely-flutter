import { initializeApp } from 'firebase-admin/app';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';

initializeApp();
const db = getFirestore();

/** Records one ballot per authenticated user, atomically with the public tally. */
export const castVote = onCall(async (request) => {
  if (!request.auth) throw new HttpsError('unauthenticated', 'Sign in before voting.');
  const electionId = request.data?.electionId;
  const candidateId = request.data?.candidateId;
  if (typeof electionId !== 'string' || typeof candidateId !== 'string' || !electionId || !candidateId) {
    throw new HttpsError('invalid-argument', 'Choose a valid election and candidate.');
  }

  const electionRef = db.collection('elections').doc(electionId);
  const candidateRef = electionRef.collection('candidates').doc(candidateId);
  const ballotRef = electionRef.collection('votes').doc(request.auth.uid);

  await db.runTransaction(async (transaction) => {
    const [election, candidate, existingBallot] = await Promise.all([
      transaction.get(electionRef), transaction.get(candidateRef), transaction.get(ballotRef),
    ]);
    if (!election.exists || !candidate.exists) throw new HttpsError('not-found', 'This election or candidate no longer exists.');
    if (existingBallot.exists) throw new HttpsError('already-exists', 'You have already voted in this election.');
    const data = election.data()!;
    if (data.status !== 'open') throw new HttpsError('failed-precondition', 'This election is not open for voting.');
    const closesAt = data.closesAt?.toDate?.() as Date | undefined;
    if (closesAt && closesAt.getTime() <= Date.now()) throw new HttpsError('failed-precondition', 'Voting has closed.');

    transaction.create(ballotRef, {
      candidateId,
      createdAt: FieldValue.serverTimestamp(),
    });
    transaction.update(candidateRef, { votes: FieldValue.increment(1) });
  });
  return { ok: true };
});

/** Exposes only whether the signed-in user has a ballot, never its contents. */
export const getBallotStatus = onCall(async (request) => {
  if (!request.auth) throw new HttpsError('unauthenticated', 'Sign in to check your ballot.');
  const electionId = request.data?.electionId;
  if (typeof electionId !== 'string' || !electionId) {
    throw new HttpsError('invalid-argument', 'Choose a valid election.');
  }
  const ballot = await db
    .collection('elections')
    .doc(electionId)
    .collection('votes')
    .doc(request.auth.uid)
    .get();
  return { hasVoted: ballot.exists };
});
