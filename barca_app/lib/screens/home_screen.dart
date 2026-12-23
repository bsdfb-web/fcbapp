import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/match_model.dart';
import '../services/api_service.dart';
import 'package:barca_app/screens/login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _showLaLiga = true;
  final ApiService _apiService = ApiService();
  MatchModel? _liveMatch;
  bool _isLoadingMatch = true;
  String? _errorMessage;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _loadLiveMatch();
    _refreshTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      _loadLiveMatch();
    });
  }

  Future<void> _loadLiveMatch() async {
    try {
      final match = await _apiService.fetchLiveMatch();
      if (!mounted) return;
      setState(() {
        _liveMatch = match;
        _errorMessage = null;
        _isLoadingMatch = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoadingMatch = false;
      });
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  Future<void> _orderItem(String itemName, double price) async {
    final user = FirebaseAuth.instance.currentUser;
    try {
      await FirebaseFirestore.instance.collection('orders').add({
        'userEmail': user?.email ?? 'guest',
        'item': itemName,
        'price': price,
        'isTicket': false,
        'createdAt': Timestamp.now(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"$itemName" booked successfully and saved to Firestore!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error while saving: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showTicketBookingSheet(String matchName) {
    String selectedTier = 'Standard';
    double unitPrice = 120.0;
    int quantity = 1;

    final tiers = [
      {'name': 'Standard', 'price': 120.0, 'gate': 'Gate 4'},
      {'name': 'Premium', 'price': 180.0, 'gate': 'Gate 2'},
      {'name': 'VIP', 'price': 250.0, 'gate': 'Royal Gate 1'},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final totalPrice = unitPrice * quantity;
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Book: $matchName',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF004D98),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Select seat tier:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: tiers.map((tier) {
                      final isSelected = selectedTier == tier['name'];
                      return Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setModalState(() {
                              selectedTier = tier['name'] as String;
                              unitPrice = tier['price'] as double;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF004D98)
                                  : Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFEDBB00)
                                    : Colors.grey[300]!,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  tier['name'] as String,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '\$${(tier['price'] as double).toInt()}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? const Color(0xFFEDBB00)
                                        : const Color(0xFFA50044),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Number of tickets:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: quantity > 1
                                ? () => setModalState(() => quantity--)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                            color: const Color(0xFFA50044),
                          ),
                          Text(
                            '$quantity',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: quantity < 6
                                ? () => setModalState(() => quantity++)
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                            color: const Color(0xFF004D98),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total price:',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '\$${totalPrice.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFA50044),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.confirmation_number),
                    label: const Text(
                      'Confirm Booking & Issue Ticket',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFA50044),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      final random = Random();
                      final bookingCode = 'FCB-${1000 + random.nextInt(9000)}';
                      final rowLetter = ['A', 'B', 'C', 'D'][random.nextInt(4)];
                      final seatNum = '$rowLetter-${1 + random.nextInt(40)}';
                      final gate = tiers
                          .firstWhere((t) => t['name'] == selectedTier)['gate'];
                      final user = FirebaseAuth.instance.currentUser;

                      Navigator.pop(ctx);

                      try {
                        final ticketData = {
                          'userEmail': user?.email ?? 'guest',
                          'item': '$matchName ($selectedTier x$quantity)',
                          'matchName': matchName,
                          'tier': selectedTier,
                          'quantity': quantity,
                          'price': totalPrice,
                          'bookingCode': bookingCode,
                          'seat': seatNum,
                          'gate': gate,
                          'isTicket': true,
                          'createdAt': Timestamp.now(),
                        };

                        await FirebaseFirestore.instance
                            .collection('orders')
                            .add(ticketData);

                        if (!mounted) return;
                        _showDigitalTicketDialog(ticketData);
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error while booking: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showDigitalTicketDialog(Map<String, dynamic> ticket) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [Color(0xFF004D98), Color(0xFFA50044)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 15,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'FC BARCELONA',
                          style: TextStyle(
                            color: Color(0xFFEDBB00),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        Icon(Icons.shield, color: Color(0xFFEDBB00), size: 28),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      ticket['matchName'] ?? ticket['item'] ?? 'Barcelona Match',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _ticketInfoColumn('Tier', ticket['tier'] ?? '-'),
                        _ticketInfoColumn('Seat', ticket['seat'] ?? '-'),
                        _ticketInfoColumn(
                          'Qty',
                          '${ticket['quantity'] ?? 1}',
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _ticketInfoColumn('Gate', ticket['gate'] ?? '-'),
                        _ticketInfoColumn(
                          'Amount',
                          '\$${ticket['price'] ?? 0}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                children: List.generate(
                  24,
                      (index) => Expanded(
                    child: Container(
                      height: 2,
                      color: index.isEven
                          ? Colors.white54
                          : Colors.transparent,
                    ),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.qr_code_2, size: 95, color: Colors.black87),
                    Text(
                      ticket['bookingCode'] ?? 'FCB-0000',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        letterSpacing: 2,
                        color: Color(0xFF004D98),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ticket['userEmail'] ?? '',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text(
                        'Close Ticket',
                        style: TextStyle(
                          color: Color(0xFFA50044),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ticketInfoColumn(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  List<Widget> get _pages => [
    _buildLiveMatchTab(),
    _buildStandingsAndStatsTab(),
    _buildShopTab(),
    _buildTacticalAnalysisTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FC Barcelona Hub',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF004D98),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh now',
            onPressed: _loadLiveMatch,
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Color(0xFFEDBB00)),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF004D98),
        selectedItemColor: const Color(0xFFEDBB00),
        unselectedItemColor: Colors.white70,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.live_tv), label: 'Live'),
          BottomNavigationBarItem(
              icon: Icon(Icons.leaderboard), label: 'Standings'),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag), label: 'Store'),
          BottomNavigationBarItem(
              icon: Icon(Icons.analytics), label: 'Analysis'),
        ],
      ),
    );
  }

  Widget _buildLiveMatchTab() {
    if (_isLoadingMatch) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFA50044)),
      );
    }

    if (_errorMessage != null || _liveMatch == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'Failed to load data:\n${_errorMessage ?? "No data available"}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red, fontSize: 16),
          ),
        ),
      );
    }

    final match = _liveMatch!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xFFA50044),
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  match.minute >= 90
                      ? 'Last Match (FT) • Min ${match.minute}\''
                      : 'Live Now • Min ${match.minute}\'',
                  style: const TextStyle(
                    color: Color(0xFFEDBB00),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Icon(Icons.shield, color: Colors.white, size: 40),
                        const SizedBox(height: 6),
                        Text(
                          match.homeTeam,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${match.homeScore} - ${match.awayScore}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Column(
                      children: [
                        const Icon(Icons.shield_outlined,
                            color: Colors.white70, size: 40),
                        const SizedBox(height: 6),
                        Text(
                          match.awayTeam,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Match Statistics',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF004D98),
          ),
        ),
        const SizedBox(height: 8),
        _buildStatRow('Possession',
            '${match.possessionHome}% - ${match.possessionAway}%'),
        _buildStatRow('Goals', '${match.homeScore} - ${match.awayScore}'),
        _buildStatRow('Yellow Cards',
            '${match.yellowCardsHome} - ${match.yellowCardsAway}'),
        _buildStatRow(
            'Red Cards', '${match.redCardsHome} - ${match.redCardsAway}'),
        _buildStatRow('Penalties',
            '${match.penaltiesHome} - ${match.penaltiesAway}'),
      ],
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Color(0xFFA50044),
          ),
        ),
      ),
    );
  }

  Widget _buildStandingsAndStatsTab() {
    final laLigaStandings = [
      {'pos': 1, 'team': 'FC Barcelona', 'p': 18, 'w': 14, 'd': 2, 'l': 2, 'pts': 44, 'isBarca': true},
      {'pos': 2, 'team': 'Real Madrid', 'p': 18, 'w': 12, 'd': 4, 'l': 2, 'pts': 40, 'isBarca': false},
      {'pos': 3, 'team': 'Atletico Madrid', 'p': 18, 'w': 11, 'd': 5, 'l': 2, 'pts': 38, 'isBarca': false},
      {'pos': 4, 'team': 'Athletic Club', 'p': 18, 'w': 9, 'd': 6, 'l': 3, 'pts': 33, 'isBarca': false},
      {'pos': 5, 'team': 'Villarreal', 'p': 18, 'w': 8, 'd': 6, 'l': 4, 'pts': 30, 'isBarca': false},
    ];

    final uclStandings = [
      {'pos': 1, 'team': 'Liverpool', 'p': 6, 'w': 6, 'd': 0, 'l': 0, 'pts': 18, 'isBarca': false},
      {'pos': 2, 'team': 'FC Barcelona', 'p': 6, 'w': 5, 'd': 0, 'l': 1, 'pts': 15, 'isBarca': true},
      {'pos': 3, 'team': 'Arsenal', 'p': 6, 'w': 4, 'd': 1, 'l': 1, 'pts': 13, 'isBarca': false},
      {'pos': 4, 'team': 'Inter Milan', 'p': 6, 'w': 4, 'd': 1, 'l': 1, 'pts': 13, 'isBarca': false},
      {'pos': 5, 'team': 'Bayer Leverkusen', 'p': 6, 'w': 4, 'd': 1, 'l': 1, 'pts': 13, 'isBarca': false},
    ];

    final standings = _showLaLiga ? laLigaStandings : uclStandings;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            _buildMiniStatBox('Goals Scored', '50', Icons.sports_soccer,
                const Color(0xFF004D98)),
            const SizedBox(width: 8),
            _buildMiniStatBox('Goals Conceded', '19', Icons.shield,
                const Color(0xFFA50044)),
            const SizedBox(width: 8),
            _buildMiniStatBox('Win Rate', '78%', Icons.trending_up,
                const Color(0xFFEDBB00)),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _showLaLiga = true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: _showLaLiga
                          ? const Color(0xFF004D98)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'La Liga',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _showLaLiga ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _showLaLiga = false),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: !_showLaLiga
                          ? const Color(0xFFA50044)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Champions League',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: !_showLaLiga ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 3,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Container(
                color: const Color(0xFF004D98),
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: const Row(
                  children: [
                    SizedBox(
                        width: 28,
                        child: Text('#',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold))),
                    Expanded(
                        flex: 3,
                        child: Text('Team',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold))),
                    Expanded(
                        child: Text('P',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white70, fontSize: 12))),
                    Expanded(
                        child: Text('W',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white70, fontSize: 12))),
                    Expanded(
                        child: Text('D',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white70, fontSize: 12))),
                    Expanded(
                        child: Text('L',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Colors.white70, fontSize: 12))),
                    SizedBox(
                        width: 36,
                        child: Text('Pts',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: Color(0xFFEDBB00),
                                fontWeight: FontWeight.bold,
                                fontSize: 12))),
                  ],
                ),
              ),
              ...standings.map((row) {
                final isBarca = row['isBarca'] as bool;
                return Container(
                  color: isBarca
                      ? const Color(0xFF004D98).withOpacity(0.12)
                      : Colors.white,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 28,
                        child: Text(
                          '${row['pos']}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isBarca
                                ? const Color(0xFFA50044)
                                : Colors.black87,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Row(
                          children: [
                            if (isBarca) ...[
                              const Icon(Icons.shield,
                                  size: 16, color: Color(0xFFA50044)),
                              const SizedBox(width: 4),
                            ],
                            Flexible(
                              child: Text(
                                row['team'] as String,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: isBarca
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isBarca
                                      ? const Color(0xFF004D98)
                                      : Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                          child: Text('${row['p']}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 13))),
                      Expanded(
                          child: Text('${row['w']}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 13))),
                      Expanded(
                          child: Text('${row['d']}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 13))),
                      Expanded(
                          child: Text('${row['l']}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 13))),
                      SizedBox(
                        width: 36,
                        child: Text(
                          '${row['pts']}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: isBarca
                                ? const Color(0xFFA50044)
                                : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMiniStatBox(
      String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          child: Column(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShopTab() {
    final items = [
      {
        'name': 'Home Jersey 2026',
        'price': 95.0,
        'image': 'assets/images/home.jpg',
        'isTicket': false,
        'icon': Icons.checkroom,
      },
      {
        'name': 'Away Jersey 2026',
        'price': 95.0,
        'image': 'assets/images/away.jpg',
        'isTicket': false,
        'icon': Icons.checkroom,
      },
      {
        'name': 'El Clasico Match Ticket',
        'price': 120.0,
        'image': 'assets/images/clasico.jpg',
        'isTicket': true,
        'icon': Icons.confirmation_number,
      },
      {
        'name': 'Camp Nou Stadium Tour',
        'price': 120.0,
        'image': 'assets/images/ca.jpg',
        'isTicket': true,
        'icon': Icons.stadium,
      },
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...items.map((item) {
          final imagePath = item['image'] as String?;
          final isTicket = item['isTicket'] == true;
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (imagePath != null)
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => Dialog(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Image.asset(imagePath,
                                    fit: BoxFit.contain),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Close'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    child: SizedBox(
                      height: 200,
                      child: Image.asset(imagePath, fit: BoxFit.cover),
                    ),
                  ),
                ListTile(
                  leading: imagePath == null
                      ? Icon(item['icon'] as IconData,
                      color: const Color(0xFFA50044), size: 36)
                      : null,
                  title: Text(item['name'] as String,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    isTicket
                        ? 'Starting from \$120 • Tap image to preview'
                        : '\$${item['price']} • Tap image to preview',
                  ),
                  trailing: ElevatedButton(
                    onPressed: () {
                      if (isTicket) {
                        _showTicketBookingSheet(item['name'] as String);
                      } else {
                        _orderItem(
                            item['name'] as String, item['price'] as double);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isTicket
                          ? const Color(0xFFA50044)
                          : const Color(0xFF004D98),
                      foregroundColor: Colors.white,
                    ),
                    child: Text(isTicket ? 'Book Now' : 'Order / Buy'),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 20),
        const Text(
          'My Saved Orders (Firestore)',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF004D98),
          ),
        ),
        const SizedBox(height: 8),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('orders')
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No saved orders yet.'),
                ),
              );
            }
            return Column(
              children: snapshot.data!.docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final isTicket = data['isTicket'] == true;
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: Icon(
                      isTicket
                          ? Icons.confirmation_number
                          : Icons.shopping_cart_checkout,
                      color: const Color(0xFFA50044),
                    ),
                    title: Text(data['item'] ?? ''),
                    subtitle: Text(
                      isTicket
                          ? '\$${data['price'] ?? 0} • ${data['bookingCode'] ?? ''} • Seat ${data['seat'] ?? ''}'
                          : '\$${data['price'] ?? 0} • ${data['userEmail'] ?? ''}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isTicket)
                          IconButton(
                            icon: const Icon(Icons.qr_code,
                                color: Color(0xFF004D98)),
                            tooltip: 'View Ticket',
                            onPressed: () => _showDigitalTicketDialog(data),
                          ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => doc.reference.delete(),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTacticalAnalysisTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Tactical Formation (4-2-3-1)',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF004D98),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          height: 360,
          decoration: BoxDecoration(
            color: const Color(0xFF2E7D32),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              Center(
                child: Container(
                  height: 2,
                  color: Colors.white54,
                ),
              ),
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white54, width: 2),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  width: 150,
                  height: 55,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white54, width: 2),
                  ),
                ),
              ),
              Padding(
                padding:
                const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [_buildPitchPlayer('9', 'Lewandowski')],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildPitchPlayer('11', 'Raphinha'),
                        _buildPitchPlayer('20', 'Olmo'),
                        _buildPitchPlayer('19', 'Yamal'),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildPitchPlayer('8', 'Pedri'),
                        _buildPitchPlayer('17', 'Casadó'),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildPitchPlayer('3', 'Balde'),
                        _buildPitchPlayer('5', 'Iñigo'),
                        _buildPitchPlayer('2', 'Cubarsí'),
                        _buildPitchPlayer('23', 'Koundé'),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildPitchPlayer('25', 'Szczęsny', isGk: true),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Match Stars (MVP Rating)',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF004D98),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _buildRatingCard('Lamine Yamal', '9.1', '19'),
            const SizedBox(width: 8),
            _buildRatingCard('Raphinha', '8.7', '11'),
            const SizedBox(width: 8),
            _buildRatingCard('Pedri', '8.4', '8'),
          ],
        ),
        const SizedBox(height: 22),
        const Text(
          'Tactical Performance Metrics',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF004D98),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                _buildTacticalMetric(
                    'High Press Success', '84%', 0.84, const Color(0xFFA50044)),
                const SizedBox(height: 12),
                _buildTacticalMetric(
                    'Short Pass Accuracy', '91%', 0.91, const Color(0xFF004D98)),
                const SizedBox(height: 12),
                _buildTacticalMetric(
                    'Expected Goals (xG)', '2.85', 0.78, Colors.green),
                const SizedBox(height: 12),
                _buildTacticalMetric('Final-Third Possession', '67%', 0.67,
                    const Color(0xFFEDBB00)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Technical Reading of the Match',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF004D98),
          ),
        ),
        const SizedBox(height: 10),
        const Card(
          color: Color(0xFFE8F5E9),
          child: ListTile(
            leading: Icon(Icons.thumb_up, color: Colors.green),
            title: Text(
              'Strengths',
              style:
              TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
            ),
            subtitle: Text(
              '• Effective high press in the opponent half.\n• Clear superiority on the wings via Lamine Yamal and Raphinha.\n• Fast ball recovery and attacking transitions.',
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Card(
          color: Color(0xFFFFEBEE),
          child: ListTile(
            leading: Icon(Icons.warning, color: Colors.red),
            title: Text(
              'Weaknesses',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
            ),
            subtitle: Text(
              '• Spaces left behind the high defensive line during counters.\n• Over-reliance on the offside trap.\n• Slow defensive coverage on set pieces.',
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          color: const Color(0xFF004D98),
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: const ListTile(
            leading: Icon(Icons.lightbulb, color: Color(0xFFEDBB00), size: 32),
            title: Text(
              'Coach Recommendation for Next Match',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFFEDBB00),
              ),
            ),
            subtitle: Text(
              'Secure the midfield depth by dropping one pivot when fullbacks push up, while exploiting fast through-balls behind the opponent defense.',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPitchPlayer(String number, String name, {bool isGk = false}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 15,
          backgroundColor:
          isGk ? const Color(0xFFEDBB00) : const Color(0xFF004D98),
          child: Text(
            number,
            style: TextStyle(
              color: isGk ? Colors.black : Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            name,
            style: const TextStyle(color: Colors.white, fontSize: 9),
          ),
        ),
      ],
    );
  }

  Widget _buildRatingCard(String name, String rating, String number) {
    return Expanded(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFF004D98),
                child: Text(
                  number,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              const SizedBox(height: 6),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDBB00),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  rating,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTacticalMetric(
      String title,
      String valueText,
      double progress,
      Color color,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title,
                style:
                const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            Text(
              valueText,
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: color, fontSize: 14),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}