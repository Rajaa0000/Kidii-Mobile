import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kidiimobile/core/config/demo_mode.dart';
import 'package:kidiimobile/core/network/api_client.dart';
import 'package:kidiimobile/features/children/data/datasources/children_remote_datasource.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:kidiimobile/features/children/data/repositories/children_repository.dart';

final childrenRepositoryProvider = Provider((ref) =>
    ChildrenRepository(ChildrenRemoteDataSource(ref.watch(dioProvider))));
final childrenProvider = FutureProvider<List<Child>>((ref) async {
  if (ref.watch(demoModeProvider)) {
    return const [
      Child(
        id: 'demo-amine',
        firstName: 'Amine',
        lastName: 'Benali',
        firstNameAr: 'أمين',
        lastNameAr: 'بن علي',
        className: 'Classe Soleil',
        classNameAr: 'قسم الشمس',
        attendanceStatus: ChildAttendanceStatus.present,
      ),
      Child(
        id: 'demo-lina',
        firstName: 'Lina',
        lastName: 'Benali',
        firstNameAr: 'لينة',
        lastNameAr: 'بن علي',
        className: 'Classe Étoile',
        classNameAr: 'قسم النجمة',
        attendanceStatus: ChildAttendanceStatus.notArrived,
      ),
      Child(
        id: 'demo-yacine',
        firstName: 'Yacine',
        lastName: 'Benali',
        firstNameAr: 'ياسين',
        lastNameAr: 'بن علي',
        className: 'Classe Lune',
        classNameAr: 'قسم القمر',
        attendanceStatus: ChildAttendanceStatus.absent,
      ),
    ];
  }
  return ref.watch(childrenRepositoryProvider).fetchMine();
});

/// Every screen reads this: switching child reloads meals, timetable, restrictions...
final selectedChildIdProvider = StateProvider<String?>((ref) => null);
final selectedChildProvider = Provider<Child?>((ref) {
  final list = ref.watch(childrenProvider).valueOrNull ?? const <Child>[];
  final id = ref.watch(selectedChildIdProvider);
  if (list.isEmpty) return null;
  return list.firstWhere((c) => c.id == id, orElse: () => list.first);
});
