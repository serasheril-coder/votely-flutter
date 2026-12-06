class Candidate {
  const Candidate({
    required this.id,
    required this.name,
    required this.role,
    required this.tagline,
    required this.color,
    required this.positions,
    this.votes = 0,
  });
  final String id;
  final String name;
  final String role;
  final String tagline;
  final int color;
  final Map<String, int> positions;
  final int votes;
}

class Election {
  const Election({
    required this.id,
    required this.title,
    required this.organization,
    required this.description,
    required this.closesAt,
    required this.candidates,
    this.hasVoted = false,
  });
  final String id;
  final String title;
  final String organization;
  final String description;
  final DateTime closesAt;
  final List<Candidate> candidates;
  final bool hasVoted;
  int get totalVotes =>
      candidates.fold(0, (sum, candidate) => sum + candidate.votes);
}
