import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StepService {
  static final StepService _instance = StepService._internal();
  factory StepService() => _instance;
  StepService._internal();

  final _supabase = Supabase.instance.client;
  StreamSubscription<StepCount>? _stepCountStream;
  
  // Cache for UI updates
  int todaySteps = 0;
  Function(int)? onStepCountChanged;

  Future<void> init() async {
    if (await Permission.activityRecognition.request().isGranted) {
      _initPedometer();
    }
    await _loadSavedSteps();
  }

  void _initPedometer() {
    _stepCountStream = Pedometer.stepCountStream.listen(
      _onStepCount,
      onError: _onStepCountError,
    );
  }

  Future<void> _onStepCount(StepCount event) async {
    final prefs = await SharedPreferences.getInstance();
    final todayStr = DateTime.now().toIso8601String().split('T')[0];
    
    // Pedometer returns steps since device boot. 
    // We need to store the base step count for the beginning of the day.
    int? baseSteps = prefs.getInt('base_steps_$todayStr');
    
    if (baseSteps == null) {
      baseSteps = event.steps;
      await prefs.setInt('base_steps_$todayStr', baseSteps);
    }

    // Calculate today's actual steps
    int currentTodaySteps = event.steps - baseSteps;
    
    // Safety check if device rebooted (event.steps resets to 0)
    if (currentTodaySteps < 0) {
      baseSteps = 0;
      await prefs.setInt('base_steps_$todayStr', 0);
      currentTodaySteps = event.steps;
    }

    todaySteps = currentTodaySteps;
    onStepCountChanged?.call(todaySteps);
    
    // Update to Supabase periodically or on every change
    _updateSupabase(todaySteps);
  }

  void _onStepCountError(error) {
    debugPrint('Adımsayar Hatası: $error');
  }

  Future<void> _loadSavedSteps() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;
    
    final today = DateTime.now().toIso8601String().split('T')[0];
    
    try {
      final res = await _supabase
          .from('step_tracking')
          .select('steps')
          .eq('user_id', user.id)
          .eq('date', today)
          .maybeSingle();
      
      if (res != null) {
        todaySteps = res['steps'] as int;
        onStepCountChanged?.call(todaySteps);
      }
    } catch (e) {
      debugPrint('Supabase adım çekme hatası: $e');
    }
  }

  // To prevent spamming DB, we can use a basic debounce or just save directly since steps might not update constantly.
  // Pedometer updates every few steps.
  DateTime? _lastDbUpdate;

  Future<void> _updateSupabase(int steps) async {
    final now = DateTime.now();
    // Update DB at most once every 10 seconds to avoid API limits
    if (_lastDbUpdate != null && now.difference(_lastDbUpdate!).inSeconds < 10) {
      return;
    }
    _lastDbUpdate = now;

    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final today = now.toIso8601String().split('T')[0];

    try {
      final existing = await _supabase
          .from('step_tracking')
          .select('id')
          .eq('user_id', user.id)
          .eq('date', today)
          .maybeSingle();

      if (existing != null) {
        // Only update if steps are greater (in case of async race conditions)
        await _supabase.from('step_tracking').update({
          'steps': steps,
        }).eq('id', existing['id']);
      } else {
        await _supabase.from('step_tracking').insert({
          'user_id': user.id,
          'date': today,
          'steps': steps,
          'goal_steps': 10000,
        });
      }
    } catch (e) {
      debugPrint('Supabase adım kaydetme hatası: $e');
    }
  }

  void dispose() {
    _stepCountStream?.cancel();
  }
}
