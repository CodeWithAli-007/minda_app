import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import '../../utils/toast_helper.dart';

/// Word list: vocabulary / research-oriented words (uppercase).
final List<String> _wordList = [
  'ANNOTATION', 'RESEARCH', 'BIBLIOGRAPHY', 'CITATION', 'ABSTRACT',
  'HYPOTHESIS', 'METHODOLOGY', 'CONCLUSION', 'REFERENCE', 'FOOTNOTE',
  'PARAPHRASE', 'PLAGIARISM', 'SYNTHESIS', 'ANALYSIS', 'EVIDENCE',
  'ARGUMENT', 'THESIS', 'DISSERTATION', 'MANUSCRIPT', 'PUBLICATION',
  'REVIEW', 'QUOTATION', 'SOURCES', 'INDEX', 'GLOSSARY',
  'CHAPTER', 'PREFACE', 'APPENDIX', 'SUMMARY', 'HIGHLIGHT',
];

class WordScrambleScreen extends StatefulWidget {
  const WordScrambleScreen({super.key});

  @override
  State<WordScrambleScreen> createState() => _WordScrambleScreenState();
}

class _WordScrambleScreenState extends State<WordScrambleScreen> {
  final Random _rng = Random();

  String _currentWord = '';
  List<String> _scrambledLetters = [];
  /// Slot index -> tile index (in _scrambledLetters). Null = empty slot.
  List<int?> _slotTileIndices = [];
  List<bool> _tileUsed = [];
  int _score = 0;
  int _elapsedSeconds = 0;
  Timer? _timer;
  int _currentRound = 0;
  static const int _totalRounds = 10;
  bool _gameOver = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _nextWord();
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

  void _nextWord() {
    if (_currentRound >= _totalRounds) {
      setState(() => _gameOver = true);
      _timer?.cancel();
      return;
    }
    _currentWord = _wordList[_rng.nextInt(_wordList.length)];
    _scrambledLetters = _currentWord.split('')..shuffle(_rng);
    _slotTileIndices = List.filled(_currentWord.length, null);
    _tileUsed = List.filled(_scrambledLetters.length, false);
    setState(() {});
  }

  void _onTileTap(int index) {
    if (_tileUsed[index] || _gameOver) return;
    final nextEmpty = _slotTileIndices.indexWhere((s) => s == null);
    if (nextEmpty == -1) return;
    setState(() {
      _slotTileIndices[nextEmpty] = index;
      _tileUsed[index] = true;
    });
  }

  void _onSlotTap(int index) {
    if (_gameOver) return;
    final tileIndex = _slotTileIndices[index];
    if (tileIndex == null) return;
    setState(() {
      _slotTileIndices[index] = null;
      _tileUsed[tileIndex] = false;
    });
  }

  void _checkAnswer() {
    if (_gameOver) return;
    final answer = _slotTileIndices
        .map((i) => i == null ? '' : _scrambledLetters[i])
        .join();
    if (answer != _currentWord) {
      ToastHelper.showError('Not quite! Try again.');
      return;
    }
    final points = _currentWord.length * 10;
    setState(() {
      _score += points;
      _currentRound++;
    });
    ToastHelper.showSuccess('Correct! +$points');
    if (_currentRound >= _totalRounds) {
      _nextWord();
    } else {
      _nextWord();
    }
  }

  void _hint() {
    if (_gameOver) return;
    final nextEmpty = _slotTileIndices.indexWhere((s) => s == null);
    if (nextEmpty == -1) return;
    final correctLetter = _currentWord[nextEmpty];
    var idx = -1;
    for (var i = 0; i < _scrambledLetters.length; i++) {
      if (_scrambledLetters[i] == correctLetter && !_tileUsed[i]) {
        idx = i;
        break;
      }
    }
    if (idx >= 0) {
      setState(() {
        _slotTileIndices[nextEmpty] = idx;
        _tileUsed[idx] = true;
        _score = (_score - 5).clamp(0, 999999);
      });
      ToastHelper.showInfo('Hint used (-5 points)');
    }
  }

  void _clearSlots() {
    setState(() {
      for (var i = 0; i < _slotTileIndices.length; i++) _slotTileIndices[i] = null;
      for (var i = 0; i < _tileUsed.length; i++) _tileUsed[i] = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = AppColors.primaryOf(context);

    if (_gameOver) {
      return _buildGameOver(context, isDark, primary);
    }

    final progress = _totalRounds > 0 ? (_currentRound / _totalRounds) : 0.0;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1a1a1a) : const Color(0xFFf8f9fa),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, isDark, primary),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    // Progress bar
                    SizedBox(
                      width: double.infinity,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
                          color: primary,
                          minHeight: 4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),

                    // Scrambled word hint + display
                    Text(
                      'Rearrange the letters',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 2,
                        color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _scrambledLetters.join(' '),
                      style: GoogleFonts.inter(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 6,
                        color: isDark ? Colors.white : AppColors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),

                    // Input slots
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: List.generate(_slotTileIndices.length, (i) {
                        final ti = _slotTileIndices[i];
                        final letter = ti == null ? null : _scrambledLetters[ti];
                        return _buildSlot(letter, i, isDark, primary);
                      }),
                    ),
                    const SizedBox(height: 40),

                    // Letter tiles
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 12,
                      children: List.generate(_scrambledLetters.length, (i) {
                        return _buildTile(i, isDark, primary);
                      }),
                    ),
                    const SizedBox(height: 40),

                    // Hint & Check
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _hint,
                            icon: Icon(Icons.lightbulb_outline, size: 20, color: primary),
                            label: Text(
                              'Hint',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w700,
                                color: primary,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: primary, width: 2),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _checkAnswer,
                            icon: const Icon(Icons.check_circle, size: 20, color: Colors.white),
                            label: Text(
                              'Check',
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Clear (optional)
                    TextButton(
                      onPressed: _clearSlots,
                      child: Text(
                        'Clear letters',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: isDark ? Colors.grey.shade500 : Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Footer
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info_outline, size: 16, color: isDark ? Colors.grey.shade500 : Colors.grey.shade500),
                  const SizedBox(width: 6),
                  Text(
                    'Words are vocabulary and research-related',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Score',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.2,
                  color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$_score',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSlot(String? letter, int index, bool isDark, Color primary) {
    final filled = letter != null;
    return GestureDetector(
      onTap: () => _onSlotTap(index),
      child: Container(
        width: 48,
        height: 52,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2f363f) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: filled ? primary : (isDark ? Colors.grey.shade700 : Colors.grey.shade300),
            width: 2,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
          boxShadow: filled
              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 2))]
              : null,
        ),
        child: Center(
          child: letter != null
              ? Text(
                  letter,
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: primary,
                  ),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildTile(int index, bool isDark, Color primary) {
    final used = _tileUsed[index];
    final letter = _scrambledLetters[index];
    return GestureDetector(
      onTap: () => _onTileTap(index),
      child: AnimatedOpacity(
        opacity: used ? 0.35 : 1,
        duration: const Duration(milliseconds: 150),
        child: IgnorePointer(
          ignoring: used,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2f363f) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? Colors.grey.shade600 : Colors.grey.shade300,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                letter,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.grey.shade200 : AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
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
                Icons.emoji_events,
                size: 72,
                color: primary,
              ),
              const SizedBox(height: 24),
              Text(
                'Game Complete!',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Score: $_score',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: primary,
                ),
              ),
              Text(
                'Time: ${_formatTime()}',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _gameOver = false;
                      _score = 0;
                      _elapsedSeconds = 0;
                      _currentRound = 0;
                      _startTimer();
                      _nextWord();
                    });
                  },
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
                  'Back to Tools',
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
