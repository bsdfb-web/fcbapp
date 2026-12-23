class MatchModel {
  final String homeTeam;
  final String awayTeam;
  final int homeScore;
  final int awayScore;
  final int minute;
  final int possessionHome;
  final int possessionAway;
  final int yellowCardsHome;
  final int yellowCardsAway;
  final int redCardsHome;
  final int redCardsAway;
  final int penaltiesHome;
  final int penaltiesAway;

  MatchModel({
    required this.homeTeam,
    required this.awayTeam,
    required this.homeScore,
    required this.awayScore,
    required this.minute,
    required this.possessionHome,
    required this.possessionAway,
    required this.yellowCardsHome,
    required this.yellowCardsAway,
    required this.redCardsHome,
    required this.redCardsAway,
    required this.penaltiesHome,
    required this.penaltiesAway,
  });


  factory MatchModel.fromJson(Map<String, dynamic> json) {
    final teams = json['teams'] ?? {};
    final goals = json['goals'] ?? {};
    final status = json['fixture']?['status'] ?? {};

    return MatchModel(
      homeTeam: teams['home']?['name'] ?? 'FC Barcelona',
      awayTeam: teams['away']?['name'] ?? 'Opponent',
      homeScore: goals['home'] ?? 0,
      awayScore: goals['away'] ?? 0,
      minute: status['elapsed'] ?? 0,
      possessionHome: 64,
      possessionAway: 36,
      yellowCardsHome: 2,
      yellowCardsAway: 3,
      redCardsHome: 0,
      redCardsAway: 0,
      penaltiesHome: 1,
      penaltiesAway: 0,
    );
  }
}