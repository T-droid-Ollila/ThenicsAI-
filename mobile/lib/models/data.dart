class Exercise {
  final String id, name, category, muscleGroup, equipment, level, description, glyph;
  final int minutes;
  const Exercise({required this.id, required this.name, required this.category, required this.muscleGroup, required this.equipment, required this.level, required this.description, required this.glyph, required this.minutes});
  factory Exercise.fromJson(Map<String, dynamic> d) => Exercise(id: '${d['id']}', name: '${d['name']}', category: '${d['category']}', muscleGroup: '${d['muscle_group']}', equipment: '${d['equipment']}', level: '${d['level']}', description: '${d['description']}', glyph: '${d['glyph']}', minutes: (d['duration_minutes'] as num).toInt());
}

class WorkoutTemplate {
  final String id, name, tagline, level, glyph;
  final int minutes, weekly;
  final List<String> days;
  const WorkoutTemplate({required this.id, required this.name, required this.tagline, required this.level, required this.glyph, required this.minutes, required this.weekly, required this.days});
  factory WorkoutTemplate.fromJson(Map<String, dynamic> d) => WorkoutTemplate(id: '${d['id']}', name: '${d['name']}', tagline: '${d['tagline']}', level: '${d['level']}', glyph: '${d['glyph']}', minutes: (d['duration_minutes'] as num).toInt(), weekly: (d['sessions_per_week'] as num).toInt(), days: List<String>.from(d['days']));
}

class ActivityEntry {
  final String id, exerciseId, entryMethod;
  final int reps, seconds;
  final DateTime date;
  const ActivityEntry({required this.id, required this.exerciseId, required this.entryMethod, required this.reps, required this.seconds, required this.date});
  factory ActivityEntry.fromJson(Map<String, dynamic> d) => ActivityEntry(id: '${d['id']}', exerciseId: '${d['exercise_id']}', entryMethod: '${d['entry_method']}', reps: (d['reps'] as num).toInt(), seconds: (d['duration_seconds'] as num).toInt(), date: DateTime.parse('${d['created_at']}'));
}

class ProfileData {
  String name, goal, level, equipment;
  ProfileData({this.name = 'Athlete', this.goal = 'Build strength', this.level = 'Beginner', this.equipment = 'None'});
  factory ProfileData.fromJson(Map<String, dynamic> d) => ProfileData(name: '${d['display_name']}', goal: '${d['goal']}', level: '${d['level']}', equipment: '${d['equipment']}');
  Map<String, dynamic> toJson() => {'display_name': name, 'goal': goal, 'level': level, 'equipment': equipment};
}

/// Demo-only content; not published as validated exercise prescriptions.
class DemoData {
  static const exercises = [
    Exercise(id:'wall_pushup',name:'Wall push-ups',category:'Upper body',muscleGroup:'Chest · Arms',equipment:'None',level:'Beginner',description:'An accessible pushing movement with a stable surface.',glyph:'↗',minutes:10),
    Exercise(id:'squat',name:'Bodyweight squat',category:'Lower body',muscleGroup:'Quads · Glutes',equipment:'None',level:'Beginner',description:'Practice a controlled, comfortable squat pattern.',glyph:'◎',minutes:15),
    Exercise(id:'plank',name:'Forearm plank',category:'Core',muscleGroup:'Core',equipment:'None',level:'Beginner',description:'A static body-position exercise.',glyph:'▰',minutes:10),
    Exercise(id:'pushup',name:'Push-up',category:'Upper body',muscleGroup:'Chest · Arms',equipment:'None',level:'Intermediate',description:'A floor-based pushing movement.',glyph:'↗',minutes:15),
    Exercise(id:'lunge',name:'Reverse lunge',category:'Lower body',muscleGroup:'Quads · Glutes',equipment:'None',level:'Intermediate',description:'Controlled stepping with balance.',glyph:'↘',minutes:15),
    Exercise(id:'mountain',name:'Mountain climber',category:'Conditioning',muscleGroup:'Core · Legs',equipment:'None',level:'Intermediate',description:'Alternating leg movement in a plank position.',glyph:'⚡',minutes:12),
  ];
  static const templates = [
    WorkoutTemplate(id:'foundation', name:'Foundations',tagline:'Start with the basics',level:'Beginner',glyph:'◎',minutes:20,weekly:3,days:['Mobility & basics','Bodyweight fundamentals','Recovery & consistency']),
    WorkoutTemplate(id:'strength',name:'Strength Builder',tagline:'Own each repetition',level:'Intermediate',glyph:'✦',minutes:30,weekly:3,days:['Upper body','Lower body','Full-body']),
    WorkoutTemplate(id:'momentum',name:'Momentum',tagline:'Find a sustainable rhythm',level:'Beginner',glyph:'↗',minutes:15,weekly:4,days:['Light movement','Bodyweight basics','Rest / mobility','Mix & repeat']),
  ];
}
