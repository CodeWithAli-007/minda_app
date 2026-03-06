import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import '../../utils/toast_helper.dart';

/// Pairs of (term, definition) for memory match. 8 pairs.
const List<({String term, String definition})> _pairs = [
  (term: 'Annotation', definition: 'A note or comment added to a document'),
  (term: 'Bibliography', definition: 'A list of sources used in research'),
  (term: 'Citation', definition: 'A reference to a published source'),
  (term: 'Abstract', definition: 'A short summary of a longer work'),
  (term: 'Hypothesis', definition: 'A proposed explanation to be tested'),
  (term: 'Methodology', definition: 'The system of methods used in a study'),
  (term: 'Paraphrase', definition: 'Restate in your own words'),
  (term: 'Plagiarism', definition: 'Using others\' work without credit'),
];

class MemoryMatchScreen extends StatefulWidget {
  const MemoryMatchScreen({super.key});

  @override
  State<MemoryMatchScreen> createState() => _MemoryMatchScreenState();
}

class _MemoryMatchScreenState extends State<MemoryMatchScreen> {
  final Random _rng = Random();

  /// Which pair index is shown at each slot (shuffled).
  List<int> _termSlots = [];
  List<int> _defSlots = [];
  List<bool> _termMatched = [];
  List<bool> _defMatched = [];
  int? _selectedTermIndex;
  int? _selectedDefIndex;
  int _moves = 0;
  int _elapsedSeconds = 0;
  Timer? _timer;
  bool _gameOver = false;
  bool _lockTaps = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _initGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_gameOver) return;
      setState(() => _elapsedSeconds++);
    });
  }

  String _formatTime() {
    final m = _elapsedSeconds ~/ 60;
    final s = _elapsedSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _initGame() {
    final termOrder = List<int>.generate(8, (i) => i)..shuffle(_rng);
    final defOrder = List<int>.generate(8, (i) => i)..shuffle(_rng);
    setState(() {
      _termSlots = termOrder;
      _defSlots = defOrder;
      _termMatched = List.filled(8, false);
      _defMatched = List.filled(8, false);
      _selectedTermIndex = null;
      _selectedDefIndex = null;
      _moves = 0;
      _gameOver = false;
      _lockTaps = false;
    });
  }

  void _onTermTap(int index) {
    if (_lockTaps || _gameOver || _termMatched[index]) return;
    setState(() {
      if (_selectedTermIndex == index) {
        _selectedTermIndex = null;
        return;
      }
      _selectedTermIndex = index;
      if (_selectedDefIndex != null) _checkMatch();
    });
  }

  void _onDefTap(int index) {
    if (_lockTaps || _gameOver || _defMatched[index]) return;
    setState(() {
      if (_selectedDefIndex == index) {
        _selectedDefIndex = null;
        return;
      }
      _selectedDefIndex = index;
      if (_selectedTermIndex != null) _checkMatch();
    });
  }

  void _checkMatch() {
    final ti = _selectedTermIndex!;
    final di = _selectedDefIndex!;
    final match = _termSlots[ti] == _defSlots[di];

    _moves++;

    if (match) {
      _termMatched[ti] = true;
      _defMatched[di] = true;
      _selectedTermIndex = null;
      _selectedDefIndex = null;
      if (_termMatched.every((m) => m)) {
        _gameOver = true;
        _timer?.cancel();
        ToastHelper.showSuccess('You won!');
      }
    } else {
      _lockTaps = true;
      _selectedTermIndex = null;
      _selectedDefIndex = null;
      Future.delayed(const Duration(milliseconds: 700), () {
        if (!mounted) return;
        setState(() {
          _lockTaps = false;
          // Visual reset is done by clearing selection; cards stay showing
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = AppColors.primaryOf(context);

    if (_gameOver) {
      return _buildGameOver(context, isDark, primary);
    }

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1a1a1a) : const Color(0xFFf8f9fa),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, isDark, primary),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 12),
                    // Concepts section
                    _buildSectionLabel(context, 'Concepts', isDark),
                    const SizedBox(height: 8),
                    _buildConceptCards(isDark, primary),
                    const SizedBox(height: 24),
                    // Definitions section
                    _buildSectionLabel(context, 'Definitions', isDark),
                    const SizedBox(height: 8),
                    _buildDefinitionCards(isDark, primary),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(BuildContext context, String label, bool isDark) {
    return Text(
      label,
      style: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
        color: AppColors.primaryOf(context),
      ),
    );
  }

  Widget _buildConceptCards(bool isDark, Color primary) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF242424) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: List.generate(8, (i) {
          return Padding(
            padding: EdgeInsets.only(bottom: i < 7 ? 8 : 0),
            child: _buildTermCard(i, isDark, primary),
          );
        }),
      ),
    );
  }

  Widget _buildTermCard(int index, bool isDark, Color primary) {
    final matched = _termMatched[index];
    final selected = _selectedTermIndex == index;
    final pairIndex = _termSlots[index];
    final text = _pairs[pairIndex].term;

    return GestureDetector(
      onTap: () => _onTermTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: matched
              ? primary.withValues(alpha: 0.12)
              : (isDark ? const Color(0xFF2f363f) : Colors.grey.shade50),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: matched
                ? primary
                : (selected
                    ? primary
                    : (isDark ? Colors.grey.shade700 : Colors.grey.shade200)),
            width: selected ? 2.5 : 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ),
            if (matched)
              Icon(Icons.check_circle, size: 20, color: primary),
          ],
        ),
      ),
    );
  }

  Widget _buildDefinitionCards(bool isDark, Color primary) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF242424) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: List.generate(8, (i) {
          return Padding(
            padding: EdgeInsets.only(bottom: i < 7 ? 8 : 0),
            child: _buildDefCard(i, isDark, primary),
          );
        }),
      ),
    );
  }

  Widget _buildDefCard(int index, bool isDark, Color primary) {
    final matched = _defMatched[index];
    final selected = _selectedDefIndex == index;
    final pairIndex = _defSlots[index];
    final text = _pairs[pairIndex].definition;

    return GestureDetector(
      onTap: () => _onDefTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: matched
              ? primary.withValues(alpha: 0.12)
              : (isDark ? const Color(0xFF2f363f) : Colors.grey.shade50),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: matched
                ? primary
                : (selected
                    ? primary
                    : (isDark ? Colors.grey.shade700 : Colors.grey.shade200)),
            width: selected ? 2.5 : 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.teal.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  String.fromCharCode(0x41 + index),
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.teal.shade700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  text,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    height: 1.35,
                    color: isDark ? Colors.grey.shade200 : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            if (matched)
              Icon(Icons.check_circle, size: 20, color: primary),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark, Color primary) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF242424) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(
              Icons.arrow_back_ios,
              size: 20,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          Column(
            children: [
              Text(
                'Moves',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.2,
                  color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$_moves',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Time',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.2,
                  color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.timer_outlined, size: 16, color: primary),
                  const SizedBox(width: 4),
                  Text(
                    _formatTime(),
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGameOver(BuildContext context, bool isDark, Color primary) {
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1a1a1a) : const Color(0xFFf8f9fa),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.celebration,
                size: 72,
                color: primary,
              ),
              const SizedBox(height: 24),
              Text(
                'All matched!',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '$_moves moves • ${_formatTime()}',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _initGame,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Play Again',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Back to Games',
                  style: GoogleFonts.inter(color: primary, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
