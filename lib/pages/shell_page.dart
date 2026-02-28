import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'log_screen_v2.dart';
import 'home_page.dart';
import 'home_screen_v2.dart';
import 'library_page_v2.dart';
import 'profile_analytics_screen.dart';
import 'exercise_selection_page_v2.dart';
import 'active_workout_page.dart';
import '../core/service_locator.dart';
import '../data/session_repo.dart';
import '../data/exercise_library_repo.dart';
import '../models/session.dart';
import '../models/exercise.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});

  @override
  State<ShellPage> createState() => ShellPageState();
}

class ShellPageState extends State<ShellPage> {
  int _currentIndex = 0; // 홈 화면을 기본값으로 설정

  // IndexedStack을 사용하여 각 페이지의 상태를 보존
  late final List<Widget> _pages;
  
  // 🔥 HomePage의 GlobalKey
  final GlobalKey<HomePageState> _homePageKey = GlobalKey<HomePageState>();

  void setTab(int index) {
    setState(() => _currentIndex = index);
  }

  // 라이브러리(Search) 탭으로 이동하는 메서드
  void navigateToLibrary() {
    setState(() => _currentIndex = 1); 
  }

  // 캘린더 탭으로 이동하는 메서드 (Log Screen V2)
  void navigateToCalendar() {
    setState(() => _currentIndex = 2);
    _homePageKey.currentState?.refresh();
  }

  Future<void> _startQuickWorkout() async {
    HapticFeedback.mediumImpact();
    
    // 1. 운동 선택 화면 띄우기
    final selectedExercises = await Navigator.push<List<Exercise>>(
      context,
      MaterialPageRoute(builder: (context) => const ExerciseSelectionPageV2()),
    );

    if (selectedExercises != null && selectedExercises.isNotEmpty && mounted) {
      final sessionRepo = getIt<SessionRepo>();
      final exerciseRepo = getIt<ExerciseLibraryRepo>();
      
      // 2. 임시 세션 생성
      final now = DateTime.now();
      final session = Session(
        ymd: sessionRepo.ymd(now),
        exercises: selectedExercises,
        routineName: 'Quick Workout',
      );

      // 3. 운동 시작 화면으로 이동
      await Navigator.push(
        context,
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (context) => ActiveWorkoutPage(
            session: session,
            repo: sessionRepo,
            exerciseRepo: exerciseRepo,
            date: now,
            isEditing: false,
          ),
        ),
      );
      
      // 4. 운동 끝나고 돌아오면 로그 화면으로 이동하여 기록 확인 유도
      if (mounted) {
        setState(() => _currentIndex = 2);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _pages = [
      // 0: Home (Dashboard)
      const HomeScreenV2(),
      // 1: Search (Library - Explorer)
      const LibraryPageV2(),
      // 2: Log (Calendar)
      const LogScreenV2(),
      // 3: Profile (Analytics)
      const ProfileAnalyticsScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomAppBar(
        color: const Color(0xFF1E1E1E).withValues(alpha: 0.95),
        elevation: 0,
        padding: EdgeInsets.zero,
        height: 75,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildCompactNavItem(Icons.home, 'Home', 0),
            _buildCompactNavItem(Icons.search, 'Search', 1),
            _buildCenterInlineButton(),
            _buildCompactNavItem(Icons.calendar_today, 'Log', 2),
            _buildCompactNavItem(Icons.person, 'Profile', 3),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterInlineButton() {
    return Expanded(
      child: InkWell(
        onTap: _startQuickWorkout,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF007AFF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Start',
                style: TextStyle(
                  color: Color(0xFF007AFF),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactNavItem(IconData icon, String label, int index) {
    bool isSelected = _currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _currentIndex = index),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? const Color(0xFF007AFF) : const Color(0xFF8E8E93),
                size: 24,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? const Color(0xFF007AFF) : const Color(0xFF8E8E93),
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}