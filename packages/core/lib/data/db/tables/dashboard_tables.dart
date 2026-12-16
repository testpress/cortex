import 'package:drift/drift.dart';
import '../../models/lesson_dto.dart';

enum DashboardSectionType { whatsNew, resumeLearning, completedLearning }

typedef DashboardContentType = LessonType;

@DataClassName('DashboardContentData')
class DashboardContentsTable extends Table {
  TextColumn get lessonId => text()();
  IntColumn get sectionType => intEnum<DashboardSectionType>()();
  IntColumn get lessonType => intEnum<DashboardContentType>()();
  TextColumn get title => text()();
  TextColumn get chapterId => text().nullable()();
  TextColumn get chapterTitle => text().nullable()();
  TextColumn get totalDuration => text().nullable()();
  TextColumn get remainingDuration => text().nullable()();
  TextColumn get coverImage => text().nullable()();
  RealColumn get progress => real().nullable()();
  IntColumn get displayOrder => integer()();

  @override
  Set<Column> get primaryKey => {lessonId, sectionType};
}

class DashboardBannersTable extends Table {
  TextColumn get id => text()();
  TextColumn get imageUrl => text()();
  TextColumn get title => text().nullable()();
  TextColumn get link => text().nullable()();
  TextColumn get description => text().nullable()();
  IntColumn get bgColor => integer().nullable()();
  IntColumn get textColor => integer().nullable()();
  TextColumn get tag => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

enum DashboardProductSectionType { popular, recentlyAdded }

@DataClassName('DashboardProductData')
class DashboardProductsTable extends Table {
  IntColumn get productId => integer()();
  IntColumn get sectionType => intEnum<DashboardProductSectionType>()();
  TextColumn get title => text()();
  TextColumn get slug => text()();
  TextColumn get image => text().nullable()();
  TextColumn get price => text()();
  TextColumn get strikeThroughPrice => text().nullable()();
  TextColumn get shortDescription => text()();
  TextColumn get descriptionHtml => text()();
  BoolColumn get appleIapEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get appleProductId => text().nullable()();
  TextColumn get appleFormattedPrice => text().nullable()();
  IntColumn get displayOrder => integer()();

  @override
  Set<Column> get primaryKey => {productId, sectionType};
}
