import 'package:flutter/material.dart';
import '../../models/exercise_db.dart';
import '../../l10n/app_localizations.dart';
import '../../data/session_repo.dart';
import '../../data/exercise_library_repo.dart';

// 🎨 V2 Theme Tokens
const Color kPrimaryBlue = Color(0xFF0D7FF2);
const Color kDarkBg = Color(0xFF101922);
const Color kDarkCard = Color(0xFF182634);
const Color kTextMuted = Color(0xFF64748B);

class ExerciseDetailModal extends StatefulWidget {
  final String exerciseName;
  final SessionRepo? sessionRepo;
  final ExerciseLibraryRepo? exerciseRepo;

  const ExerciseDetailModal({
    super.key,
    required this.exerciseName,
    this.sessionRepo,
    this.exerciseRepo,
  });

  @override
  State<ExerciseDetailModal> createState() => _ExerciseDetailModalState();
}

class _ExerciseDetailModalState extends State<ExerciseDetailModal> {
  List<ExerciseHistoryRecord> _recentHistory = [];
  bool _isLoadingHistory = true;

  @override
  void initState() {
    super.initState();
    _loadRecentHistory();
  }

  Future<void> _loadRecentHistory() async {
    if (widget.sessionRepo == null) {
      setState(() => _isLoadingHistory = false);
      return;
    }

    try {
      final history = await widget.sessionRepo!.getRecentExerciseHistory(widget.exerciseName);
      if (mounted) {
        setState(() {
          _recentHistory = history;
          _isLoadingHistory = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingHistory = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final localizedName = ExerciseDB.getExerciseNameLocalized(widget.exerciseName, locale);
    final bodyPart = 'chest'; // 임시로 고정값 사용
    final localizedBodyPart = ExerciseDB.getBodyPartLocalized(bodyPart, locale);
    
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: kDarkBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handlebar
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tags
                      Row(
                        children: [
                          _buildTag('BARBELL'),
                          const SizedBox(width: 8),
                          _buildTag(localizedBodyPart.toUpperCase()),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Exercise Name
                      Text(
                        localizedName,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          
          // 스크롤 가능한 콘텐츠
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 마이 레코드
                  _buildMyRecords(),
                  const SizedBox(height: 24),
                  
                  // 최근 기록
                  _buildRecentHistory(),
                  const SizedBox(height: 24),
                  
                  // 운동 설명
                  _buildInstructionsAccordion(),
                  const SizedBox(height: 24),
                  
                  // 타겟 근육
                  _buildTargetMuscles(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: kPrimaryBlue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: kPrimaryBlue.withValues(alpha: 0.2),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: kPrimaryBlue,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildMyRecords() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'MY RECORDS',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: kTextMuted,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        
        Row(
          children: [
            Expanded(
              child: _buildRecordCard('PERSONAL BEST', '100KG', kPrimaryBlue),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildRecordCard('MAX VOLUME', '4980KG', const Color(0xFFF97316)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildRecordCard('TOTAL SESSIONS', '24', const Color(0xFF10B981)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecordCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      decoration: BoxDecoration(
        color: kDarkCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
              fontFamily: 'Courier',
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w600,
              color: kTextMuted,
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'RECENT HISTORY',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: kTextMuted,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        
        if (_isLoadingHistory)
          Center(child: CircularProgressIndicator(color: kPrimaryBlue))
        else if (_recentHistory.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            width: double.infinity,
            decoration: BoxDecoration(
              color: kDarkCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.03)),
            ),
            child: Center(
              child: Column(
                children: [
                   Icon(Icons.history, color: const Color(0xFF223649), size: 32),
                   const SizedBox(height: 12),
                  Text(
                    'No history found yet',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Column(
            children: _recentHistory.map((record) => _buildHistoryCard(record)).toList(),
          ),
      ],
    );
  }

  Widget _buildHistoryCard(ExerciseHistoryRecord record) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kDarkCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Date & Summary Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                record.formattedDate.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  color: kTextMuted,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${record.sets.length} SETS • ${record.totalVolume.toStringAsFixed(0)}KG',
                  style: TextStyle(
                    fontSize: 10,
                    color: kPrimaryBlue,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Courier',
                  ),
                ),
              ),
            ],
          ),
          
          // Body: The Memo (Hero Section)
          if (record.memo != null && record.memo!.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  fontFamily: 'Pretendard',
                ),
                children: _parseMemoWithHashtags(record.memo!),
              ),
            ),
            const SizedBox(height: 12),
          ] else ...[
            const SizedBox(height: 8),
          ],
          
          // Footer: Set Details (Subtle)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              record.sets.map((set) => '${set.weight}kg × ${set.reps}회').join(', '),
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  /// Parse memo text and highlight hashtags
  List<TextSpan> _parseMemoWithHashtags(String text) {
    final words = text.split(' ');
    final spans = <TextSpan>[];
    
    for (var word in words) {
      if (word.startsWith('#')) {
        // Highlight hashtags in cyan/gold
        spans.add(TextSpan(
          text: '$word ',
          style: TextStyle(
            color: const Color(0xFF64FFDA), // Cyan accent (Obsidian style)
            fontWeight: FontWeight.bold,
          ),
        ));
      } else {
        // Normal text
        spans.add(TextSpan(
          text: '$word ',
          style: TextStyle(
            color: Colors.grey[300],
          ),
        ));
      }
    }
    
    return spans;
  }

  Widget _buildInstructionsAccordion() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'INSTRUCTIONS',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: kTextMuted,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        Theme(
          data: Theme.of(context).copyWith(
            dividerColor: Colors.transparent,
          ),
          child: ExpansionTile(
            title: Text(
              'View Steps',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            iconColor: kPrimaryBlue,
            collapsedIconColor: kTextMuted,
            backgroundColor: kDarkCard,
            collapsedBackgroundColor: kDarkCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
            ),
            collapsedShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
            ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '1. Lie flat on the bench with feet firmly 1on the floor.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[400],
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '2. Lower the barbell slowly to the middle of your chest.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[400],
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '3. Push the bar back up until arms are fully extended.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[400],
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  ],
);
}

  Widget _buildTargetMuscles() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'TARGET MUSCLES',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: kTextMuted,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: kDarkCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.my_location,
                    color: kPrimaryBlue,
                    size: 18,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'PRIMARY',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'CHEST',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[400],
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Courier',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(
                    Icons.radio_button_unchecked,
                    color: kTextMuted,
                    size: 18,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'SECONDARY',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: kTextMuted,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'SHOULDERS, TRICEPS',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Courier',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// 모달을 띄우는 헬퍼 함수
void showExerciseDetailModal(
  BuildContext context, {
  required String exerciseName,
  SessionRepo? sessionRepo,
  ExerciseLibraryRepo? exerciseRepo,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => ExerciseDetailModal(
      exerciseName: exerciseName,
      sessionRepo: sessionRepo,
      exerciseRepo: exerciseRepo,
    ),
  );
}