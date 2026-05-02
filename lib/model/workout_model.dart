// lib/models/workout_model.dart

class WorkoutExercise {
  final String id;
  final String name;
  final String muscleGroup;
  final double caloriesPerMinute;
  final String difficulty; // beginner, intermediate, advanced
  final String? description;

  const WorkoutExercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.caloriesPerMinute,
    required this.difficulty,
    this.description,
  });
}

class WorkoutSession {
  final String id;
  final String name;
  final String muscleGroup;
  final int durationMinutes;
  final double caloriesBurned;
  final DateTime date;
  final List<String> exercises;

  WorkoutSession({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.date,
    required this.exercises,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'muscleGroup': muscleGroup,
      'durationMinutes': durationMinutes,
      'caloriesBurned': caloriesBurned,
      'date': date.toIso8601String(),
      'exercises': exercises.join(','),
    };
  }

  factory WorkoutSession.fromMap(Map<String, dynamic> map) {
    return WorkoutSession(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      muscleGroup: map['muscleGroup'] ?? '',
      durationMinutes: map['durationMinutes'] ?? 0,
      caloriesBurned: (map['caloriesBurned'] ?? 0).toDouble(),
      date: DateTime.parse(map['date'] ?? DateTime.now().toIso8601String()),
      exercises: map['exercises']?.toString().split(',') ?? [],
    );
  }
}

class PredefinedWorkouts {
  static const Map<String, List<WorkoutExercise>> categories = {
    'Chest 💪': [
      WorkoutExercise(
          id: 'c1',
          name: 'Bench Press',
          muscleGroup: 'Chest',
          caloriesPerMinute: 8.5,
          difficulty: 'intermediate',
          description: 'Flat barbell bench press'),
      WorkoutExercise(
          id: 'c2',
          name: 'Incline DB Press',
          muscleGroup: 'Chest',
          caloriesPerMinute: 7.5,
          difficulty: 'intermediate'),
      WorkoutExercise(
          id: 'c3',
          name: 'Cable Flyes',
          muscleGroup: 'Chest',
          caloriesPerMinute: 6.0,
          difficulty: 'beginner'),
      WorkoutExercise(
          id: 'c4',
          name: 'Push-Ups',
          muscleGroup: 'Chest',
          caloriesPerMinute: 7.0,
          difficulty: 'beginner'),
      WorkoutExercise(
          id: 'c5',
          name: 'Dips',
          muscleGroup: 'Chest',
          caloriesPerMinute: 9.0,
          difficulty: 'advanced'),
    ],
    'Back 🏋️': [
      WorkoutExercise(
          id: 'b1',
          name: 'Deadlift',
          muscleGroup: 'Back',
          caloriesPerMinute: 10.0,
          difficulty: 'advanced',
          description: 'Conventional deadlift'),
      WorkoutExercise(
          id: 'b2',
          name: 'Pull-Ups',
          muscleGroup: 'Back',
          caloriesPerMinute: 8.0,
          difficulty: 'intermediate'),
      WorkoutExercise(
          id: 'b3',
          name: 'Barbell Row',
          muscleGroup: 'Back',
          caloriesPerMinute: 7.5,
          difficulty: 'intermediate'),
      WorkoutExercise(
          id: 'b4',
          name: 'Lat Pulldown',
          muscleGroup: 'Back',
          caloriesPerMinute: 6.5,
          difficulty: 'beginner'),
      WorkoutExercise(
          id: 'b5',
          name: 'Seated Cable Row',
          muscleGroup: 'Back',
          caloriesPerMinute: 6.0,
          difficulty: 'beginner'),
    ],
    'Legs 🦵': [
      WorkoutExercise(
          id: 'l1',
          name: 'Squats',
          muscleGroup: 'Legs',
          caloriesPerMinute: 9.5,
          difficulty: 'intermediate',
          description: 'Barbell back squats'),
      WorkoutExercise(
          id: 'l2',
          name: 'Leg Press',
          muscleGroup: 'Legs',
          caloriesPerMinute: 7.5,
          difficulty: 'beginner'),
      WorkoutExercise(
          id: 'l3',
          name: 'Romanian Deadlift',
          muscleGroup: 'Legs',
          caloriesPerMinute: 8.5,
          difficulty: 'intermediate'),
      WorkoutExercise(
          id: 'l4',
          name: 'Lunges',
          muscleGroup: 'Legs',
          caloriesPerMinute: 7.0,
          difficulty: 'beginner'),
      WorkoutExercise(
          id: 'l5',
          name: 'Calf Raises',
          muscleGroup: 'Legs',
          caloriesPerMinute: 4.5,
          difficulty: 'beginner'),
    ],
    'Arms 💪': [
      WorkoutExercise(
          id: 'a1',
          name: 'Barbell Curl',
          muscleGroup: 'Arms',
          caloriesPerMinute: 5.5,
          difficulty: 'beginner'),
      WorkoutExercise(
          id: 'a2',
          name: 'Tricep Pushdown',
          muscleGroup: 'Arms',
          caloriesPerMinute: 5.0,
          difficulty: 'beginner'),
      WorkoutExercise(
          id: 'a3',
          name: 'Hammer Curl',
          muscleGroup: 'Arms',
          caloriesPerMinute: 5.5,
          difficulty: 'beginner'),
      WorkoutExercise(
          id: 'a4',
          name: 'Skull Crushers',
          muscleGroup: 'Arms',
          caloriesPerMinute: 6.0,
          difficulty: 'intermediate'),
      WorkoutExercise(
          id: 'a5',
          name: 'Preacher Curl',
          muscleGroup: 'Arms',
          caloriesPerMinute: 5.5,
          difficulty: 'intermediate'),
    ],
    'Cardio 🏃': [
      WorkoutExercise(
          id: 'cd1',
          name: 'Running',
          muscleGroup: 'Cardio',
          caloriesPerMinute: 12.0,
          difficulty: 'intermediate'),
      WorkoutExercise(
          id: 'cd2',
          name: 'Cycling',
          muscleGroup: 'Cardio',
          caloriesPerMinute: 10.0,
          difficulty: 'beginner'),
      WorkoutExercise(
          id: 'cd3',
          name: 'Jump Rope',
          muscleGroup: 'Cardio',
          caloriesPerMinute: 13.0,
          difficulty: 'intermediate'),
      WorkoutExercise(
          id: 'cd4',
          name: 'Rowing Machine',
          muscleGroup: 'Cardio',
          caloriesPerMinute: 11.0,
          difficulty: 'intermediate'),
      WorkoutExercise(
          id: 'cd5',
          name: 'Stair Climber',
          muscleGroup: 'Cardio',
          caloriesPerMinute: 9.0,
          difficulty: 'beginner'),
    ],
    'Core 🔥': [
      WorkoutExercise(
          id: 'cr1',
          name: 'Planks',
          muscleGroup: 'Core',
          caloriesPerMinute: 4.0,
          difficulty: 'beginner'),
      WorkoutExercise(
          id: 'cr2',
          name: 'Crunches',
          muscleGroup: 'Core',
          caloriesPerMinute: 5.0,
          difficulty: 'beginner'),
      WorkoutExercise(
          id: 'cr3',
          name: 'Russian Twists',
          muscleGroup: 'Core',
          caloriesPerMinute: 6.0,
          difficulty: 'intermediate'),
      WorkoutExercise(
          id: 'cr4',
          name: 'Leg Raises',
          muscleGroup: 'Core',
          caloriesPerMinute: 5.5,
          difficulty: 'intermediate'),
    ],
  };
}
