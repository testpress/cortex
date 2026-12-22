// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CoursesTableTable extends CoursesTable
    with TableInfo<$CoursesTableTable, CoursesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CoursesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorIndexMeta = const VerificationMeta(
    'colorIndex',
  );
  @override
  late final GeneratedColumn<int> colorIndex = GeneratedColumn<int>(
    'color_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterCountMeta = const VerificationMeta(
    'chapterCount',
  );
  @override
  late final GeneratedColumn<int> chapterCount = GeneratedColumn<int>(
    'chapter_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalContentsMeta = const VerificationMeta(
    'totalContents',
  );
  @override
  late final GeneratedColumn<int> totalContents = GeneratedColumn<int>(
    'total_contents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _completedLessonsMeta = const VerificationMeta(
    'completedLessons',
  );
  @override
  late final GeneratedColumn<int> completedLessons = GeneratedColumn<int>(
    'completed_lessons',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _allowedDevicesMeta = const VerificationMeta(
    'allowedDevices',
  );
  @override
  late final GeneratedColumn<String> allowedDevices = GeneratedColumn<String>(
    'allowed_devices',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _examsCountMeta = const VerificationMeta(
    'examsCount',
  );
  @override
  late final GeneratedColumn<int> examsCount = GeneratedColumn<int>(
    'exams_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isChaptersSyncedMeta = const VerificationMeta(
    'isChaptersSynced',
  );
  @override
  late final GeneratedColumn<bool> isChaptersSynced = GeneratedColumn<bool>(
    'is_chapters_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_chapters_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _externalContentLinkMeta =
      const VerificationMeta('externalContentLink');
  @override
  late final GeneratedColumn<String> externalContentLink =
      GeneratedColumn<String>(
        'external_content_link',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _externalLinkLabelMeta = const VerificationMeta(
    'externalLinkLabel',
  );
  @override
  late final GeneratedColumn<String> externalLinkLabel =
      GeneratedColumn<String>(
        'external_link_label',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    colorIndex,
    chapterCount,
    totalContents,
    progress,
    completedLessons,
    image,
    tags,
    allowedDevices,
    examsCount,
    orderIndex,
    isChaptersSynced,
    externalContentLink,
    externalLinkLabel,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'courses_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<CoursesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('color_index')) {
      context.handle(
        _colorIndexMeta,
        colorIndex.isAcceptableOrUnknown(data['color_index']!, _colorIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_colorIndexMeta);
    }
    if (data.containsKey('chapter_count')) {
      context.handle(
        _chapterCountMeta,
        chapterCount.isAcceptableOrUnknown(
          data['chapter_count']!,
          _chapterCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chapterCountMeta);
    }
    if (data.containsKey('total_contents')) {
      context.handle(
        _totalContentsMeta,
        totalContents.isAcceptableOrUnknown(
          data['total_contents']!,
          _totalContentsMeta,
        ),
      );
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('completed_lessons')) {
      context.handle(
        _completedLessonsMeta,
        completedLessons.isAcceptableOrUnknown(
          data['completed_lessons']!,
          _completedLessonsMeta,
        ),
      );
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    }
    if (data.containsKey('tags')) {
      context.handle(
        _tagsMeta,
        tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta),
      );
    }
    if (data.containsKey('allowed_devices')) {
      context.handle(
        _allowedDevicesMeta,
        allowedDevices.isAcceptableOrUnknown(
          data['allowed_devices']!,
          _allowedDevicesMeta,
        ),
      );
    }
    if (data.containsKey('exams_count')) {
      context.handle(
        _examsCountMeta,
        examsCount.isAcceptableOrUnknown(data['exams_count']!, _examsCountMeta),
      );
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    }
    if (data.containsKey('is_chapters_synced')) {
      context.handle(
        _isChaptersSyncedMeta,
        isChaptersSynced.isAcceptableOrUnknown(
          data['is_chapters_synced']!,
          _isChaptersSyncedMeta,
        ),
      );
    }
    if (data.containsKey('external_content_link')) {
      context.handle(
        _externalContentLinkMeta,
        externalContentLink.isAcceptableOrUnknown(
          data['external_content_link']!,
          _externalContentLinkMeta,
        ),
      );
    }
    if (data.containsKey('external_link_label')) {
      context.handle(
        _externalLinkLabelMeta,
        externalLinkLabel.isAcceptableOrUnknown(
          data['external_link_label']!,
          _externalLinkLabelMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CoursesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CoursesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      colorIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_index'],
      )!,
      chapterCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_count'],
      )!,
      totalContents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_contents'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      completedLessons: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_lessons'],
      )!,
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      ),
      tags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags'],
      ),
      allowedDevices: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}allowed_devices'],
      ),
      examsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exams_count'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      isChaptersSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_chapters_synced'],
      )!,
      externalContentLink: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_content_link'],
      ),
      externalLinkLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_link_label'],
      ),
    );
  }

  @override
  $CoursesTableTable createAlias(String alias) {
    return $CoursesTableTable(attachedDatabase, alias);
  }
}

class CoursesTableData extends DataClass
    implements Insertable<CoursesTableData> {
  final String id;
  final String title;
  final int colorIndex;
  final int chapterCount;
  final int totalContents;
  final double progress;
  final int completedLessons;
  final String? image;
  final String? tags;
  final String? allowedDevices;
  final int examsCount;
  final int orderIndex;
  final bool isChaptersSynced;

  /// SSO enrollment URL when a course requires external registration.
  /// Null when the course is fully approved and accessible.
  final String? externalContentLink;

  /// Button label text (e.g. "REQUEST PACKAGE", "Pending Approval").
  final String? externalLinkLabel;
  const CoursesTableData({
    required this.id,
    required this.title,
    required this.colorIndex,
    required this.chapterCount,
    required this.totalContents,
    required this.progress,
    required this.completedLessons,
    this.image,
    this.tags,
    this.allowedDevices,
    required this.examsCount,
    required this.orderIndex,
    required this.isChaptersSynced,
    this.externalContentLink,
    this.externalLinkLabel,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['color_index'] = Variable<int>(colorIndex);
    map['chapter_count'] = Variable<int>(chapterCount);
    map['total_contents'] = Variable<int>(totalContents);
    map['progress'] = Variable<double>(progress);
    map['completed_lessons'] = Variable<int>(completedLessons);
    if (!nullToAbsent || image != null) {
      map['image'] = Variable<String>(image);
    }
    if (!nullToAbsent || tags != null) {
      map['tags'] = Variable<String>(tags);
    }
    if (!nullToAbsent || allowedDevices != null) {
      map['allowed_devices'] = Variable<String>(allowedDevices);
    }
    map['exams_count'] = Variable<int>(examsCount);
    map['order_index'] = Variable<int>(orderIndex);
    map['is_chapters_synced'] = Variable<bool>(isChaptersSynced);
    if (!nullToAbsent || externalContentLink != null) {
      map['external_content_link'] = Variable<String>(externalContentLink);
    }
    if (!nullToAbsent || externalLinkLabel != null) {
      map['external_link_label'] = Variable<String>(externalLinkLabel);
    }
    return map;
  }

  CoursesTableCompanion toCompanion(bool nullToAbsent) {
    return CoursesTableCompanion(
      id: Value(id),
      title: Value(title),
      colorIndex: Value(colorIndex),
      chapterCount: Value(chapterCount),
      totalContents: Value(totalContents),
      progress: Value(progress),
      completedLessons: Value(completedLessons),
      image: image == null && nullToAbsent
          ? const Value.absent()
          : Value(image),
      tags: tags == null && nullToAbsent ? const Value.absent() : Value(tags),
      allowedDevices: allowedDevices == null && nullToAbsent
          ? const Value.absent()
          : Value(allowedDevices),
      examsCount: Value(examsCount),
      orderIndex: Value(orderIndex),
      isChaptersSynced: Value(isChaptersSynced),
      externalContentLink: externalContentLink == null && nullToAbsent
          ? const Value.absent()
          : Value(externalContentLink),
      externalLinkLabel: externalLinkLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(externalLinkLabel),
    );
  }

  factory CoursesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CoursesTableData(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      colorIndex: serializer.fromJson<int>(json['colorIndex']),
      chapterCount: serializer.fromJson<int>(json['chapterCount']),
      totalContents: serializer.fromJson<int>(json['totalContents']),
      progress: serializer.fromJson<double>(json['progress']),
      completedLessons: serializer.fromJson<int>(json['completedLessons']),
      image: serializer.fromJson<String?>(json['image']),
      tags: serializer.fromJson<String?>(json['tags']),
      allowedDevices: serializer.fromJson<String?>(json['allowedDevices']),
      examsCount: serializer.fromJson<int>(json['examsCount']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      isChaptersSynced: serializer.fromJson<bool>(json['isChaptersSynced']),
      externalContentLink: serializer.fromJson<String?>(
        json['externalContentLink'],
      ),
      externalLinkLabel: serializer.fromJson<String?>(
        json['externalLinkLabel'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'colorIndex': serializer.toJson<int>(colorIndex),
      'chapterCount': serializer.toJson<int>(chapterCount),
      'totalContents': serializer.toJson<int>(totalContents),
      'progress': serializer.toJson<double>(progress),
      'completedLessons': serializer.toJson<int>(completedLessons),
      'image': serializer.toJson<String?>(image),
      'tags': serializer.toJson<String?>(tags),
      'allowedDevices': serializer.toJson<String?>(allowedDevices),
      'examsCount': serializer.toJson<int>(examsCount),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'isChaptersSynced': serializer.toJson<bool>(isChaptersSynced),
      'externalContentLink': serializer.toJson<String?>(externalContentLink),
      'externalLinkLabel': serializer.toJson<String?>(externalLinkLabel),
    };
  }

  CoursesTableData copyWith({
    String? id,
    String? title,
    int? colorIndex,
    int? chapterCount,
    int? totalContents,
    double? progress,
    int? completedLessons,
    Value<String?> image = const Value.absent(),
    Value<String?> tags = const Value.absent(),
    Value<String?> allowedDevices = const Value.absent(),
    int? examsCount,
    int? orderIndex,
    bool? isChaptersSynced,
    Value<String?> externalContentLink = const Value.absent(),
    Value<String?> externalLinkLabel = const Value.absent(),
  }) => CoursesTableData(
    id: id ?? this.id,
    title: title ?? this.title,
    colorIndex: colorIndex ?? this.colorIndex,
    chapterCount: chapterCount ?? this.chapterCount,
    totalContents: totalContents ?? this.totalContents,
    progress: progress ?? this.progress,
    completedLessons: completedLessons ?? this.completedLessons,
    image: image.present ? image.value : this.image,
    tags: tags.present ? tags.value : this.tags,
    allowedDevices: allowedDevices.present
        ? allowedDevices.value
        : this.allowedDevices,
    examsCount: examsCount ?? this.examsCount,
    orderIndex: orderIndex ?? this.orderIndex,
    isChaptersSynced: isChaptersSynced ?? this.isChaptersSynced,
    externalContentLink: externalContentLink.present
        ? externalContentLink.value
        : this.externalContentLink,
    externalLinkLabel: externalLinkLabel.present
        ? externalLinkLabel.value
        : this.externalLinkLabel,
  );
  CoursesTableData copyWithCompanion(CoursesTableCompanion data) {
    return CoursesTableData(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      colorIndex: data.colorIndex.present
          ? data.colorIndex.value
          : this.colorIndex,
      chapterCount: data.chapterCount.present
          ? data.chapterCount.value
          : this.chapterCount,
      totalContents: data.totalContents.present
          ? data.totalContents.value
          : this.totalContents,
      progress: data.progress.present ? data.progress.value : this.progress,
      completedLessons: data.completedLessons.present
          ? data.completedLessons.value
          : this.completedLessons,
      image: data.image.present ? data.image.value : this.image,
      tags: data.tags.present ? data.tags.value : this.tags,
      allowedDevices: data.allowedDevices.present
          ? data.allowedDevices.value
          : this.allowedDevices,
      examsCount: data.examsCount.present
          ? data.examsCount.value
          : this.examsCount,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      isChaptersSynced: data.isChaptersSynced.present
          ? data.isChaptersSynced.value
          : this.isChaptersSynced,
      externalContentLink: data.externalContentLink.present
          ? data.externalContentLink.value
          : this.externalContentLink,
      externalLinkLabel: data.externalLinkLabel.present
          ? data.externalLinkLabel.value
          : this.externalLinkLabel,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CoursesTableData(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('chapterCount: $chapterCount, ')
          ..write('totalContents: $totalContents, ')
          ..write('progress: $progress, ')
          ..write('completedLessons: $completedLessons, ')
          ..write('image: $image, ')
          ..write('tags: $tags, ')
          ..write('allowedDevices: $allowedDevices, ')
          ..write('examsCount: $examsCount, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('isChaptersSynced: $isChaptersSynced, ')
          ..write('externalContentLink: $externalContentLink, ')
          ..write('externalLinkLabel: $externalLinkLabel')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    colorIndex,
    chapterCount,
    totalContents,
    progress,
    completedLessons,
    image,
    tags,
    allowedDevices,
    examsCount,
    orderIndex,
    isChaptersSynced,
    externalContentLink,
    externalLinkLabel,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CoursesTableData &&
          other.id == this.id &&
          other.title == this.title &&
          other.colorIndex == this.colorIndex &&
          other.chapterCount == this.chapterCount &&
          other.totalContents == this.totalContents &&
          other.progress == this.progress &&
          other.completedLessons == this.completedLessons &&
          other.image == this.image &&
          other.tags == this.tags &&
          other.allowedDevices == this.allowedDevices &&
          other.examsCount == this.examsCount &&
          other.orderIndex == this.orderIndex &&
          other.isChaptersSynced == this.isChaptersSynced &&
          other.externalContentLink == this.externalContentLink &&
          other.externalLinkLabel == this.externalLinkLabel);
}

class CoursesTableCompanion extends UpdateCompanion<CoursesTableData> {
  final Value<String> id;
  final Value<String> title;
  final Value<int> colorIndex;
  final Value<int> chapterCount;
  final Value<int> totalContents;
  final Value<double> progress;
  final Value<int> completedLessons;
  final Value<String?> image;
  final Value<String?> tags;
  final Value<String?> allowedDevices;
  final Value<int> examsCount;
  final Value<int> orderIndex;
  final Value<bool> isChaptersSynced;
  final Value<String?> externalContentLink;
  final Value<String?> externalLinkLabel;
  final Value<int> rowid;
  const CoursesTableCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.chapterCount = const Value.absent(),
    this.totalContents = const Value.absent(),
    this.progress = const Value.absent(),
    this.completedLessons = const Value.absent(),
    this.image = const Value.absent(),
    this.tags = const Value.absent(),
    this.allowedDevices = const Value.absent(),
    this.examsCount = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.isChaptersSynced = const Value.absent(),
    this.externalContentLink = const Value.absent(),
    this.externalLinkLabel = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CoursesTableCompanion.insert({
    required String id,
    required String title,
    required int colorIndex,
    required int chapterCount,
    this.totalContents = const Value.absent(),
    this.progress = const Value.absent(),
    this.completedLessons = const Value.absent(),
    this.image = const Value.absent(),
    this.tags = const Value.absent(),
    this.allowedDevices = const Value.absent(),
    this.examsCount = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.isChaptersSynced = const Value.absent(),
    this.externalContentLink = const Value.absent(),
    this.externalLinkLabel = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       colorIndex = Value(colorIndex),
       chapterCount = Value(chapterCount);
  static Insertable<CoursesTableData> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<int>? colorIndex,
    Expression<int>? chapterCount,
    Expression<int>? totalContents,
    Expression<double>? progress,
    Expression<int>? completedLessons,
    Expression<String>? image,
    Expression<String>? tags,
    Expression<String>? allowedDevices,
    Expression<int>? examsCount,
    Expression<int>? orderIndex,
    Expression<bool>? isChaptersSynced,
    Expression<String>? externalContentLink,
    Expression<String>? externalLinkLabel,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (colorIndex != null) 'color_index': colorIndex,
      if (chapterCount != null) 'chapter_count': chapterCount,
      if (totalContents != null) 'total_contents': totalContents,
      if (progress != null) 'progress': progress,
      if (completedLessons != null) 'completed_lessons': completedLessons,
      if (image != null) 'image': image,
      if (tags != null) 'tags': tags,
      if (allowedDevices != null) 'allowed_devices': allowedDevices,
      if (examsCount != null) 'exams_count': examsCount,
      if (orderIndex != null) 'order_index': orderIndex,
      if (isChaptersSynced != null) 'is_chapters_synced': isChaptersSynced,
      if (externalContentLink != null)
        'external_content_link': externalContentLink,
      if (externalLinkLabel != null) 'external_link_label': externalLinkLabel,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CoursesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<int>? colorIndex,
    Value<int>? chapterCount,
    Value<int>? totalContents,
    Value<double>? progress,
    Value<int>? completedLessons,
    Value<String?>? image,
    Value<String?>? tags,
    Value<String?>? allowedDevices,
    Value<int>? examsCount,
    Value<int>? orderIndex,
    Value<bool>? isChaptersSynced,
    Value<String?>? externalContentLink,
    Value<String?>? externalLinkLabel,
    Value<int>? rowid,
  }) {
    return CoursesTableCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      colorIndex: colorIndex ?? this.colorIndex,
      chapterCount: chapterCount ?? this.chapterCount,
      totalContents: totalContents ?? this.totalContents,
      progress: progress ?? this.progress,
      completedLessons: completedLessons ?? this.completedLessons,
      image: image ?? this.image,
      tags: tags ?? this.tags,
      allowedDevices: allowedDevices ?? this.allowedDevices,
      examsCount: examsCount ?? this.examsCount,
      orderIndex: orderIndex ?? this.orderIndex,
      isChaptersSynced: isChaptersSynced ?? this.isChaptersSynced,
      externalContentLink: externalContentLink ?? this.externalContentLink,
      externalLinkLabel: externalLinkLabel ?? this.externalLinkLabel,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (colorIndex.present) {
      map['color_index'] = Variable<int>(colorIndex.value);
    }
    if (chapterCount.present) {
      map['chapter_count'] = Variable<int>(chapterCount.value);
    }
    if (totalContents.present) {
      map['total_contents'] = Variable<int>(totalContents.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (completedLessons.present) {
      map['completed_lessons'] = Variable<int>(completedLessons.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (allowedDevices.present) {
      map['allowed_devices'] = Variable<String>(allowedDevices.value);
    }
    if (examsCount.present) {
      map['exams_count'] = Variable<int>(examsCount.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (isChaptersSynced.present) {
      map['is_chapters_synced'] = Variable<bool>(isChaptersSynced.value);
    }
    if (externalContentLink.present) {
      map['external_content_link'] = Variable<String>(
        externalContentLink.value,
      );
    }
    if (externalLinkLabel.present) {
      map['external_link_label'] = Variable<String>(externalLinkLabel.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CoursesTableCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('chapterCount: $chapterCount, ')
          ..write('totalContents: $totalContents, ')
          ..write('progress: $progress, ')
          ..write('completedLessons: $completedLessons, ')
          ..write('image: $image, ')
          ..write('tags: $tags, ')
          ..write('allowedDevices: $allowedDevices, ')
          ..write('examsCount: $examsCount, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('isChaptersSynced: $isChaptersSynced, ')
          ..write('externalContentLink: $externalContentLink, ')
          ..write('externalLinkLabel: $externalLinkLabel, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChaptersTableTable extends ChaptersTable
    with TableInfo<$ChaptersTableTable, ChaptersTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChaptersTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courseIdMeta = const VerificationMeta(
    'courseId',
  );
  @override
  late final GeneratedColumn<String> courseId = GeneratedColumn<String>(
    'course_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonCountMeta = const VerificationMeta(
    'lessonCount',
  );
  @override
  late final GeneratedColumn<int> lessonCount = GeneratedColumn<int>(
    'lesson_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assessmentCountMeta = const VerificationMeta(
    'assessmentCount',
  );
  @override
  late final GeneratedColumn<int> assessmentCount = GeneratedColumn<int>(
    'assessment_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isLeafMeta = const VerificationMeta('isLeaf');
  @override
  late final GeneratedColumn<bool> isLeaf = GeneratedColumn<bool>(
    'is_leaf',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_leaf" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isChaptersSyncedMeta = const VerificationMeta(
    'isChaptersSynced',
  );
  @override
  late final GeneratedColumn<bool> isChaptersSynced = GeneratedColumn<bool>(
    'is_chapters_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_chapters_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    courseId,
    title,
    lessonCount,
    assessmentCount,
    orderIndex,
    parentId,
    isLeaf,
    isChaptersSynced,
    image,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapters_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChaptersTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('course_id')) {
      context.handle(
        _courseIdMeta,
        courseId.isAcceptableOrUnknown(data['course_id']!, _courseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_courseIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('lesson_count')) {
      context.handle(
        _lessonCountMeta,
        lessonCount.isAcceptableOrUnknown(
          data['lesson_count']!,
          _lessonCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lessonCountMeta);
    }
    if (data.containsKey('assessment_count')) {
      context.handle(
        _assessmentCountMeta,
        assessmentCount.isAcceptableOrUnknown(
          data['assessment_count']!,
          _assessmentCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_assessmentCountMeta);
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('is_leaf')) {
      context.handle(
        _isLeafMeta,
        isLeaf.isAcceptableOrUnknown(data['is_leaf']!, _isLeafMeta),
      );
    }
    if (data.containsKey('is_chapters_synced')) {
      context.handle(
        _isChaptersSyncedMeta,
        isChaptersSynced.isAcceptableOrUnknown(
          data['is_chapters_synced']!,
          _isChaptersSyncedMeta,
        ),
      );
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChaptersTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChaptersTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      courseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      lessonCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_count'],
      )!,
      assessmentCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}assessment_count'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      isLeaf: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_leaf'],
      )!,
      isChaptersSynced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_chapters_synced'],
      )!,
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      ),
    );
  }

  @override
  $ChaptersTableTable createAlias(String alias) {
    return $ChaptersTableTable(attachedDatabase, alias);
  }
}

class ChaptersTableData extends DataClass
    implements Insertable<ChaptersTableData> {
  final String id;
  final String courseId;
  final String title;
  final int lessonCount;
  final int assessmentCount;
  final int orderIndex;
  final String? parentId;
  final bool isLeaf;
  final bool isChaptersSynced;
  final String? image;
  const ChaptersTableData({
    required this.id,
    required this.courseId,
    required this.title,
    required this.lessonCount,
    required this.assessmentCount,
    required this.orderIndex,
    this.parentId,
    required this.isLeaf,
    required this.isChaptersSynced,
    this.image,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['course_id'] = Variable<String>(courseId);
    map['title'] = Variable<String>(title);
    map['lesson_count'] = Variable<int>(lessonCount);
    map['assessment_count'] = Variable<int>(assessmentCount);
    map['order_index'] = Variable<int>(orderIndex);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['is_leaf'] = Variable<bool>(isLeaf);
    map['is_chapters_synced'] = Variable<bool>(isChaptersSynced);
    if (!nullToAbsent || image != null) {
      map['image'] = Variable<String>(image);
    }
    return map;
  }

  ChaptersTableCompanion toCompanion(bool nullToAbsent) {
    return ChaptersTableCompanion(
      id: Value(id),
      courseId: Value(courseId),
      title: Value(title),
      lessonCount: Value(lessonCount),
      assessmentCount: Value(assessmentCount),
      orderIndex: Value(orderIndex),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      isLeaf: Value(isLeaf),
      isChaptersSynced: Value(isChaptersSynced),
      image: image == null && nullToAbsent
          ? const Value.absent()
          : Value(image),
    );
  }

  factory ChaptersTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChaptersTableData(
      id: serializer.fromJson<String>(json['id']),
      courseId: serializer.fromJson<String>(json['courseId']),
      title: serializer.fromJson<String>(json['title']),
      lessonCount: serializer.fromJson<int>(json['lessonCount']),
      assessmentCount: serializer.fromJson<int>(json['assessmentCount']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      isLeaf: serializer.fromJson<bool>(json['isLeaf']),
      isChaptersSynced: serializer.fromJson<bool>(json['isChaptersSynced']),
      image: serializer.fromJson<String?>(json['image']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'courseId': serializer.toJson<String>(courseId),
      'title': serializer.toJson<String>(title),
      'lessonCount': serializer.toJson<int>(lessonCount),
      'assessmentCount': serializer.toJson<int>(assessmentCount),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'parentId': serializer.toJson<String?>(parentId),
      'isLeaf': serializer.toJson<bool>(isLeaf),
      'isChaptersSynced': serializer.toJson<bool>(isChaptersSynced),
      'image': serializer.toJson<String?>(image),
    };
  }

  ChaptersTableData copyWith({
    String? id,
    String? courseId,
    String? title,
    int? lessonCount,
    int? assessmentCount,
    int? orderIndex,
    Value<String?> parentId = const Value.absent(),
    bool? isLeaf,
    bool? isChaptersSynced,
    Value<String?> image = const Value.absent(),
  }) => ChaptersTableData(
    id: id ?? this.id,
    courseId: courseId ?? this.courseId,
    title: title ?? this.title,
    lessonCount: lessonCount ?? this.lessonCount,
    assessmentCount: assessmentCount ?? this.assessmentCount,
    orderIndex: orderIndex ?? this.orderIndex,
    parentId: parentId.present ? parentId.value : this.parentId,
    isLeaf: isLeaf ?? this.isLeaf,
    isChaptersSynced: isChaptersSynced ?? this.isChaptersSynced,
    image: image.present ? image.value : this.image,
  );
  ChaptersTableData copyWithCompanion(ChaptersTableCompanion data) {
    return ChaptersTableData(
      id: data.id.present ? data.id.value : this.id,
      courseId: data.courseId.present ? data.courseId.value : this.courseId,
      title: data.title.present ? data.title.value : this.title,
      lessonCount: data.lessonCount.present
          ? data.lessonCount.value
          : this.lessonCount,
      assessmentCount: data.assessmentCount.present
          ? data.assessmentCount.value
          : this.assessmentCount,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      isLeaf: data.isLeaf.present ? data.isLeaf.value : this.isLeaf,
      isChaptersSynced: data.isChaptersSynced.present
          ? data.isChaptersSynced.value
          : this.isChaptersSynced,
      image: data.image.present ? data.image.value : this.image,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChaptersTableData(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('title: $title, ')
          ..write('lessonCount: $lessonCount, ')
          ..write('assessmentCount: $assessmentCount, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('parentId: $parentId, ')
          ..write('isLeaf: $isLeaf, ')
          ..write('isChaptersSynced: $isChaptersSynced, ')
          ..write('image: $image')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    courseId,
    title,
    lessonCount,
    assessmentCount,
    orderIndex,
    parentId,
    isLeaf,
    isChaptersSynced,
    image,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChaptersTableData &&
          other.id == this.id &&
          other.courseId == this.courseId &&
          other.title == this.title &&
          other.lessonCount == this.lessonCount &&
          other.assessmentCount == this.assessmentCount &&
          other.orderIndex == this.orderIndex &&
          other.parentId == this.parentId &&
          other.isLeaf == this.isLeaf &&
          other.isChaptersSynced == this.isChaptersSynced &&
          other.image == this.image);
}

class ChaptersTableCompanion extends UpdateCompanion<ChaptersTableData> {
  final Value<String> id;
  final Value<String> courseId;
  final Value<String> title;
  final Value<int> lessonCount;
  final Value<int> assessmentCount;
  final Value<int> orderIndex;
  final Value<String?> parentId;
  final Value<bool> isLeaf;
  final Value<bool> isChaptersSynced;
  final Value<String?> image;
  final Value<int> rowid;
  const ChaptersTableCompanion({
    this.id = const Value.absent(),
    this.courseId = const Value.absent(),
    this.title = const Value.absent(),
    this.lessonCount = const Value.absent(),
    this.assessmentCount = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.parentId = const Value.absent(),
    this.isLeaf = const Value.absent(),
    this.isChaptersSynced = const Value.absent(),
    this.image = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChaptersTableCompanion.insert({
    required String id,
    required String courseId,
    required String title,
    required int lessonCount,
    required int assessmentCount,
    required int orderIndex,
    this.parentId = const Value.absent(),
    this.isLeaf = const Value.absent(),
    this.isChaptersSynced = const Value.absent(),
    this.image = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       courseId = Value(courseId),
       title = Value(title),
       lessonCount = Value(lessonCount),
       assessmentCount = Value(assessmentCount),
       orderIndex = Value(orderIndex);
  static Insertable<ChaptersTableData> custom({
    Expression<String>? id,
    Expression<String>? courseId,
    Expression<String>? title,
    Expression<int>? lessonCount,
    Expression<int>? assessmentCount,
    Expression<int>? orderIndex,
    Expression<String>? parentId,
    Expression<bool>? isLeaf,
    Expression<bool>? isChaptersSynced,
    Expression<String>? image,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (courseId != null) 'course_id': courseId,
      if (title != null) 'title': title,
      if (lessonCount != null) 'lesson_count': lessonCount,
      if (assessmentCount != null) 'assessment_count': assessmentCount,
      if (orderIndex != null) 'order_index': orderIndex,
      if (parentId != null) 'parent_id': parentId,
      if (isLeaf != null) 'is_leaf': isLeaf,
      if (isChaptersSynced != null) 'is_chapters_synced': isChaptersSynced,
      if (image != null) 'image': image,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChaptersTableCompanion copyWith({
    Value<String>? id,
    Value<String>? courseId,
    Value<String>? title,
    Value<int>? lessonCount,
    Value<int>? assessmentCount,
    Value<int>? orderIndex,
    Value<String?>? parentId,
    Value<bool>? isLeaf,
    Value<bool>? isChaptersSynced,
    Value<String?>? image,
    Value<int>? rowid,
  }) {
    return ChaptersTableCompanion(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      title: title ?? this.title,
      lessonCount: lessonCount ?? this.lessonCount,
      assessmentCount: assessmentCount ?? this.assessmentCount,
      orderIndex: orderIndex ?? this.orderIndex,
      parentId: parentId ?? this.parentId,
      isLeaf: isLeaf ?? this.isLeaf,
      isChaptersSynced: isChaptersSynced ?? this.isChaptersSynced,
      image: image ?? this.image,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (courseId.present) {
      map['course_id'] = Variable<String>(courseId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (lessonCount.present) {
      map['lesson_count'] = Variable<int>(lessonCount.value);
    }
    if (assessmentCount.present) {
      map['assessment_count'] = Variable<int>(assessmentCount.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (isLeaf.present) {
      map['is_leaf'] = Variable<bool>(isLeaf.value);
    }
    if (isChaptersSynced.present) {
      map['is_chapters_synced'] = Variable<bool>(isChaptersSynced.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChaptersTableCompanion(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('title: $title, ')
          ..write('lessonCount: $lessonCount, ')
          ..write('assessmentCount: $assessmentCount, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('parentId: $parentId, ')
          ..write('isLeaf: $isLeaf, ')
          ..write('isChaptersSynced: $isChaptersSynced, ')
          ..write('image: $image, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LessonsTableTable extends LessonsTable
    with TableInfo<$LessonsTableTable, LessonsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<String> chapterId = GeneratedColumn<String>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courseIdMeta = const VerificationMeta(
    'courseId',
  );
  @override
  late final GeneratedColumn<String> courseId = GeneratedColumn<String>(
    'course_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ancestorChapterIdsMeta =
      const VerificationMeta('ancestorChapterIds');
  @override
  late final GeneratedColumn<String> ancestorChapterIds =
      GeneratedColumn<String>(
        'ancestor_chapter_ids',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMeta = const VerificationMeta(
    'duration',
  );
  @override
  late final GeneratedColumn<String> duration = GeneratedColumn<String>(
    'duration',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressStatusMeta = const VerificationMeta(
    'progressStatus',
  );
  @override
  late final GeneratedColumn<String> progressStatus = GeneratedColumn<String>(
    'progress_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('notStarted'),
  );
  static const VerificationMeta _isLockedMeta = const VerificationMeta(
    'isLocked',
  );
  @override
  late final GeneratedColumn<bool> isLocked = GeneratedColumn<bool>(
    'is_locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterTitleMeta = const VerificationMeta(
    'chapterTitle',
  );
  @override
  late final GeneratedColumn<String> chapterTitle = GeneratedColumn<String>(
    'chapter_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentUrlMeta = const VerificationMeta(
    'contentUrl',
  );
  @override
  late final GeneratedColumn<String> contentUrl = GeneratedColumn<String>(
    'content_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subtitleMeta = const VerificationMeta(
    'subtitle',
  );
  @override
  late final GeneratedColumn<String> subtitle = GeneratedColumn<String>(
    'subtitle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subjectNameMeta = const VerificationMeta(
    'subjectName',
  );
  @override
  late final GeneratedColumn<String> subjectName = GeneratedColumn<String>(
    'subject_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subjectIndexMeta = const VerificationMeta(
    'subjectIndex',
  );
  @override
  late final GeneratedColumn<int> subjectIndex = GeneratedColumn<int>(
    'subject_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lessonNumberMeta = const VerificationMeta(
    'lessonNumber',
  );
  @override
  late final GeneratedColumn<int> lessonNumber = GeneratedColumn<int>(
    'lesson_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalLessonsMeta = const VerificationMeta(
    'totalLessons',
  );
  @override
  late final GeneratedColumn<int> totalLessons = GeneratedColumn<int>(
    'total_lessons',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookmarkIdMeta = const VerificationMeta(
    'bookmarkId',
  );
  @override
  late final GeneratedColumn<int> bookmarkId = GeneratedColumn<int>(
    'bookmark_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isRunningMeta = const VerificationMeta(
    'isRunning',
  );
  @override
  late final GeneratedColumn<bool> isRunning = GeneratedColumn<bool>(
    'is_running',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_running" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isUpcomingMeta = const VerificationMeta(
    'isUpcoming',
  );
  @override
  late final GeneratedColumn<bool> isUpcoming = GeneratedColumn<bool>(
    'is_upcoming',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_upcoming" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hasAttemptsMeta = const VerificationMeta(
    'hasAttempts',
  );
  @override
  late final GeneratedColumn<bool> hasAttempts = GeneratedColumn<bool>(
    'has_attempts',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_attempts" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextContentIdMeta = const VerificationMeta(
    'nextContentId',
  );
  @override
  late final GeneratedColumn<String> nextContentId = GeneratedColumn<String>(
    'next_content_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previousContentIdMeta = const VerificationMeta(
    'previousContentId',
  );
  @override
  late final GeneratedColumn<String> previousContentId =
      GeneratedColumn<String>(
        'previous_content_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _htmlContentMeta = const VerificationMeta(
    'htmlContent',
  );
  @override
  late final GeneratedColumn<String> htmlContent = GeneratedColumn<String>(
    'html_content',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chatEmbedUrlMeta = const VerificationMeta(
    'chatEmbedUrl',
  );
  @override
  late final GeneratedColumn<String> chatEmbedUrl = GeneratedColumn<String>(
    'chat_embed_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _streamStatusMeta = const VerificationMeta(
    'streamStatus',
  );
  @override
  late final GeneratedColumn<String> streamStatus = GeneratedColumn<String>(
    'stream_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _showRecordedVideoMeta = const VerificationMeta(
    'showRecordedVideo',
  );
  @override
  late final GeneratedColumn<bool> showRecordedVideo = GeneratedColumn<bool>(
    'show_recorded_video',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("show_recorded_video" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _liveStreamProviderMeta =
      const VerificationMeta('liveStreamProvider');
  @override
  late final GeneratedColumn<String> liveStreamProvider =
      GeneratedColumn<String>(
        'live_stream_provider',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isDetailFetchedMeta = const VerificationMeta(
    'isDetailFetched',
  );
  @override
  late final GeneratedColumn<bool> isDetailFetched = GeneratedColumn<bool>(
    'is_detail_fetched',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_detail_fetched" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _conferenceIdMeta = const VerificationMeta(
    'conferenceId',
  );
  @override
  late final GeneratedColumn<String> conferenceId = GeneratedColumn<String>(
    'conference_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _passwordMeta = const VerificationMeta(
    'password',
  );
  @override
  late final GeneratedColumn<String> password = GeneratedColumn<String>(
    'password',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accessTokenMeta = const VerificationMeta(
    'accessToken',
  );
  @override
  late final GeneratedColumn<String> accessToken = GeneratedColumn<String>(
    'access_token',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isScheduledMeta = const VerificationMeta(
    'isScheduled',
  );
  @override
  late final GeneratedColumn<bool> isScheduled = GeneratedColumn<bool>(
    'is_scheduled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_scheduled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _scheduledMessageMeta = const VerificationMeta(
    'scheduledMessage',
  );
  @override
  late final GeneratedColumn<String> scheduledMessage = GeneratedColumn<String>(
    'scheduled_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptsUrlMeta = const VerificationMeta(
    'attemptsUrl',
  );
  @override
  late final GeneratedColumn<String> attemptsUrl = GeneratedColumn<String>(
    'attempts_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _examMetadataJsonMeta = const VerificationMeta(
    'examMetadataJson',
  );
  @override
  late final GeneratedColumn<String> examMetadataJson = GeneratedColumn<String>(
    'exam_metadata_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enableTranscriptMeta = const VerificationMeta(
    'enableTranscript',
  );
  @override
  late final GeneratedColumn<bool> enableTranscript = GeneratedColumn<bool>(
    'enable_transcript',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enable_transcript" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _videoSubtitleUrlMeta = const VerificationMeta(
    'videoSubtitleUrl',
  );
  @override
  late final GeneratedColumn<String> videoSubtitleUrl = GeneratedColumn<String>(
    'video_subtitle_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isAiEnabledMeta = const VerificationMeta(
    'isAiEnabled',
  );
  @override
  late final GeneratedColumn<bool> isAiEnabled = GeneratedColumn<bool>(
    'is_ai_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_ai_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _canEnableLearnlensAiMeta =
      const VerificationMeta('canEnableLearnlensAi');
  @override
  late final GeneratedColumn<bool> canEnableLearnlensAi = GeneratedColumn<bool>(
    'can_enable_learnlens_ai',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("can_enable_learnlens_ai" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _learnlensAssetIdMeta = const VerificationMeta(
    'learnlensAssetId',
  );
  @override
  late final GeneratedColumn<String> learnlensAssetId = GeneratedColumn<String>(
    'learnlens_asset_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _learnlensAssetStatusMeta =
      const VerificationMeta('learnlensAssetStatus');
  @override
  late final GeneratedColumn<String> learnlensAssetStatus =
      GeneratedColumn<String>(
        'learnlens_asset_status',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _aiNotesUrlMeta = const VerificationMeta(
    'aiNotesUrl',
  );
  @override
  late final GeneratedColumn<String> aiNotesUrl = GeneratedColumn<String>(
    'ai_notes_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastWatchedDurationMeta =
      const VerificationMeta('lastWatchedDuration');
  @override
  late final GeneratedColumn<String> lastWatchedDuration =
      GeneratedColumn<String>(
        'last_watched_duration',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<String> start = GeneratedColumn<String>(
    'start',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endMeta = const VerificationMeta('end');
  @override
  late final GeneratedColumn<String> end = GeneratedColumn<String>(
    'end',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hasEndedMeta = const VerificationMeta(
    'hasEnded',
  );
  @override
  late final GeneratedColumn<bool> hasEnded = GeneratedColumn<bool>(
    'has_ended',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_ended" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _allowDownloadMeta = const VerificationMeta(
    'allowDownload',
  );
  @override
  late final GeneratedColumn<bool> allowDownload = GeneratedColumn<bool>(
    'allow_download',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allow_download" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _watermarkBeforeDownloadMeta =
      const VerificationMeta('watermarkBeforeDownload');
  @override
  late final GeneratedColumn<bool> watermarkBeforeDownload =
      GeneratedColumn<bool>(
        'watermark_before_download',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("watermark_before_download" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _transcodingStatusMeta = const VerificationMeta(
    'transcodingStatus',
  );
  @override
  late final GeneratedColumn<String> transcodingStatus =
      GeneratedColumn<String>(
        'transcoding_status',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    chapterId,
    courseId,
    ancestorChapterIds,
    title,
    type,
    duration,
    progressStatus,
    isLocked,
    orderIndex,
    chapterTitle,
    uuid,
    contentUrl,
    subtitle,
    subjectName,
    subjectIndex,
    lessonNumber,
    totalLessons,
    bookmarkId,
    isRunning,
    isUpcoming,
    hasAttempts,
    image,
    nextContentId,
    previousContentId,
    htmlContent,
    chatEmbedUrl,
    streamStatus,
    showRecordedVideo,
    liveStreamProvider,
    isDetailFetched,
    conferenceId,
    password,
    accessToken,
    isScheduled,
    scheduledMessage,
    attemptsUrl,
    slug,
    description,
    examMetadataJson,
    enableTranscript,
    videoSubtitleUrl,
    isAiEnabled,
    canEnableLearnlensAi,
    learnlensAssetId,
    learnlensAssetStatus,
    aiNotesUrl,
    lastWatchedDuration,
    start,
    end,
    hasEnded,
    allowDownload,
    watermarkBeforeDownload,
    transcodingStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lessons_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<LessonsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('course_id')) {
      context.handle(
        _courseIdMeta,
        courseId.isAcceptableOrUnknown(data['course_id']!, _courseIdMeta),
      );
    }
    if (data.containsKey('ancestor_chapter_ids')) {
      context.handle(
        _ancestorChapterIdsMeta,
        ancestorChapterIds.isAcceptableOrUnknown(
          data['ancestor_chapter_ids']!,
          _ancestorChapterIdsMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('duration')) {
      context.handle(
        _durationMeta,
        duration.isAcceptableOrUnknown(data['duration']!, _durationMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMeta);
    }
    if (data.containsKey('progress_status')) {
      context.handle(
        _progressStatusMeta,
        progressStatus.isAcceptableOrUnknown(
          data['progress_status']!,
          _progressStatusMeta,
        ),
      );
    }
    if (data.containsKey('is_locked')) {
      context.handle(
        _isLockedMeta,
        isLocked.isAcceptableOrUnknown(data['is_locked']!, _isLockedMeta),
      );
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIndexMeta);
    }
    if (data.containsKey('chapter_title')) {
      context.handle(
        _chapterTitleMeta,
        chapterTitle.isAcceptableOrUnknown(
          data['chapter_title']!,
          _chapterTitleMeta,
        ),
      );
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    }
    if (data.containsKey('content_url')) {
      context.handle(
        _contentUrlMeta,
        contentUrl.isAcceptableOrUnknown(data['content_url']!, _contentUrlMeta),
      );
    }
    if (data.containsKey('subtitle')) {
      context.handle(
        _subtitleMeta,
        subtitle.isAcceptableOrUnknown(data['subtitle']!, _subtitleMeta),
      );
    }
    if (data.containsKey('subject_name')) {
      context.handle(
        _subjectNameMeta,
        subjectName.isAcceptableOrUnknown(
          data['subject_name']!,
          _subjectNameMeta,
        ),
      );
    }
    if (data.containsKey('subject_index')) {
      context.handle(
        _subjectIndexMeta,
        subjectIndex.isAcceptableOrUnknown(
          data['subject_index']!,
          _subjectIndexMeta,
        ),
      );
    }
    if (data.containsKey('lesson_number')) {
      context.handle(
        _lessonNumberMeta,
        lessonNumber.isAcceptableOrUnknown(
          data['lesson_number']!,
          _lessonNumberMeta,
        ),
      );
    }
    if (data.containsKey('total_lessons')) {
      context.handle(
        _totalLessonsMeta,
        totalLessons.isAcceptableOrUnknown(
          data['total_lessons']!,
          _totalLessonsMeta,
        ),
      );
    }
    if (data.containsKey('bookmark_id')) {
      context.handle(
        _bookmarkIdMeta,
        bookmarkId.isAcceptableOrUnknown(data['bookmark_id']!, _bookmarkIdMeta),
      );
    }
    if (data.containsKey('is_running')) {
      context.handle(
        _isRunningMeta,
        isRunning.isAcceptableOrUnknown(data['is_running']!, _isRunningMeta),
      );
    }
    if (data.containsKey('is_upcoming')) {
      context.handle(
        _isUpcomingMeta,
        isUpcoming.isAcceptableOrUnknown(data['is_upcoming']!, _isUpcomingMeta),
      );
    }
    if (data.containsKey('has_attempts')) {
      context.handle(
        _hasAttemptsMeta,
        hasAttempts.isAcceptableOrUnknown(
          data['has_attempts']!,
          _hasAttemptsMeta,
        ),
      );
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    }
    if (data.containsKey('next_content_id')) {
      context.handle(
        _nextContentIdMeta,
        nextContentId.isAcceptableOrUnknown(
          data['next_content_id']!,
          _nextContentIdMeta,
        ),
      );
    }
    if (data.containsKey('previous_content_id')) {
      context.handle(
        _previousContentIdMeta,
        previousContentId.isAcceptableOrUnknown(
          data['previous_content_id']!,
          _previousContentIdMeta,
        ),
      );
    }
    if (data.containsKey('html_content')) {
      context.handle(
        _htmlContentMeta,
        htmlContent.isAcceptableOrUnknown(
          data['html_content']!,
          _htmlContentMeta,
        ),
      );
    }
    if (data.containsKey('chat_embed_url')) {
      context.handle(
        _chatEmbedUrlMeta,
        chatEmbedUrl.isAcceptableOrUnknown(
          data['chat_embed_url']!,
          _chatEmbedUrlMeta,
        ),
      );
    }
    if (data.containsKey('stream_status')) {
      context.handle(
        _streamStatusMeta,
        streamStatus.isAcceptableOrUnknown(
          data['stream_status']!,
          _streamStatusMeta,
        ),
      );
    }
    if (data.containsKey('show_recorded_video')) {
      context.handle(
        _showRecordedVideoMeta,
        showRecordedVideo.isAcceptableOrUnknown(
          data['show_recorded_video']!,
          _showRecordedVideoMeta,
        ),
      );
    }
    if (data.containsKey('live_stream_provider')) {
      context.handle(
        _liveStreamProviderMeta,
        liveStreamProvider.isAcceptableOrUnknown(
          data['live_stream_provider']!,
          _liveStreamProviderMeta,
        ),
      );
    }
    if (data.containsKey('is_detail_fetched')) {
      context.handle(
        _isDetailFetchedMeta,
        isDetailFetched.isAcceptableOrUnknown(
          data['is_detail_fetched']!,
          _isDetailFetchedMeta,
        ),
      );
    }
    if (data.containsKey('conference_id')) {
      context.handle(
        _conferenceIdMeta,
        conferenceId.isAcceptableOrUnknown(
          data['conference_id']!,
          _conferenceIdMeta,
        ),
      );
    }
    if (data.containsKey('password')) {
      context.handle(
        _passwordMeta,
        password.isAcceptableOrUnknown(data['password']!, _passwordMeta),
      );
    }
    if (data.containsKey('access_token')) {
      context.handle(
        _accessTokenMeta,
        accessToken.isAcceptableOrUnknown(
          data['access_token']!,
          _accessTokenMeta,
        ),
      );
    }
    if (data.containsKey('is_scheduled')) {
      context.handle(
        _isScheduledMeta,
        isScheduled.isAcceptableOrUnknown(
          data['is_scheduled']!,
          _isScheduledMeta,
        ),
      );
    }
    if (data.containsKey('scheduled_message')) {
      context.handle(
        _scheduledMessageMeta,
        scheduledMessage.isAcceptableOrUnknown(
          data['scheduled_message']!,
          _scheduledMessageMeta,
        ),
      );
    }
    if (data.containsKey('attempts_url')) {
      context.handle(
        _attemptsUrlMeta,
        attemptsUrl.isAcceptableOrUnknown(
          data['attempts_url']!,
          _attemptsUrlMeta,
        ),
      );
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('exam_metadata_json')) {
      context.handle(
        _examMetadataJsonMeta,
        examMetadataJson.isAcceptableOrUnknown(
          data['exam_metadata_json']!,
          _examMetadataJsonMeta,
        ),
      );
    }
    if (data.containsKey('enable_transcript')) {
      context.handle(
        _enableTranscriptMeta,
        enableTranscript.isAcceptableOrUnknown(
          data['enable_transcript']!,
          _enableTranscriptMeta,
        ),
      );
    }
    if (data.containsKey('video_subtitle_url')) {
      context.handle(
        _videoSubtitleUrlMeta,
        videoSubtitleUrl.isAcceptableOrUnknown(
          data['video_subtitle_url']!,
          _videoSubtitleUrlMeta,
        ),
      );
    }
    if (data.containsKey('is_ai_enabled')) {
      context.handle(
        _isAiEnabledMeta,
        isAiEnabled.isAcceptableOrUnknown(
          data['is_ai_enabled']!,
          _isAiEnabledMeta,
        ),
      );
    }
    if (data.containsKey('can_enable_learnlens_ai')) {
      context.handle(
        _canEnableLearnlensAiMeta,
        canEnableLearnlensAi.isAcceptableOrUnknown(
          data['can_enable_learnlens_ai']!,
          _canEnableLearnlensAiMeta,
        ),
      );
    }
    if (data.containsKey('learnlens_asset_id')) {
      context.handle(
        _learnlensAssetIdMeta,
        learnlensAssetId.isAcceptableOrUnknown(
          data['learnlens_asset_id']!,
          _learnlensAssetIdMeta,
        ),
      );
    }
    if (data.containsKey('learnlens_asset_status')) {
      context.handle(
        _learnlensAssetStatusMeta,
        learnlensAssetStatus.isAcceptableOrUnknown(
          data['learnlens_asset_status']!,
          _learnlensAssetStatusMeta,
        ),
      );
    }
    if (data.containsKey('ai_notes_url')) {
      context.handle(
        _aiNotesUrlMeta,
        aiNotesUrl.isAcceptableOrUnknown(
          data['ai_notes_url']!,
          _aiNotesUrlMeta,
        ),
      );
    }
    if (data.containsKey('last_watched_duration')) {
      context.handle(
        _lastWatchedDurationMeta,
        lastWatchedDuration.isAcceptableOrUnknown(
          data['last_watched_duration']!,
          _lastWatchedDurationMeta,
        ),
      );
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    }
    if (data.containsKey('end')) {
      context.handle(
        _endMeta,
        end.isAcceptableOrUnknown(data['end']!, _endMeta),
      );
    }
    if (data.containsKey('has_ended')) {
      context.handle(
        _hasEndedMeta,
        hasEnded.isAcceptableOrUnknown(data['has_ended']!, _hasEndedMeta),
      );
    }
    if (data.containsKey('allow_download')) {
      context.handle(
        _allowDownloadMeta,
        allowDownload.isAcceptableOrUnknown(
          data['allow_download']!,
          _allowDownloadMeta,
        ),
      );
    }
    if (data.containsKey('watermark_before_download')) {
      context.handle(
        _watermarkBeforeDownloadMeta,
        watermarkBeforeDownload.isAcceptableOrUnknown(
          data['watermark_before_download']!,
          _watermarkBeforeDownloadMeta,
        ),
      );
    }
    if (data.containsKey('transcoding_status')) {
      context.handle(
        _transcodingStatusMeta,
        transcodingStatus.isAcceptableOrUnknown(
          data['transcoding_status']!,
          _transcodingStatusMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LessonsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LessonsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_id'],
      )!,
      courseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_id'],
      ),
      ancestorChapterIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ancestor_chapter_ids'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      duration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}duration'],
      )!,
      progressStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}progress_status'],
      )!,
      isLocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_locked'],
      )!,
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
      chapterTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_title'],
      ),
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      ),
      contentUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_url'],
      ),
      subtitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subtitle'],
      ),
      subjectName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject_name'],
      ),
      subjectIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subject_index'],
      ),
      lessonNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_number'],
      ),
      totalLessons: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_lessons'],
      ),
      bookmarkId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bookmark_id'],
      ),
      isRunning: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_running'],
      )!,
      isUpcoming: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_upcoming'],
      )!,
      hasAttempts: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_attempts'],
      )!,
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      ),
      nextContentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}next_content_id'],
      ),
      previousContentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}previous_content_id'],
      ),
      htmlContent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}html_content'],
      ),
      chatEmbedUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chat_embed_url'],
      ),
      streamStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stream_status'],
      ),
      showRecordedVideo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}show_recorded_video'],
      )!,
      liveStreamProvider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}live_stream_provider'],
      ),
      isDetailFetched: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_detail_fetched'],
      )!,
      conferenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conference_id'],
      ),
      password: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password'],
      ),
      accessToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access_token'],
      ),
      isScheduled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_scheduled'],
      )!,
      scheduledMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scheduled_message'],
      ),
      attemptsUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attempts_url'],
      ),
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      examMetadataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_metadata_json'],
      ),
      enableTranscript: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enable_transcript'],
      )!,
      videoSubtitleUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_subtitle_url'],
      ),
      isAiEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_ai_enabled'],
      )!,
      canEnableLearnlensAi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}can_enable_learnlens_ai'],
      )!,
      learnlensAssetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}learnlens_asset_id'],
      ),
      learnlensAssetStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}learnlens_asset_status'],
      ),
      aiNotesUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_notes_url'],
      ),
      lastWatchedDuration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_watched_duration'],
      ),
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start'],
      ),
      end: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end'],
      ),
      hasEnded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_ended'],
      )!,
      allowDownload: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allow_download'],
      )!,
      watermarkBeforeDownload: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}watermark_before_download'],
      )!,
      transcodingStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transcoding_status'],
      ),
    );
  }

  @override
  $LessonsTableTable createAlias(String alias) {
    return $LessonsTableTable(attachedDatabase, alias);
  }
}

class LessonsTableData extends DataClass
    implements Insertable<LessonsTableData> {
  final String id;
  final String chapterId;
  final String? courseId;
  final String? ancestorChapterIds;
  final String title;

  /// Stored as string: 'video' | 'pdf' | 'assessment' | 'test'
  final String type;
  final String duration;

  /// Stored as string: 'notStarted' | 'inProgress' | 'completed'
  final String progressStatus;
  final bool isLocked;
  final int orderIndex;
  final String? chapterTitle;
  final String? uuid;
  final String? contentUrl;
  final String? subtitle;
  final String? subjectName;
  final int? subjectIndex;
  final int? lessonNumber;
  final int? totalLessons;
  final int? bookmarkId;
  final bool isRunning;
  final bool isUpcoming;
  final bool hasAttempts;
  final String? image;
  final String? nextContentId;
  final String? previousContentId;
  final String? htmlContent;
  final String? chatEmbedUrl;
  final String? streamStatus;
  final bool showRecordedVideo;
  final String? liveStreamProvider;
  final bool isDetailFetched;
  final String? conferenceId;
  final String? password;
  final String? accessToken;
  final bool isScheduled;
  final String? scheduledMessage;
  final String? attemptsUrl;
  final String? slug;
  final String? description;
  final String? examMetadataJson;
  final bool enableTranscript;
  final String? videoSubtitleUrl;
  final bool isAiEnabled;
  final bool canEnableLearnlensAi;
  final String? learnlensAssetId;
  final String? learnlensAssetStatus;
  final String? aiNotesUrl;
  final String? lastWatchedDuration;
  final String? start;
  final String? end;
  final bool hasEnded;
  final bool allowDownload;
  final bool watermarkBeforeDownload;
  final String? transcodingStatus;
  const LessonsTableData({
    required this.id,
    required this.chapterId,
    this.courseId,
    this.ancestorChapterIds,
    required this.title,
    required this.type,
    required this.duration,
    required this.progressStatus,
    required this.isLocked,
    required this.orderIndex,
    this.chapterTitle,
    this.uuid,
    this.contentUrl,
    this.subtitle,
    this.subjectName,
    this.subjectIndex,
    this.lessonNumber,
    this.totalLessons,
    this.bookmarkId,
    required this.isRunning,
    required this.isUpcoming,
    required this.hasAttempts,
    this.image,
    this.nextContentId,
    this.previousContentId,
    this.htmlContent,
    this.chatEmbedUrl,
    this.streamStatus,
    required this.showRecordedVideo,
    this.liveStreamProvider,
    required this.isDetailFetched,
    this.conferenceId,
    this.password,
    this.accessToken,
    required this.isScheduled,
    this.scheduledMessage,
    this.attemptsUrl,
    this.slug,
    this.description,
    this.examMetadataJson,
    required this.enableTranscript,
    this.videoSubtitleUrl,
    required this.isAiEnabled,
    required this.canEnableLearnlensAi,
    this.learnlensAssetId,
    this.learnlensAssetStatus,
    this.aiNotesUrl,
    this.lastWatchedDuration,
    this.start,
    this.end,
    required this.hasEnded,
    required this.allowDownload,
    required this.watermarkBeforeDownload,
    this.transcodingStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['chapter_id'] = Variable<String>(chapterId);
    if (!nullToAbsent || courseId != null) {
      map['course_id'] = Variable<String>(courseId);
    }
    if (!nullToAbsent || ancestorChapterIds != null) {
      map['ancestor_chapter_ids'] = Variable<String>(ancestorChapterIds);
    }
    map['title'] = Variable<String>(title);
    map['type'] = Variable<String>(type);
    map['duration'] = Variable<String>(duration);
    map['progress_status'] = Variable<String>(progressStatus);
    map['is_locked'] = Variable<bool>(isLocked);
    map['order_index'] = Variable<int>(orderIndex);
    if (!nullToAbsent || chapterTitle != null) {
      map['chapter_title'] = Variable<String>(chapterTitle);
    }
    if (!nullToAbsent || uuid != null) {
      map['uuid'] = Variable<String>(uuid);
    }
    if (!nullToAbsent || contentUrl != null) {
      map['content_url'] = Variable<String>(contentUrl);
    }
    if (!nullToAbsent || subtitle != null) {
      map['subtitle'] = Variable<String>(subtitle);
    }
    if (!nullToAbsent || subjectName != null) {
      map['subject_name'] = Variable<String>(subjectName);
    }
    if (!nullToAbsent || subjectIndex != null) {
      map['subject_index'] = Variable<int>(subjectIndex);
    }
    if (!nullToAbsent || lessonNumber != null) {
      map['lesson_number'] = Variable<int>(lessonNumber);
    }
    if (!nullToAbsent || totalLessons != null) {
      map['total_lessons'] = Variable<int>(totalLessons);
    }
    if (!nullToAbsent || bookmarkId != null) {
      map['bookmark_id'] = Variable<int>(bookmarkId);
    }
    map['is_running'] = Variable<bool>(isRunning);
    map['is_upcoming'] = Variable<bool>(isUpcoming);
    map['has_attempts'] = Variable<bool>(hasAttempts);
    if (!nullToAbsent || image != null) {
      map['image'] = Variable<String>(image);
    }
    if (!nullToAbsent || nextContentId != null) {
      map['next_content_id'] = Variable<String>(nextContentId);
    }
    if (!nullToAbsent || previousContentId != null) {
      map['previous_content_id'] = Variable<String>(previousContentId);
    }
    if (!nullToAbsent || htmlContent != null) {
      map['html_content'] = Variable<String>(htmlContent);
    }
    if (!nullToAbsent || chatEmbedUrl != null) {
      map['chat_embed_url'] = Variable<String>(chatEmbedUrl);
    }
    if (!nullToAbsent || streamStatus != null) {
      map['stream_status'] = Variable<String>(streamStatus);
    }
    map['show_recorded_video'] = Variable<bool>(showRecordedVideo);
    if (!nullToAbsent || liveStreamProvider != null) {
      map['live_stream_provider'] = Variable<String>(liveStreamProvider);
    }
    map['is_detail_fetched'] = Variable<bool>(isDetailFetched);
    if (!nullToAbsent || conferenceId != null) {
      map['conference_id'] = Variable<String>(conferenceId);
    }
    if (!nullToAbsent || password != null) {
      map['password'] = Variable<String>(password);
    }
    if (!nullToAbsent || accessToken != null) {
      map['access_token'] = Variable<String>(accessToken);
    }
    map['is_scheduled'] = Variable<bool>(isScheduled);
    if (!nullToAbsent || scheduledMessage != null) {
      map['scheduled_message'] = Variable<String>(scheduledMessage);
    }
    if (!nullToAbsent || attemptsUrl != null) {
      map['attempts_url'] = Variable<String>(attemptsUrl);
    }
    if (!nullToAbsent || slug != null) {
      map['slug'] = Variable<String>(slug);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || examMetadataJson != null) {
      map['exam_metadata_json'] = Variable<String>(examMetadataJson);
    }
    map['enable_transcript'] = Variable<bool>(enableTranscript);
    if (!nullToAbsent || videoSubtitleUrl != null) {
      map['video_subtitle_url'] = Variable<String>(videoSubtitleUrl);
    }
    map['is_ai_enabled'] = Variable<bool>(isAiEnabled);
    map['can_enable_learnlens_ai'] = Variable<bool>(canEnableLearnlensAi);
    if (!nullToAbsent || learnlensAssetId != null) {
      map['learnlens_asset_id'] = Variable<String>(learnlensAssetId);
    }
    if (!nullToAbsent || learnlensAssetStatus != null) {
      map['learnlens_asset_status'] = Variable<String>(learnlensAssetStatus);
    }
    if (!nullToAbsent || aiNotesUrl != null) {
      map['ai_notes_url'] = Variable<String>(aiNotesUrl);
    }
    if (!nullToAbsent || lastWatchedDuration != null) {
      map['last_watched_duration'] = Variable<String>(lastWatchedDuration);
    }
    if (!nullToAbsent || start != null) {
      map['start'] = Variable<String>(start);
    }
    if (!nullToAbsent || end != null) {
      map['end'] = Variable<String>(end);
    }
    map['has_ended'] = Variable<bool>(hasEnded);
    map['allow_download'] = Variable<bool>(allowDownload);
    map['watermark_before_download'] = Variable<bool>(watermarkBeforeDownload);
    if (!nullToAbsent || transcodingStatus != null) {
      map['transcoding_status'] = Variable<String>(transcodingStatus);
    }
    return map;
  }

  LessonsTableCompanion toCompanion(bool nullToAbsent) {
    return LessonsTableCompanion(
      id: Value(id),
      chapterId: Value(chapterId),
      courseId: courseId == null && nullToAbsent
          ? const Value.absent()
          : Value(courseId),
      ancestorChapterIds: ancestorChapterIds == null && nullToAbsent
          ? const Value.absent()
          : Value(ancestorChapterIds),
      title: Value(title),
      type: Value(type),
      duration: Value(duration),
      progressStatus: Value(progressStatus),
      isLocked: Value(isLocked),
      orderIndex: Value(orderIndex),
      chapterTitle: chapterTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterTitle),
      uuid: uuid == null && nullToAbsent ? const Value.absent() : Value(uuid),
      contentUrl: contentUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(contentUrl),
      subtitle: subtitle == null && nullToAbsent
          ? const Value.absent()
          : Value(subtitle),
      subjectName: subjectName == null && nullToAbsent
          ? const Value.absent()
          : Value(subjectName),
      subjectIndex: subjectIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(subjectIndex),
      lessonNumber: lessonNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(lessonNumber),
      totalLessons: totalLessons == null && nullToAbsent
          ? const Value.absent()
          : Value(totalLessons),
      bookmarkId: bookmarkId == null && nullToAbsent
          ? const Value.absent()
          : Value(bookmarkId),
      isRunning: Value(isRunning),
      isUpcoming: Value(isUpcoming),
      hasAttempts: Value(hasAttempts),
      image: image == null && nullToAbsent
          ? const Value.absent()
          : Value(image),
      nextContentId: nextContentId == null && nullToAbsent
          ? const Value.absent()
          : Value(nextContentId),
      previousContentId: previousContentId == null && nullToAbsent
          ? const Value.absent()
          : Value(previousContentId),
      htmlContent: htmlContent == null && nullToAbsent
          ? const Value.absent()
          : Value(htmlContent),
      chatEmbedUrl: chatEmbedUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(chatEmbedUrl),
      streamStatus: streamStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(streamStatus),
      showRecordedVideo: Value(showRecordedVideo),
      liveStreamProvider: liveStreamProvider == null && nullToAbsent
          ? const Value.absent()
          : Value(liveStreamProvider),
      isDetailFetched: Value(isDetailFetched),
      conferenceId: conferenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(conferenceId),
      password: password == null && nullToAbsent
          ? const Value.absent()
          : Value(password),
      accessToken: accessToken == null && nullToAbsent
          ? const Value.absent()
          : Value(accessToken),
      isScheduled: Value(isScheduled),
      scheduledMessage: scheduledMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(scheduledMessage),
      attemptsUrl: attemptsUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(attemptsUrl),
      slug: slug == null && nullToAbsent ? const Value.absent() : Value(slug),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      examMetadataJson: examMetadataJson == null && nullToAbsent
          ? const Value.absent()
          : Value(examMetadataJson),
      enableTranscript: Value(enableTranscript),
      videoSubtitleUrl: videoSubtitleUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(videoSubtitleUrl),
      isAiEnabled: Value(isAiEnabled),
      canEnableLearnlensAi: Value(canEnableLearnlensAi),
      learnlensAssetId: learnlensAssetId == null && nullToAbsent
          ? const Value.absent()
          : Value(learnlensAssetId),
      learnlensAssetStatus: learnlensAssetStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(learnlensAssetStatus),
      aiNotesUrl: aiNotesUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(aiNotesUrl),
      lastWatchedDuration: lastWatchedDuration == null && nullToAbsent
          ? const Value.absent()
          : Value(lastWatchedDuration),
      start: start == null && nullToAbsent
          ? const Value.absent()
          : Value(start),
      end: end == null && nullToAbsent ? const Value.absent() : Value(end),
      hasEnded: Value(hasEnded),
      allowDownload: Value(allowDownload),
      watermarkBeforeDownload: Value(watermarkBeforeDownload),
      transcodingStatus: transcodingStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(transcodingStatus),
    );
  }

  factory LessonsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LessonsTableData(
      id: serializer.fromJson<String>(json['id']),
      chapterId: serializer.fromJson<String>(json['chapterId']),
      courseId: serializer.fromJson<String?>(json['courseId']),
      ancestorChapterIds: serializer.fromJson<String?>(
        json['ancestorChapterIds'],
      ),
      title: serializer.fromJson<String>(json['title']),
      type: serializer.fromJson<String>(json['type']),
      duration: serializer.fromJson<String>(json['duration']),
      progressStatus: serializer.fromJson<String>(json['progressStatus']),
      isLocked: serializer.fromJson<bool>(json['isLocked']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
      chapterTitle: serializer.fromJson<String?>(json['chapterTitle']),
      uuid: serializer.fromJson<String?>(json['uuid']),
      contentUrl: serializer.fromJson<String?>(json['contentUrl']),
      subtitle: serializer.fromJson<String?>(json['subtitle']),
      subjectName: serializer.fromJson<String?>(json['subjectName']),
      subjectIndex: serializer.fromJson<int?>(json['subjectIndex']),
      lessonNumber: serializer.fromJson<int?>(json['lessonNumber']),
      totalLessons: serializer.fromJson<int?>(json['totalLessons']),
      bookmarkId: serializer.fromJson<int?>(json['bookmarkId']),
      isRunning: serializer.fromJson<bool>(json['isRunning']),
      isUpcoming: serializer.fromJson<bool>(json['isUpcoming']),
      hasAttempts: serializer.fromJson<bool>(json['hasAttempts']),
      image: serializer.fromJson<String?>(json['image']),
      nextContentId: serializer.fromJson<String?>(json['nextContentId']),
      previousContentId: serializer.fromJson<String?>(
        json['previousContentId'],
      ),
      htmlContent: serializer.fromJson<String?>(json['htmlContent']),
      chatEmbedUrl: serializer.fromJson<String?>(json['chatEmbedUrl']),
      streamStatus: serializer.fromJson<String?>(json['streamStatus']),
      showRecordedVideo: serializer.fromJson<bool>(json['showRecordedVideo']),
      liveStreamProvider: serializer.fromJson<String?>(
        json['liveStreamProvider'],
      ),
      isDetailFetched: serializer.fromJson<bool>(json['isDetailFetched']),
      conferenceId: serializer.fromJson<String?>(json['conferenceId']),
      password: serializer.fromJson<String?>(json['password']),
      accessToken: serializer.fromJson<String?>(json['accessToken']),
      isScheduled: serializer.fromJson<bool>(json['isScheduled']),
      scheduledMessage: serializer.fromJson<String?>(json['scheduledMessage']),
      attemptsUrl: serializer.fromJson<String?>(json['attemptsUrl']),
      slug: serializer.fromJson<String?>(json['slug']),
      description: serializer.fromJson<String?>(json['description']),
      examMetadataJson: serializer.fromJson<String?>(json['examMetadataJson']),
      enableTranscript: serializer.fromJson<bool>(json['enableTranscript']),
      videoSubtitleUrl: serializer.fromJson<String?>(json['videoSubtitleUrl']),
      isAiEnabled: serializer.fromJson<bool>(json['isAiEnabled']),
      canEnableLearnlensAi: serializer.fromJson<bool>(
        json['canEnableLearnlensAi'],
      ),
      learnlensAssetId: serializer.fromJson<String?>(json['learnlensAssetId']),
      learnlensAssetStatus: serializer.fromJson<String?>(
        json['learnlensAssetStatus'],
      ),
      aiNotesUrl: serializer.fromJson<String?>(json['aiNotesUrl']),
      lastWatchedDuration: serializer.fromJson<String?>(
        json['lastWatchedDuration'],
      ),
      start: serializer.fromJson<String?>(json['start']),
      end: serializer.fromJson<String?>(json['end']),
      hasEnded: serializer.fromJson<bool>(json['hasEnded']),
      allowDownload: serializer.fromJson<bool>(json['allowDownload']),
      watermarkBeforeDownload: serializer.fromJson<bool>(
        json['watermarkBeforeDownload'],
      ),
      transcodingStatus: serializer.fromJson<String?>(
        json['transcodingStatus'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'chapterId': serializer.toJson<String>(chapterId),
      'courseId': serializer.toJson<String?>(courseId),
      'ancestorChapterIds': serializer.toJson<String?>(ancestorChapterIds),
      'title': serializer.toJson<String>(title),
      'type': serializer.toJson<String>(type),
      'duration': serializer.toJson<String>(duration),
      'progressStatus': serializer.toJson<String>(progressStatus),
      'isLocked': serializer.toJson<bool>(isLocked),
      'orderIndex': serializer.toJson<int>(orderIndex),
      'chapterTitle': serializer.toJson<String?>(chapterTitle),
      'uuid': serializer.toJson<String?>(uuid),
      'contentUrl': serializer.toJson<String?>(contentUrl),
      'subtitle': serializer.toJson<String?>(subtitle),
      'subjectName': serializer.toJson<String?>(subjectName),
      'subjectIndex': serializer.toJson<int?>(subjectIndex),
      'lessonNumber': serializer.toJson<int?>(lessonNumber),
      'totalLessons': serializer.toJson<int?>(totalLessons),
      'bookmarkId': serializer.toJson<int?>(bookmarkId),
      'isRunning': serializer.toJson<bool>(isRunning),
      'isUpcoming': serializer.toJson<bool>(isUpcoming),
      'hasAttempts': serializer.toJson<bool>(hasAttempts),
      'image': serializer.toJson<String?>(image),
      'nextContentId': serializer.toJson<String?>(nextContentId),
      'previousContentId': serializer.toJson<String?>(previousContentId),
      'htmlContent': serializer.toJson<String?>(htmlContent),
      'chatEmbedUrl': serializer.toJson<String?>(chatEmbedUrl),
      'streamStatus': serializer.toJson<String?>(streamStatus),
      'showRecordedVideo': serializer.toJson<bool>(showRecordedVideo),
      'liveStreamProvider': serializer.toJson<String?>(liveStreamProvider),
      'isDetailFetched': serializer.toJson<bool>(isDetailFetched),
      'conferenceId': serializer.toJson<String?>(conferenceId),
      'password': serializer.toJson<String?>(password),
      'accessToken': serializer.toJson<String?>(accessToken),
      'isScheduled': serializer.toJson<bool>(isScheduled),
      'scheduledMessage': serializer.toJson<String?>(scheduledMessage),
      'attemptsUrl': serializer.toJson<String?>(attemptsUrl),
      'slug': serializer.toJson<String?>(slug),
      'description': serializer.toJson<String?>(description),
      'examMetadataJson': serializer.toJson<String?>(examMetadataJson),
      'enableTranscript': serializer.toJson<bool>(enableTranscript),
      'videoSubtitleUrl': serializer.toJson<String?>(videoSubtitleUrl),
      'isAiEnabled': serializer.toJson<bool>(isAiEnabled),
      'canEnableLearnlensAi': serializer.toJson<bool>(canEnableLearnlensAi),
      'learnlensAssetId': serializer.toJson<String?>(learnlensAssetId),
      'learnlensAssetStatus': serializer.toJson<String?>(learnlensAssetStatus),
      'aiNotesUrl': serializer.toJson<String?>(aiNotesUrl),
      'lastWatchedDuration': serializer.toJson<String?>(lastWatchedDuration),
      'start': serializer.toJson<String?>(start),
      'end': serializer.toJson<String?>(end),
      'hasEnded': serializer.toJson<bool>(hasEnded),
      'allowDownload': serializer.toJson<bool>(allowDownload),
      'watermarkBeforeDownload': serializer.toJson<bool>(
        watermarkBeforeDownload,
      ),
      'transcodingStatus': serializer.toJson<String?>(transcodingStatus),
    };
  }

  LessonsTableData copyWith({
    String? id,
    String? chapterId,
    Value<String?> courseId = const Value.absent(),
    Value<String?> ancestorChapterIds = const Value.absent(),
    String? title,
    String? type,
    String? duration,
    String? progressStatus,
    bool? isLocked,
    int? orderIndex,
    Value<String?> chapterTitle = const Value.absent(),
    Value<String?> uuid = const Value.absent(),
    Value<String?> contentUrl = const Value.absent(),
    Value<String?> subtitle = const Value.absent(),
    Value<String?> subjectName = const Value.absent(),
    Value<int?> subjectIndex = const Value.absent(),
    Value<int?> lessonNumber = const Value.absent(),
    Value<int?> totalLessons = const Value.absent(),
    Value<int?> bookmarkId = const Value.absent(),
    bool? isRunning,
    bool? isUpcoming,
    bool? hasAttempts,
    Value<String?> image = const Value.absent(),
    Value<String?> nextContentId = const Value.absent(),
    Value<String?> previousContentId = const Value.absent(),
    Value<String?> htmlContent = const Value.absent(),
    Value<String?> chatEmbedUrl = const Value.absent(),
    Value<String?> streamStatus = const Value.absent(),
    bool? showRecordedVideo,
    Value<String?> liveStreamProvider = const Value.absent(),
    bool? isDetailFetched,
    Value<String?> conferenceId = const Value.absent(),
    Value<String?> password = const Value.absent(),
    Value<String?> accessToken = const Value.absent(),
    bool? isScheduled,
    Value<String?> scheduledMessage = const Value.absent(),
    Value<String?> attemptsUrl = const Value.absent(),
    Value<String?> slug = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<String?> examMetadataJson = const Value.absent(),
    bool? enableTranscript,
    Value<String?> videoSubtitleUrl = const Value.absent(),
    bool? isAiEnabled,
    bool? canEnableLearnlensAi,
    Value<String?> learnlensAssetId = const Value.absent(),
    Value<String?> learnlensAssetStatus = const Value.absent(),
    Value<String?> aiNotesUrl = const Value.absent(),
    Value<String?> lastWatchedDuration = const Value.absent(),
    Value<String?> start = const Value.absent(),
    Value<String?> end = const Value.absent(),
    bool? hasEnded,
    bool? allowDownload,
    bool? watermarkBeforeDownload,
    Value<String?> transcodingStatus = const Value.absent(),
  }) => LessonsTableData(
    id: id ?? this.id,
    chapterId: chapterId ?? this.chapterId,
    courseId: courseId.present ? courseId.value : this.courseId,
    ancestorChapterIds: ancestorChapterIds.present
        ? ancestorChapterIds.value
        : this.ancestorChapterIds,
    title: title ?? this.title,
    type: type ?? this.type,
    duration: duration ?? this.duration,
    progressStatus: progressStatus ?? this.progressStatus,
    isLocked: isLocked ?? this.isLocked,
    orderIndex: orderIndex ?? this.orderIndex,
    chapterTitle: chapterTitle.present ? chapterTitle.value : this.chapterTitle,
    uuid: uuid.present ? uuid.value : this.uuid,
    contentUrl: contentUrl.present ? contentUrl.value : this.contentUrl,
    subtitle: subtitle.present ? subtitle.value : this.subtitle,
    subjectName: subjectName.present ? subjectName.value : this.subjectName,
    subjectIndex: subjectIndex.present ? subjectIndex.value : this.subjectIndex,
    lessonNumber: lessonNumber.present ? lessonNumber.value : this.lessonNumber,
    totalLessons: totalLessons.present ? totalLessons.value : this.totalLessons,
    bookmarkId: bookmarkId.present ? bookmarkId.value : this.bookmarkId,
    isRunning: isRunning ?? this.isRunning,
    isUpcoming: isUpcoming ?? this.isUpcoming,
    hasAttempts: hasAttempts ?? this.hasAttempts,
    image: image.present ? image.value : this.image,
    nextContentId: nextContentId.present
        ? nextContentId.value
        : this.nextContentId,
    previousContentId: previousContentId.present
        ? previousContentId.value
        : this.previousContentId,
    htmlContent: htmlContent.present ? htmlContent.value : this.htmlContent,
    chatEmbedUrl: chatEmbedUrl.present ? chatEmbedUrl.value : this.chatEmbedUrl,
    streamStatus: streamStatus.present ? streamStatus.value : this.streamStatus,
    showRecordedVideo: showRecordedVideo ?? this.showRecordedVideo,
    liveStreamProvider: liveStreamProvider.present
        ? liveStreamProvider.value
        : this.liveStreamProvider,
    isDetailFetched: isDetailFetched ?? this.isDetailFetched,
    conferenceId: conferenceId.present ? conferenceId.value : this.conferenceId,
    password: password.present ? password.value : this.password,
    accessToken: accessToken.present ? accessToken.value : this.accessToken,
    isScheduled: isScheduled ?? this.isScheduled,
    scheduledMessage: scheduledMessage.present
        ? scheduledMessage.value
        : this.scheduledMessage,
    attemptsUrl: attemptsUrl.present ? attemptsUrl.value : this.attemptsUrl,
    slug: slug.present ? slug.value : this.slug,
    description: description.present ? description.value : this.description,
    examMetadataJson: examMetadataJson.present
        ? examMetadataJson.value
        : this.examMetadataJson,
    enableTranscript: enableTranscript ?? this.enableTranscript,
    videoSubtitleUrl: videoSubtitleUrl.present
        ? videoSubtitleUrl.value
        : this.videoSubtitleUrl,
    isAiEnabled: isAiEnabled ?? this.isAiEnabled,
    canEnableLearnlensAi: canEnableLearnlensAi ?? this.canEnableLearnlensAi,
    learnlensAssetId: learnlensAssetId.present
        ? learnlensAssetId.value
        : this.learnlensAssetId,
    learnlensAssetStatus: learnlensAssetStatus.present
        ? learnlensAssetStatus.value
        : this.learnlensAssetStatus,
    aiNotesUrl: aiNotesUrl.present ? aiNotesUrl.value : this.aiNotesUrl,
    lastWatchedDuration: lastWatchedDuration.present
        ? lastWatchedDuration.value
        : this.lastWatchedDuration,
    start: start.present ? start.value : this.start,
    end: end.present ? end.value : this.end,
    hasEnded: hasEnded ?? this.hasEnded,
    allowDownload: allowDownload ?? this.allowDownload,
    watermarkBeforeDownload:
        watermarkBeforeDownload ?? this.watermarkBeforeDownload,
    transcodingStatus: transcodingStatus.present
        ? transcodingStatus.value
        : this.transcodingStatus,
  );
  LessonsTableData copyWithCompanion(LessonsTableCompanion data) {
    return LessonsTableData(
      id: data.id.present ? data.id.value : this.id,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      courseId: data.courseId.present ? data.courseId.value : this.courseId,
      ancestorChapterIds: data.ancestorChapterIds.present
          ? data.ancestorChapterIds.value
          : this.ancestorChapterIds,
      title: data.title.present ? data.title.value : this.title,
      type: data.type.present ? data.type.value : this.type,
      duration: data.duration.present ? data.duration.value : this.duration,
      progressStatus: data.progressStatus.present
          ? data.progressStatus.value
          : this.progressStatus,
      isLocked: data.isLocked.present ? data.isLocked.value : this.isLocked,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
      chapterTitle: data.chapterTitle.present
          ? data.chapterTitle.value
          : this.chapterTitle,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      contentUrl: data.contentUrl.present
          ? data.contentUrl.value
          : this.contentUrl,
      subtitle: data.subtitle.present ? data.subtitle.value : this.subtitle,
      subjectName: data.subjectName.present
          ? data.subjectName.value
          : this.subjectName,
      subjectIndex: data.subjectIndex.present
          ? data.subjectIndex.value
          : this.subjectIndex,
      lessonNumber: data.lessonNumber.present
          ? data.lessonNumber.value
          : this.lessonNumber,
      totalLessons: data.totalLessons.present
          ? data.totalLessons.value
          : this.totalLessons,
      bookmarkId: data.bookmarkId.present
          ? data.bookmarkId.value
          : this.bookmarkId,
      isRunning: data.isRunning.present ? data.isRunning.value : this.isRunning,
      isUpcoming: data.isUpcoming.present
          ? data.isUpcoming.value
          : this.isUpcoming,
      hasAttempts: data.hasAttempts.present
          ? data.hasAttempts.value
          : this.hasAttempts,
      image: data.image.present ? data.image.value : this.image,
      nextContentId: data.nextContentId.present
          ? data.nextContentId.value
          : this.nextContentId,
      previousContentId: data.previousContentId.present
          ? data.previousContentId.value
          : this.previousContentId,
      htmlContent: data.htmlContent.present
          ? data.htmlContent.value
          : this.htmlContent,
      chatEmbedUrl: data.chatEmbedUrl.present
          ? data.chatEmbedUrl.value
          : this.chatEmbedUrl,
      streamStatus: data.streamStatus.present
          ? data.streamStatus.value
          : this.streamStatus,
      showRecordedVideo: data.showRecordedVideo.present
          ? data.showRecordedVideo.value
          : this.showRecordedVideo,
      liveStreamProvider: data.liveStreamProvider.present
          ? data.liveStreamProvider.value
          : this.liveStreamProvider,
      isDetailFetched: data.isDetailFetched.present
          ? data.isDetailFetched.value
          : this.isDetailFetched,
      conferenceId: data.conferenceId.present
          ? data.conferenceId.value
          : this.conferenceId,
      password: data.password.present ? data.password.value : this.password,
      accessToken: data.accessToken.present
          ? data.accessToken.value
          : this.accessToken,
      isScheduled: data.isScheduled.present
          ? data.isScheduled.value
          : this.isScheduled,
      scheduledMessage: data.scheduledMessage.present
          ? data.scheduledMessage.value
          : this.scheduledMessage,
      attemptsUrl: data.attemptsUrl.present
          ? data.attemptsUrl.value
          : this.attemptsUrl,
      slug: data.slug.present ? data.slug.value : this.slug,
      description: data.description.present
          ? data.description.value
          : this.description,
      examMetadataJson: data.examMetadataJson.present
          ? data.examMetadataJson.value
          : this.examMetadataJson,
      enableTranscript: data.enableTranscript.present
          ? data.enableTranscript.value
          : this.enableTranscript,
      videoSubtitleUrl: data.videoSubtitleUrl.present
          ? data.videoSubtitleUrl.value
          : this.videoSubtitleUrl,
      isAiEnabled: data.isAiEnabled.present
          ? data.isAiEnabled.value
          : this.isAiEnabled,
      canEnableLearnlensAi: data.canEnableLearnlensAi.present
          ? data.canEnableLearnlensAi.value
          : this.canEnableLearnlensAi,
      learnlensAssetId: data.learnlensAssetId.present
          ? data.learnlensAssetId.value
          : this.learnlensAssetId,
      learnlensAssetStatus: data.learnlensAssetStatus.present
          ? data.learnlensAssetStatus.value
          : this.learnlensAssetStatus,
      aiNotesUrl: data.aiNotesUrl.present
          ? data.aiNotesUrl.value
          : this.aiNotesUrl,
      lastWatchedDuration: data.lastWatchedDuration.present
          ? data.lastWatchedDuration.value
          : this.lastWatchedDuration,
      start: data.start.present ? data.start.value : this.start,
      end: data.end.present ? data.end.value : this.end,
      hasEnded: data.hasEnded.present ? data.hasEnded.value : this.hasEnded,
      allowDownload: data.allowDownload.present
          ? data.allowDownload.value
          : this.allowDownload,
      watermarkBeforeDownload: data.watermarkBeforeDownload.present
          ? data.watermarkBeforeDownload.value
          : this.watermarkBeforeDownload,
      transcodingStatus: data.transcodingStatus.present
          ? data.transcodingStatus.value
          : this.transcodingStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LessonsTableData(')
          ..write('id: $id, ')
          ..write('chapterId: $chapterId, ')
          ..write('courseId: $courseId, ')
          ..write('ancestorChapterIds: $ancestorChapterIds, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('duration: $duration, ')
          ..write('progressStatus: $progressStatus, ')
          ..write('isLocked: $isLocked, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('uuid: $uuid, ')
          ..write('contentUrl: $contentUrl, ')
          ..write('subtitle: $subtitle, ')
          ..write('subjectName: $subjectName, ')
          ..write('subjectIndex: $subjectIndex, ')
          ..write('lessonNumber: $lessonNumber, ')
          ..write('totalLessons: $totalLessons, ')
          ..write('bookmarkId: $bookmarkId, ')
          ..write('isRunning: $isRunning, ')
          ..write('isUpcoming: $isUpcoming, ')
          ..write('hasAttempts: $hasAttempts, ')
          ..write('image: $image, ')
          ..write('nextContentId: $nextContentId, ')
          ..write('previousContentId: $previousContentId, ')
          ..write('htmlContent: $htmlContent, ')
          ..write('chatEmbedUrl: $chatEmbedUrl, ')
          ..write('streamStatus: $streamStatus, ')
          ..write('showRecordedVideo: $showRecordedVideo, ')
          ..write('liveStreamProvider: $liveStreamProvider, ')
          ..write('isDetailFetched: $isDetailFetched, ')
          ..write('conferenceId: $conferenceId, ')
          ..write('password: $password, ')
          ..write('accessToken: $accessToken, ')
          ..write('isScheduled: $isScheduled, ')
          ..write('scheduledMessage: $scheduledMessage, ')
          ..write('attemptsUrl: $attemptsUrl, ')
          ..write('slug: $slug, ')
          ..write('description: $description, ')
          ..write('examMetadataJson: $examMetadataJson, ')
          ..write('enableTranscript: $enableTranscript, ')
          ..write('videoSubtitleUrl: $videoSubtitleUrl, ')
          ..write('isAiEnabled: $isAiEnabled, ')
          ..write('canEnableLearnlensAi: $canEnableLearnlensAi, ')
          ..write('learnlensAssetId: $learnlensAssetId, ')
          ..write('learnlensAssetStatus: $learnlensAssetStatus, ')
          ..write('aiNotesUrl: $aiNotesUrl, ')
          ..write('lastWatchedDuration: $lastWatchedDuration, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('hasEnded: $hasEnded, ')
          ..write('allowDownload: $allowDownload, ')
          ..write('watermarkBeforeDownload: $watermarkBeforeDownload, ')
          ..write('transcodingStatus: $transcodingStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    chapterId,
    courseId,
    ancestorChapterIds,
    title,
    type,
    duration,
    progressStatus,
    isLocked,
    orderIndex,
    chapterTitle,
    uuid,
    contentUrl,
    subtitle,
    subjectName,
    subjectIndex,
    lessonNumber,
    totalLessons,
    bookmarkId,
    isRunning,
    isUpcoming,
    hasAttempts,
    image,
    nextContentId,
    previousContentId,
    htmlContent,
    chatEmbedUrl,
    streamStatus,
    showRecordedVideo,
    liveStreamProvider,
    isDetailFetched,
    conferenceId,
    password,
    accessToken,
    isScheduled,
    scheduledMessage,
    attemptsUrl,
    slug,
    description,
    examMetadataJson,
    enableTranscript,
    videoSubtitleUrl,
    isAiEnabled,
    canEnableLearnlensAi,
    learnlensAssetId,
    learnlensAssetStatus,
    aiNotesUrl,
    lastWatchedDuration,
    start,
    end,
    hasEnded,
    allowDownload,
    watermarkBeforeDownload,
    transcodingStatus,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LessonsTableData &&
          other.id == this.id &&
          other.chapterId == this.chapterId &&
          other.courseId == this.courseId &&
          other.ancestorChapterIds == this.ancestorChapterIds &&
          other.title == this.title &&
          other.type == this.type &&
          other.duration == this.duration &&
          other.progressStatus == this.progressStatus &&
          other.isLocked == this.isLocked &&
          other.orderIndex == this.orderIndex &&
          other.chapterTitle == this.chapterTitle &&
          other.uuid == this.uuid &&
          other.contentUrl == this.contentUrl &&
          other.subtitle == this.subtitle &&
          other.subjectName == this.subjectName &&
          other.subjectIndex == this.subjectIndex &&
          other.lessonNumber == this.lessonNumber &&
          other.totalLessons == this.totalLessons &&
          other.bookmarkId == this.bookmarkId &&
          other.isRunning == this.isRunning &&
          other.isUpcoming == this.isUpcoming &&
          other.hasAttempts == this.hasAttempts &&
          other.image == this.image &&
          other.nextContentId == this.nextContentId &&
          other.previousContentId == this.previousContentId &&
          other.htmlContent == this.htmlContent &&
          other.chatEmbedUrl == this.chatEmbedUrl &&
          other.streamStatus == this.streamStatus &&
          other.showRecordedVideo == this.showRecordedVideo &&
          other.liveStreamProvider == this.liveStreamProvider &&
          other.isDetailFetched == this.isDetailFetched &&
          other.conferenceId == this.conferenceId &&
          other.password == this.password &&
          other.accessToken == this.accessToken &&
          other.isScheduled == this.isScheduled &&
          other.scheduledMessage == this.scheduledMessage &&
          other.attemptsUrl == this.attemptsUrl &&
          other.slug == this.slug &&
          other.description == this.description &&
          other.examMetadataJson == this.examMetadataJson &&
          other.enableTranscript == this.enableTranscript &&
          other.videoSubtitleUrl == this.videoSubtitleUrl &&
          other.isAiEnabled == this.isAiEnabled &&
          other.canEnableLearnlensAi == this.canEnableLearnlensAi &&
          other.learnlensAssetId == this.learnlensAssetId &&
          other.learnlensAssetStatus == this.learnlensAssetStatus &&
          other.aiNotesUrl == this.aiNotesUrl &&
          other.lastWatchedDuration == this.lastWatchedDuration &&
          other.start == this.start &&
          other.end == this.end &&
          other.hasEnded == this.hasEnded &&
          other.allowDownload == this.allowDownload &&
          other.watermarkBeforeDownload == this.watermarkBeforeDownload &&
          other.transcodingStatus == this.transcodingStatus);
}

class LessonsTableCompanion extends UpdateCompanion<LessonsTableData> {
  final Value<String> id;
  final Value<String> chapterId;
  final Value<String?> courseId;
  final Value<String?> ancestorChapterIds;
  final Value<String> title;
  final Value<String> type;
  final Value<String> duration;
  final Value<String> progressStatus;
  final Value<bool> isLocked;
  final Value<int> orderIndex;
  final Value<String?> chapterTitle;
  final Value<String?> uuid;
  final Value<String?> contentUrl;
  final Value<String?> subtitle;
  final Value<String?> subjectName;
  final Value<int?> subjectIndex;
  final Value<int?> lessonNumber;
  final Value<int?> totalLessons;
  final Value<int?> bookmarkId;
  final Value<bool> isRunning;
  final Value<bool> isUpcoming;
  final Value<bool> hasAttempts;
  final Value<String?> image;
  final Value<String?> nextContentId;
  final Value<String?> previousContentId;
  final Value<String?> htmlContent;
  final Value<String?> chatEmbedUrl;
  final Value<String?> streamStatus;
  final Value<bool> showRecordedVideo;
  final Value<String?> liveStreamProvider;
  final Value<bool> isDetailFetched;
  final Value<String?> conferenceId;
  final Value<String?> password;
  final Value<String?> accessToken;
  final Value<bool> isScheduled;
  final Value<String?> scheduledMessage;
  final Value<String?> attemptsUrl;
  final Value<String?> slug;
  final Value<String?> description;
  final Value<String?> examMetadataJson;
  final Value<bool> enableTranscript;
  final Value<String?> videoSubtitleUrl;
  final Value<bool> isAiEnabled;
  final Value<bool> canEnableLearnlensAi;
  final Value<String?> learnlensAssetId;
  final Value<String?> learnlensAssetStatus;
  final Value<String?> aiNotesUrl;
  final Value<String?> lastWatchedDuration;
  final Value<String?> start;
  final Value<String?> end;
  final Value<bool> hasEnded;
  final Value<bool> allowDownload;
  final Value<bool> watermarkBeforeDownload;
  final Value<String?> transcodingStatus;
  final Value<int> rowid;
  const LessonsTableCompanion({
    this.id = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.courseId = const Value.absent(),
    this.ancestorChapterIds = const Value.absent(),
    this.title = const Value.absent(),
    this.type = const Value.absent(),
    this.duration = const Value.absent(),
    this.progressStatus = const Value.absent(),
    this.isLocked = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.chapterTitle = const Value.absent(),
    this.uuid = const Value.absent(),
    this.contentUrl = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.subjectName = const Value.absent(),
    this.subjectIndex = const Value.absent(),
    this.lessonNumber = const Value.absent(),
    this.totalLessons = const Value.absent(),
    this.bookmarkId = const Value.absent(),
    this.isRunning = const Value.absent(),
    this.isUpcoming = const Value.absent(),
    this.hasAttempts = const Value.absent(),
    this.image = const Value.absent(),
    this.nextContentId = const Value.absent(),
    this.previousContentId = const Value.absent(),
    this.htmlContent = const Value.absent(),
    this.chatEmbedUrl = const Value.absent(),
    this.streamStatus = const Value.absent(),
    this.showRecordedVideo = const Value.absent(),
    this.liveStreamProvider = const Value.absent(),
    this.isDetailFetched = const Value.absent(),
    this.conferenceId = const Value.absent(),
    this.password = const Value.absent(),
    this.accessToken = const Value.absent(),
    this.isScheduled = const Value.absent(),
    this.scheduledMessage = const Value.absent(),
    this.attemptsUrl = const Value.absent(),
    this.slug = const Value.absent(),
    this.description = const Value.absent(),
    this.examMetadataJson = const Value.absent(),
    this.enableTranscript = const Value.absent(),
    this.videoSubtitleUrl = const Value.absent(),
    this.isAiEnabled = const Value.absent(),
    this.canEnableLearnlensAi = const Value.absent(),
    this.learnlensAssetId = const Value.absent(),
    this.learnlensAssetStatus = const Value.absent(),
    this.aiNotesUrl = const Value.absent(),
    this.lastWatchedDuration = const Value.absent(),
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    this.hasEnded = const Value.absent(),
    this.allowDownload = const Value.absent(),
    this.watermarkBeforeDownload = const Value.absent(),
    this.transcodingStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LessonsTableCompanion.insert({
    required String id,
    required String chapterId,
    this.courseId = const Value.absent(),
    this.ancestorChapterIds = const Value.absent(),
    required String title,
    required String type,
    required String duration,
    this.progressStatus = const Value.absent(),
    this.isLocked = const Value.absent(),
    required int orderIndex,
    this.chapterTitle = const Value.absent(),
    this.uuid = const Value.absent(),
    this.contentUrl = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.subjectName = const Value.absent(),
    this.subjectIndex = const Value.absent(),
    this.lessonNumber = const Value.absent(),
    this.totalLessons = const Value.absent(),
    this.bookmarkId = const Value.absent(),
    this.isRunning = const Value.absent(),
    this.isUpcoming = const Value.absent(),
    this.hasAttempts = const Value.absent(),
    this.image = const Value.absent(),
    this.nextContentId = const Value.absent(),
    this.previousContentId = const Value.absent(),
    this.htmlContent = const Value.absent(),
    this.chatEmbedUrl = const Value.absent(),
    this.streamStatus = const Value.absent(),
    this.showRecordedVideo = const Value.absent(),
    this.liveStreamProvider = const Value.absent(),
    this.isDetailFetched = const Value.absent(),
    this.conferenceId = const Value.absent(),
    this.password = const Value.absent(),
    this.accessToken = const Value.absent(),
    this.isScheduled = const Value.absent(),
    this.scheduledMessage = const Value.absent(),
    this.attemptsUrl = const Value.absent(),
    this.slug = const Value.absent(),
    this.description = const Value.absent(),
    this.examMetadataJson = const Value.absent(),
    this.enableTranscript = const Value.absent(),
    this.videoSubtitleUrl = const Value.absent(),
    this.isAiEnabled = const Value.absent(),
    this.canEnableLearnlensAi = const Value.absent(),
    this.learnlensAssetId = const Value.absent(),
    this.learnlensAssetStatus = const Value.absent(),
    this.aiNotesUrl = const Value.absent(),
    this.lastWatchedDuration = const Value.absent(),
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    this.hasEnded = const Value.absent(),
    this.allowDownload = const Value.absent(),
    this.watermarkBeforeDownload = const Value.absent(),
    this.transcodingStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       chapterId = Value(chapterId),
       title = Value(title),
       type = Value(type),
       duration = Value(duration),
       orderIndex = Value(orderIndex);
  static Insertable<LessonsTableData> custom({
    Expression<String>? id,
    Expression<String>? chapterId,
    Expression<String>? courseId,
    Expression<String>? ancestorChapterIds,
    Expression<String>? title,
    Expression<String>? type,
    Expression<String>? duration,
    Expression<String>? progressStatus,
    Expression<bool>? isLocked,
    Expression<int>? orderIndex,
    Expression<String>? chapterTitle,
    Expression<String>? uuid,
    Expression<String>? contentUrl,
    Expression<String>? subtitle,
    Expression<String>? subjectName,
    Expression<int>? subjectIndex,
    Expression<int>? lessonNumber,
    Expression<int>? totalLessons,
    Expression<int>? bookmarkId,
    Expression<bool>? isRunning,
    Expression<bool>? isUpcoming,
    Expression<bool>? hasAttempts,
    Expression<String>? image,
    Expression<String>? nextContentId,
    Expression<String>? previousContentId,
    Expression<String>? htmlContent,
    Expression<String>? chatEmbedUrl,
    Expression<String>? streamStatus,
    Expression<bool>? showRecordedVideo,
    Expression<String>? liveStreamProvider,
    Expression<bool>? isDetailFetched,
    Expression<String>? conferenceId,
    Expression<String>? password,
    Expression<String>? accessToken,
    Expression<bool>? isScheduled,
    Expression<String>? scheduledMessage,
    Expression<String>? attemptsUrl,
    Expression<String>? slug,
    Expression<String>? description,
    Expression<String>? examMetadataJson,
    Expression<bool>? enableTranscript,
    Expression<String>? videoSubtitleUrl,
    Expression<bool>? isAiEnabled,
    Expression<bool>? canEnableLearnlensAi,
    Expression<String>? learnlensAssetId,
    Expression<String>? learnlensAssetStatus,
    Expression<String>? aiNotesUrl,
    Expression<String>? lastWatchedDuration,
    Expression<String>? start,
    Expression<String>? end,
    Expression<bool>? hasEnded,
    Expression<bool>? allowDownload,
    Expression<bool>? watermarkBeforeDownload,
    Expression<String>? transcodingStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chapterId != null) 'chapter_id': chapterId,
      if (courseId != null) 'course_id': courseId,
      if (ancestorChapterIds != null)
        'ancestor_chapter_ids': ancestorChapterIds,
      if (title != null) 'title': title,
      if (type != null) 'type': type,
      if (duration != null) 'duration': duration,
      if (progressStatus != null) 'progress_status': progressStatus,
      if (isLocked != null) 'is_locked': isLocked,
      if (orderIndex != null) 'order_index': orderIndex,
      if (chapterTitle != null) 'chapter_title': chapterTitle,
      if (uuid != null) 'uuid': uuid,
      if (contentUrl != null) 'content_url': contentUrl,
      if (subtitle != null) 'subtitle': subtitle,
      if (subjectName != null) 'subject_name': subjectName,
      if (subjectIndex != null) 'subject_index': subjectIndex,
      if (lessonNumber != null) 'lesson_number': lessonNumber,
      if (totalLessons != null) 'total_lessons': totalLessons,
      if (bookmarkId != null) 'bookmark_id': bookmarkId,
      if (isRunning != null) 'is_running': isRunning,
      if (isUpcoming != null) 'is_upcoming': isUpcoming,
      if (hasAttempts != null) 'has_attempts': hasAttempts,
      if (image != null) 'image': image,
      if (nextContentId != null) 'next_content_id': nextContentId,
      if (previousContentId != null) 'previous_content_id': previousContentId,
      if (htmlContent != null) 'html_content': htmlContent,
      if (chatEmbedUrl != null) 'chat_embed_url': chatEmbedUrl,
      if (streamStatus != null) 'stream_status': streamStatus,
      if (showRecordedVideo != null) 'show_recorded_video': showRecordedVideo,
      if (liveStreamProvider != null)
        'live_stream_provider': liveStreamProvider,
      if (isDetailFetched != null) 'is_detail_fetched': isDetailFetched,
      if (conferenceId != null) 'conference_id': conferenceId,
      if (password != null) 'password': password,
      if (accessToken != null) 'access_token': accessToken,
      if (isScheduled != null) 'is_scheduled': isScheduled,
      if (scheduledMessage != null) 'scheduled_message': scheduledMessage,
      if (attemptsUrl != null) 'attempts_url': attemptsUrl,
      if (slug != null) 'slug': slug,
      if (description != null) 'description': description,
      if (examMetadataJson != null) 'exam_metadata_json': examMetadataJson,
      if (enableTranscript != null) 'enable_transcript': enableTranscript,
      if (videoSubtitleUrl != null) 'video_subtitle_url': videoSubtitleUrl,
      if (isAiEnabled != null) 'is_ai_enabled': isAiEnabled,
      if (canEnableLearnlensAi != null)
        'can_enable_learnlens_ai': canEnableLearnlensAi,
      if (learnlensAssetId != null) 'learnlens_asset_id': learnlensAssetId,
      if (learnlensAssetStatus != null)
        'learnlens_asset_status': learnlensAssetStatus,
      if (aiNotesUrl != null) 'ai_notes_url': aiNotesUrl,
      if (lastWatchedDuration != null)
        'last_watched_duration': lastWatchedDuration,
      if (start != null) 'start': start,
      if (end != null) 'end': end,
      if (hasEnded != null) 'has_ended': hasEnded,
      if (allowDownload != null) 'allow_download': allowDownload,
      if (watermarkBeforeDownload != null)
        'watermark_before_download': watermarkBeforeDownload,
      if (transcodingStatus != null) 'transcoding_status': transcodingStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LessonsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? chapterId,
    Value<String?>? courseId,
    Value<String?>? ancestorChapterIds,
    Value<String>? title,
    Value<String>? type,
    Value<String>? duration,
    Value<String>? progressStatus,
    Value<bool>? isLocked,
    Value<int>? orderIndex,
    Value<String?>? chapterTitle,
    Value<String?>? uuid,
    Value<String?>? contentUrl,
    Value<String?>? subtitle,
    Value<String?>? subjectName,
    Value<int?>? subjectIndex,
    Value<int?>? lessonNumber,
    Value<int?>? totalLessons,
    Value<int?>? bookmarkId,
    Value<bool>? isRunning,
    Value<bool>? isUpcoming,
    Value<bool>? hasAttempts,
    Value<String?>? image,
    Value<String?>? nextContentId,
    Value<String?>? previousContentId,
    Value<String?>? htmlContent,
    Value<String?>? chatEmbedUrl,
    Value<String?>? streamStatus,
    Value<bool>? showRecordedVideo,
    Value<String?>? liveStreamProvider,
    Value<bool>? isDetailFetched,
    Value<String?>? conferenceId,
    Value<String?>? password,
    Value<String?>? accessToken,
    Value<bool>? isScheduled,
    Value<String?>? scheduledMessage,
    Value<String?>? attemptsUrl,
    Value<String?>? slug,
    Value<String?>? description,
    Value<String?>? examMetadataJson,
    Value<bool>? enableTranscript,
    Value<String?>? videoSubtitleUrl,
    Value<bool>? isAiEnabled,
    Value<bool>? canEnableLearnlensAi,
    Value<String?>? learnlensAssetId,
    Value<String?>? learnlensAssetStatus,
    Value<String?>? aiNotesUrl,
    Value<String?>? lastWatchedDuration,
    Value<String?>? start,
    Value<String?>? end,
    Value<bool>? hasEnded,
    Value<bool>? allowDownload,
    Value<bool>? watermarkBeforeDownload,
    Value<String?>? transcodingStatus,
    Value<int>? rowid,
  }) {
    return LessonsTableCompanion(
      id: id ?? this.id,
      chapterId: chapterId ?? this.chapterId,
      courseId: courseId ?? this.courseId,
      ancestorChapterIds: ancestorChapterIds ?? this.ancestorChapterIds,
      title: title ?? this.title,
      type: type ?? this.type,
      duration: duration ?? this.duration,
      progressStatus: progressStatus ?? this.progressStatus,
      isLocked: isLocked ?? this.isLocked,
      orderIndex: orderIndex ?? this.orderIndex,
      chapterTitle: chapterTitle ?? this.chapterTitle,
      uuid: uuid ?? this.uuid,
      contentUrl: contentUrl ?? this.contentUrl,
      subtitle: subtitle ?? this.subtitle,
      subjectName: subjectName ?? this.subjectName,
      subjectIndex: subjectIndex ?? this.subjectIndex,
      lessonNumber: lessonNumber ?? this.lessonNumber,
      totalLessons: totalLessons ?? this.totalLessons,
      bookmarkId: bookmarkId ?? this.bookmarkId,
      isRunning: isRunning ?? this.isRunning,
      isUpcoming: isUpcoming ?? this.isUpcoming,
      hasAttempts: hasAttempts ?? this.hasAttempts,
      image: image ?? this.image,
      nextContentId: nextContentId ?? this.nextContentId,
      previousContentId: previousContentId ?? this.previousContentId,
      htmlContent: htmlContent ?? this.htmlContent,
      chatEmbedUrl: chatEmbedUrl ?? this.chatEmbedUrl,
      streamStatus: streamStatus ?? this.streamStatus,
      showRecordedVideo: showRecordedVideo ?? this.showRecordedVideo,
      liveStreamProvider: liveStreamProvider ?? this.liveStreamProvider,
      isDetailFetched: isDetailFetched ?? this.isDetailFetched,
      conferenceId: conferenceId ?? this.conferenceId,
      password: password ?? this.password,
      accessToken: accessToken ?? this.accessToken,
      isScheduled: isScheduled ?? this.isScheduled,
      scheduledMessage: scheduledMessage ?? this.scheduledMessage,
      attemptsUrl: attemptsUrl ?? this.attemptsUrl,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      examMetadataJson: examMetadataJson ?? this.examMetadataJson,
      enableTranscript: enableTranscript ?? this.enableTranscript,
      videoSubtitleUrl: videoSubtitleUrl ?? this.videoSubtitleUrl,
      isAiEnabled: isAiEnabled ?? this.isAiEnabled,
      canEnableLearnlensAi: canEnableLearnlensAi ?? this.canEnableLearnlensAi,
      learnlensAssetId: learnlensAssetId ?? this.learnlensAssetId,
      learnlensAssetStatus: learnlensAssetStatus ?? this.learnlensAssetStatus,
      aiNotesUrl: aiNotesUrl ?? this.aiNotesUrl,
      lastWatchedDuration: lastWatchedDuration ?? this.lastWatchedDuration,
      start: start ?? this.start,
      end: end ?? this.end,
      hasEnded: hasEnded ?? this.hasEnded,
      allowDownload: allowDownload ?? this.allowDownload,
      watermarkBeforeDownload:
          watermarkBeforeDownload ?? this.watermarkBeforeDownload,
      transcodingStatus: transcodingStatus ?? this.transcodingStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<String>(chapterId.value);
    }
    if (courseId.present) {
      map['course_id'] = Variable<String>(courseId.value);
    }
    if (ancestorChapterIds.present) {
      map['ancestor_chapter_ids'] = Variable<String>(ancestorChapterIds.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (duration.present) {
      map['duration'] = Variable<String>(duration.value);
    }
    if (progressStatus.present) {
      map['progress_status'] = Variable<String>(progressStatus.value);
    }
    if (isLocked.present) {
      map['is_locked'] = Variable<bool>(isLocked.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (chapterTitle.present) {
      map['chapter_title'] = Variable<String>(chapterTitle.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (contentUrl.present) {
      map['content_url'] = Variable<String>(contentUrl.value);
    }
    if (subtitle.present) {
      map['subtitle'] = Variable<String>(subtitle.value);
    }
    if (subjectName.present) {
      map['subject_name'] = Variable<String>(subjectName.value);
    }
    if (subjectIndex.present) {
      map['subject_index'] = Variable<int>(subjectIndex.value);
    }
    if (lessonNumber.present) {
      map['lesson_number'] = Variable<int>(lessonNumber.value);
    }
    if (totalLessons.present) {
      map['total_lessons'] = Variable<int>(totalLessons.value);
    }
    if (bookmarkId.present) {
      map['bookmark_id'] = Variable<int>(bookmarkId.value);
    }
    if (isRunning.present) {
      map['is_running'] = Variable<bool>(isRunning.value);
    }
    if (isUpcoming.present) {
      map['is_upcoming'] = Variable<bool>(isUpcoming.value);
    }
    if (hasAttempts.present) {
      map['has_attempts'] = Variable<bool>(hasAttempts.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (nextContentId.present) {
      map['next_content_id'] = Variable<String>(nextContentId.value);
    }
    if (previousContentId.present) {
      map['previous_content_id'] = Variable<String>(previousContentId.value);
    }
    if (htmlContent.present) {
      map['html_content'] = Variable<String>(htmlContent.value);
    }
    if (chatEmbedUrl.present) {
      map['chat_embed_url'] = Variable<String>(chatEmbedUrl.value);
    }
    if (streamStatus.present) {
      map['stream_status'] = Variable<String>(streamStatus.value);
    }
    if (showRecordedVideo.present) {
      map['show_recorded_video'] = Variable<bool>(showRecordedVideo.value);
    }
    if (liveStreamProvider.present) {
      map['live_stream_provider'] = Variable<String>(liveStreamProvider.value);
    }
    if (isDetailFetched.present) {
      map['is_detail_fetched'] = Variable<bool>(isDetailFetched.value);
    }
    if (conferenceId.present) {
      map['conference_id'] = Variable<String>(conferenceId.value);
    }
    if (password.present) {
      map['password'] = Variable<String>(password.value);
    }
    if (accessToken.present) {
      map['access_token'] = Variable<String>(accessToken.value);
    }
    if (isScheduled.present) {
      map['is_scheduled'] = Variable<bool>(isScheduled.value);
    }
    if (scheduledMessage.present) {
      map['scheduled_message'] = Variable<String>(scheduledMessage.value);
    }
    if (attemptsUrl.present) {
      map['attempts_url'] = Variable<String>(attemptsUrl.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (examMetadataJson.present) {
      map['exam_metadata_json'] = Variable<String>(examMetadataJson.value);
    }
    if (enableTranscript.present) {
      map['enable_transcript'] = Variable<bool>(enableTranscript.value);
    }
    if (videoSubtitleUrl.present) {
      map['video_subtitle_url'] = Variable<String>(videoSubtitleUrl.value);
    }
    if (isAiEnabled.present) {
      map['is_ai_enabled'] = Variable<bool>(isAiEnabled.value);
    }
    if (canEnableLearnlensAi.present) {
      map['can_enable_learnlens_ai'] = Variable<bool>(
        canEnableLearnlensAi.value,
      );
    }
    if (learnlensAssetId.present) {
      map['learnlens_asset_id'] = Variable<String>(learnlensAssetId.value);
    }
    if (learnlensAssetStatus.present) {
      map['learnlens_asset_status'] = Variable<String>(
        learnlensAssetStatus.value,
      );
    }
    if (aiNotesUrl.present) {
      map['ai_notes_url'] = Variable<String>(aiNotesUrl.value);
    }
    if (lastWatchedDuration.present) {
      map['last_watched_duration'] = Variable<String>(
        lastWatchedDuration.value,
      );
    }
    if (start.present) {
      map['start'] = Variable<String>(start.value);
    }
    if (end.present) {
      map['end'] = Variable<String>(end.value);
    }
    if (hasEnded.present) {
      map['has_ended'] = Variable<bool>(hasEnded.value);
    }
    if (allowDownload.present) {
      map['allow_download'] = Variable<bool>(allowDownload.value);
    }
    if (watermarkBeforeDownload.present) {
      map['watermark_before_download'] = Variable<bool>(
        watermarkBeforeDownload.value,
      );
    }
    if (transcodingStatus.present) {
      map['transcoding_status'] = Variable<String>(transcodingStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonsTableCompanion(')
          ..write('id: $id, ')
          ..write('chapterId: $chapterId, ')
          ..write('courseId: $courseId, ')
          ..write('ancestorChapterIds: $ancestorChapterIds, ')
          ..write('title: $title, ')
          ..write('type: $type, ')
          ..write('duration: $duration, ')
          ..write('progressStatus: $progressStatus, ')
          ..write('isLocked: $isLocked, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('uuid: $uuid, ')
          ..write('contentUrl: $contentUrl, ')
          ..write('subtitle: $subtitle, ')
          ..write('subjectName: $subjectName, ')
          ..write('subjectIndex: $subjectIndex, ')
          ..write('lessonNumber: $lessonNumber, ')
          ..write('totalLessons: $totalLessons, ')
          ..write('bookmarkId: $bookmarkId, ')
          ..write('isRunning: $isRunning, ')
          ..write('isUpcoming: $isUpcoming, ')
          ..write('hasAttempts: $hasAttempts, ')
          ..write('image: $image, ')
          ..write('nextContentId: $nextContentId, ')
          ..write('previousContentId: $previousContentId, ')
          ..write('htmlContent: $htmlContent, ')
          ..write('chatEmbedUrl: $chatEmbedUrl, ')
          ..write('streamStatus: $streamStatus, ')
          ..write('showRecordedVideo: $showRecordedVideo, ')
          ..write('liveStreamProvider: $liveStreamProvider, ')
          ..write('isDetailFetched: $isDetailFetched, ')
          ..write('conferenceId: $conferenceId, ')
          ..write('password: $password, ')
          ..write('accessToken: $accessToken, ')
          ..write('isScheduled: $isScheduled, ')
          ..write('scheduledMessage: $scheduledMessage, ')
          ..write('attemptsUrl: $attemptsUrl, ')
          ..write('slug: $slug, ')
          ..write('description: $description, ')
          ..write('examMetadataJson: $examMetadataJson, ')
          ..write('enableTranscript: $enableTranscript, ')
          ..write('videoSubtitleUrl: $videoSubtitleUrl, ')
          ..write('isAiEnabled: $isAiEnabled, ')
          ..write('canEnableLearnlensAi: $canEnableLearnlensAi, ')
          ..write('learnlensAssetId: $learnlensAssetId, ')
          ..write('learnlensAssetStatus: $learnlensAssetStatus, ')
          ..write('aiNotesUrl: $aiNotesUrl, ')
          ..write('lastWatchedDuration: $lastWatchedDuration, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('hasEnded: $hasEnded, ')
          ..write('allowDownload: $allowDownload, ')
          ..write('watermarkBeforeDownload: $watermarkBeforeDownload, ')
          ..write('transcodingStatus: $transcodingStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LiveClassesTableTable extends LiveClassesTable
    with TableInfo<$LiveClassesTableTable, LiveClassesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LiveClassesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _topicMeta = const VerificationMeta('topic');
  @override
  late final GeneratedColumn<String> topic = GeneratedColumn<String>(
    'topic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeMeta = const VerificationMeta('time');
  @override
  late final GeneratedColumn<String> time = GeneratedColumn<String>(
    'time',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _facultyMeta = const VerificationMeta(
    'faculty',
  );
  @override
  late final GeneratedColumn<String> faculty = GeneratedColumn<String>(
    'faculty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    subject,
    topic,
    time,
    faculty,
    status,
    durationMinutes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'live_classes_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<LiveClassesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectMeta);
    }
    if (data.containsKey('topic')) {
      context.handle(
        _topicMeta,
        topic.isAcceptableOrUnknown(data['topic']!, _topicMeta),
      );
    } else if (isInserting) {
      context.missing(_topicMeta);
    }
    if (data.containsKey('time')) {
      context.handle(
        _timeMeta,
        time.isAcceptableOrUnknown(data['time']!, _timeMeta),
      );
    } else if (isInserting) {
      context.missing(_timeMeta);
    }
    if (data.containsKey('faculty')) {
      context.handle(
        _facultyMeta,
        faculty.isAcceptableOrUnknown(data['faculty']!, _facultyMeta),
      );
    } else if (isInserting) {
      context.missing(_facultyMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LiveClassesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LiveClassesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      )!,
      topic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic'],
      )!,
      time: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time'],
      )!,
      faculty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}faculty'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      ),
    );
  }

  @override
  $LiveClassesTableTable createAlias(String alias) {
    return $LiveClassesTableTable(attachedDatabase, alias);
  }
}

class LiveClassesTableData extends DataClass
    implements Insertable<LiveClassesTableData> {
  final String id;
  final String subject;
  final String topic;
  final String time;
  final String faculty;

  /// Stored as string: 'completed' | 'live' | 'upcoming'
  final String status;
  final int? durationMinutes;
  const LiveClassesTableData({
    required this.id,
    required this.subject,
    required this.topic,
    required this.time,
    required this.faculty,
    required this.status,
    this.durationMinutes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['subject'] = Variable<String>(subject);
    map['topic'] = Variable<String>(topic);
    map['time'] = Variable<String>(time);
    map['faculty'] = Variable<String>(faculty);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || durationMinutes != null) {
      map['duration_minutes'] = Variable<int>(durationMinutes);
    }
    return map;
  }

  LiveClassesTableCompanion toCompanion(bool nullToAbsent) {
    return LiveClassesTableCompanion(
      id: Value(id),
      subject: Value(subject),
      topic: Value(topic),
      time: Value(time),
      faculty: Value(faculty),
      status: Value(status),
      durationMinutes: durationMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMinutes),
    );
  }

  factory LiveClassesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LiveClassesTableData(
      id: serializer.fromJson<String>(json['id']),
      subject: serializer.fromJson<String>(json['subject']),
      topic: serializer.fromJson<String>(json['topic']),
      time: serializer.fromJson<String>(json['time']),
      faculty: serializer.fromJson<String>(json['faculty']),
      status: serializer.fromJson<String>(json['status']),
      durationMinutes: serializer.fromJson<int?>(json['durationMinutes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'subject': serializer.toJson<String>(subject),
      'topic': serializer.toJson<String>(topic),
      'time': serializer.toJson<String>(time),
      'faculty': serializer.toJson<String>(faculty),
      'status': serializer.toJson<String>(status),
      'durationMinutes': serializer.toJson<int?>(durationMinutes),
    };
  }

  LiveClassesTableData copyWith({
    String? id,
    String? subject,
    String? topic,
    String? time,
    String? faculty,
    String? status,
    Value<int?> durationMinutes = const Value.absent(),
  }) => LiveClassesTableData(
    id: id ?? this.id,
    subject: subject ?? this.subject,
    topic: topic ?? this.topic,
    time: time ?? this.time,
    faculty: faculty ?? this.faculty,
    status: status ?? this.status,
    durationMinutes: durationMinutes.present
        ? durationMinutes.value
        : this.durationMinutes,
  );
  LiveClassesTableData copyWithCompanion(LiveClassesTableCompanion data) {
    return LiveClassesTableData(
      id: data.id.present ? data.id.value : this.id,
      subject: data.subject.present ? data.subject.value : this.subject,
      topic: data.topic.present ? data.topic.value : this.topic,
      time: data.time.present ? data.time.value : this.time,
      faculty: data.faculty.present ? data.faculty.value : this.faculty,
      status: data.status.present ? data.status.value : this.status,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LiveClassesTableData(')
          ..write('id: $id, ')
          ..write('subject: $subject, ')
          ..write('topic: $topic, ')
          ..write('time: $time, ')
          ..write('faculty: $faculty, ')
          ..write('status: $status, ')
          ..write('durationMinutes: $durationMinutes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, subject, topic, time, faculty, status, durationMinutes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LiveClassesTableData &&
          other.id == this.id &&
          other.subject == this.subject &&
          other.topic == this.topic &&
          other.time == this.time &&
          other.faculty == this.faculty &&
          other.status == this.status &&
          other.durationMinutes == this.durationMinutes);
}

class LiveClassesTableCompanion extends UpdateCompanion<LiveClassesTableData> {
  final Value<String> id;
  final Value<String> subject;
  final Value<String> topic;
  final Value<String> time;
  final Value<String> faculty;
  final Value<String> status;
  final Value<int?> durationMinutes;
  final Value<int> rowid;
  const LiveClassesTableCompanion({
    this.id = const Value.absent(),
    this.subject = const Value.absent(),
    this.topic = const Value.absent(),
    this.time = const Value.absent(),
    this.faculty = const Value.absent(),
    this.status = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LiveClassesTableCompanion.insert({
    required String id,
    required String subject,
    required String topic,
    required String time,
    required String faculty,
    required String status,
    this.durationMinutes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       subject = Value(subject),
       topic = Value(topic),
       time = Value(time),
       faculty = Value(faculty),
       status = Value(status);
  static Insertable<LiveClassesTableData> custom({
    Expression<String>? id,
    Expression<String>? subject,
    Expression<String>? topic,
    Expression<String>? time,
    Expression<String>? faculty,
    Expression<String>? status,
    Expression<int>? durationMinutes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subject != null) 'subject': subject,
      if (topic != null) 'topic': topic,
      if (time != null) 'time': time,
      if (faculty != null) 'faculty': faculty,
      if (status != null) 'status': status,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LiveClassesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? subject,
    Value<String>? topic,
    Value<String>? time,
    Value<String>? faculty,
    Value<String>? status,
    Value<int?>? durationMinutes,
    Value<int>? rowid,
  }) {
    return LiveClassesTableCompanion(
      id: id ?? this.id,
      subject: subject ?? this.subject,
      topic: topic ?? this.topic,
      time: time ?? this.time,
      faculty: faculty ?? this.faculty,
      status: status ?? this.status,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    if (topic.present) {
      map['topic'] = Variable<String>(topic.value);
    }
    if (time.present) {
      map['time'] = Variable<String>(time.value);
    }
    if (faculty.present) {
      map['faculty'] = Variable<String>(faculty.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LiveClassesTableCompanion(')
          ..write('id: $id, ')
          ..write('subject: $subject, ')
          ..write('topic: $topic, ')
          ..write('time: $time, ')
          ..write('faculty: $faculty, ')
          ..write('status: $status, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ForumThreadsTableTable extends ForumThreadsTable
    with TableInfo<$ForumThreadsTableTable, ForumThreadsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ForumThreadsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courseIdMeta = const VerificationMeta(
    'courseId',
  );
  @override
  late final GeneratedColumn<String> courseId = GeneratedColumn<String>(
    'course_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorNameMeta = const VerificationMeta(
    'authorName',
  );
  @override
  late final GeneratedColumn<String> authorName = GeneratedColumn<String>(
    'author_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorAvatarMeta = const VerificationMeta(
    'authorAvatar',
  );
  @override
  late final GeneratedColumn<String> authorAvatar = GeneratedColumn<String>(
    'author_avatar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _replyCountMeta = const VerificationMeta(
    'replyCount',
  );
  @override
  late final GeneratedColumn<int> replyCount = GeneratedColumn<int>(
    'reply_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _upvotesMeta = const VerificationMeta(
    'upvotes',
  );
  @override
  late final GeneratedColumn<int> upvotes = GeneratedColumn<int>(
    'upvotes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _downvotesMeta = const VerificationMeta(
    'downvotes',
  );
  @override
  late final GeneratedColumn<int> downvotes = GeneratedColumn<int>(
    'downvotes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _threadIdMeta = const VerificationMeta(
    'threadId',
  );
  @override
  late final GeneratedColumn<int> threadId = GeneratedColumn<int>(
    'thread_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categorySlugMeta = const VerificationMeta(
    'categorySlug',
  );
  @override
  late final GeneratedColumn<String> categorySlug = GeneratedColumn<String>(
    'category_slug',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentHtmlMeta = const VerificationMeta(
    'contentHtml',
  );
  @override
  late final GeneratedColumn<String> contentHtml = GeneratedColumn<String>(
    'content_html',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bookmarkIdMeta = const VerificationMeta(
    'bookmarkId',
  );
  @override
  late final GeneratedColumn<int> bookmarkId = GeneratedColumn<int>(
    'bookmark_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    courseId,
    title,
    description,
    authorName,
    authorAvatar,
    createdAt,
    replyCount,
    upvotes,
    downvotes,
    threadId,
    status,
    imageUrl,
    categorySlug,
    contentHtml,
    bookmarkId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'forum_threads_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ForumThreadsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('course_id')) {
      context.handle(
        _courseIdMeta,
        courseId.isAcceptableOrUnknown(data['course_id']!, _courseIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('author_name')) {
      context.handle(
        _authorNameMeta,
        authorName.isAcceptableOrUnknown(data['author_name']!, _authorNameMeta),
      );
    } else if (isInserting) {
      context.missing(_authorNameMeta);
    }
    if (data.containsKey('author_avatar')) {
      context.handle(
        _authorAvatarMeta,
        authorAvatar.isAcceptableOrUnknown(
          data['author_avatar']!,
          _authorAvatarMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('reply_count')) {
      context.handle(
        _replyCountMeta,
        replyCount.isAcceptableOrUnknown(data['reply_count']!, _replyCountMeta),
      );
    }
    if (data.containsKey('upvotes')) {
      context.handle(
        _upvotesMeta,
        upvotes.isAcceptableOrUnknown(data['upvotes']!, _upvotesMeta),
      );
    }
    if (data.containsKey('downvotes')) {
      context.handle(
        _downvotesMeta,
        downvotes.isAcceptableOrUnknown(data['downvotes']!, _downvotesMeta),
      );
    }
    if (data.containsKey('thread_id')) {
      context.handle(
        _threadIdMeta,
        threadId.isAcceptableOrUnknown(data['thread_id']!, _threadIdMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('category_slug')) {
      context.handle(
        _categorySlugMeta,
        categorySlug.isAcceptableOrUnknown(
          data['category_slug']!,
          _categorySlugMeta,
        ),
      );
    }
    if (data.containsKey('content_html')) {
      context.handle(
        _contentHtmlMeta,
        contentHtml.isAcceptableOrUnknown(
          data['content_html']!,
          _contentHtmlMeta,
        ),
      );
    }
    if (data.containsKey('bookmark_id')) {
      context.handle(
        _bookmarkIdMeta,
        bookmarkId.isAcceptableOrUnknown(data['bookmark_id']!, _bookmarkIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ForumThreadsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ForumThreadsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      courseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      authorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_name'],
      )!,
      authorAvatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_avatar'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      replyCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reply_count'],
      )!,
      upvotes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}upvotes'],
      )!,
      downvotes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}downvotes'],
      )!,
      threadId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}thread_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      categorySlug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_slug'],
      ),
      contentHtml: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_html'],
      ),
      bookmarkId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bookmark_id'],
      ),
    );
  }

  @override
  $ForumThreadsTableTable createAlias(String alias) {
    return $ForumThreadsTableTable(attachedDatabase, alias);
  }
}

class ForumThreadsTableData extends DataClass
    implements Insertable<ForumThreadsTableData> {
  final String id;
  final String? courseId;
  final String title;
  final String description;
  final String authorName;
  final String? authorAvatar;
  final String createdAt;
  final int replyCount;
  final int upvotes;
  final int downvotes;

  /// Stored as string: 'answered' | 'unanswered'
  final int? threadId;

  /// Stored as string: 'answered' | 'unanswered'
  final String status;
  final String? imageUrl;
  final String? categorySlug;
  final String? contentHtml;
  final int? bookmarkId;
  const ForumThreadsTableData({
    required this.id,
    this.courseId,
    required this.title,
    required this.description,
    required this.authorName,
    this.authorAvatar,
    required this.createdAt,
    required this.replyCount,
    required this.upvotes,
    required this.downvotes,
    this.threadId,
    required this.status,
    this.imageUrl,
    this.categorySlug,
    this.contentHtml,
    this.bookmarkId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || courseId != null) {
      map['course_id'] = Variable<String>(courseId);
    }
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['author_name'] = Variable<String>(authorName);
    if (!nullToAbsent || authorAvatar != null) {
      map['author_avatar'] = Variable<String>(authorAvatar);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['reply_count'] = Variable<int>(replyCount);
    map['upvotes'] = Variable<int>(upvotes);
    map['downvotes'] = Variable<int>(downvotes);
    if (!nullToAbsent || threadId != null) {
      map['thread_id'] = Variable<int>(threadId);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    if (!nullToAbsent || categorySlug != null) {
      map['category_slug'] = Variable<String>(categorySlug);
    }
    if (!nullToAbsent || contentHtml != null) {
      map['content_html'] = Variable<String>(contentHtml);
    }
    if (!nullToAbsent || bookmarkId != null) {
      map['bookmark_id'] = Variable<int>(bookmarkId);
    }
    return map;
  }

  ForumThreadsTableCompanion toCompanion(bool nullToAbsent) {
    return ForumThreadsTableCompanion(
      id: Value(id),
      courseId: courseId == null && nullToAbsent
          ? const Value.absent()
          : Value(courseId),
      title: Value(title),
      description: Value(description),
      authorName: Value(authorName),
      authorAvatar: authorAvatar == null && nullToAbsent
          ? const Value.absent()
          : Value(authorAvatar),
      createdAt: Value(createdAt),
      replyCount: Value(replyCount),
      upvotes: Value(upvotes),
      downvotes: Value(downvotes),
      threadId: threadId == null && nullToAbsent
          ? const Value.absent()
          : Value(threadId),
      status: Value(status),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      categorySlug: categorySlug == null && nullToAbsent
          ? const Value.absent()
          : Value(categorySlug),
      contentHtml: contentHtml == null && nullToAbsent
          ? const Value.absent()
          : Value(contentHtml),
      bookmarkId: bookmarkId == null && nullToAbsent
          ? const Value.absent()
          : Value(bookmarkId),
    );
  }

  factory ForumThreadsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ForumThreadsTableData(
      id: serializer.fromJson<String>(json['id']),
      courseId: serializer.fromJson<String?>(json['courseId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      authorName: serializer.fromJson<String>(json['authorName']),
      authorAvatar: serializer.fromJson<String?>(json['authorAvatar']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      replyCount: serializer.fromJson<int>(json['replyCount']),
      upvotes: serializer.fromJson<int>(json['upvotes']),
      downvotes: serializer.fromJson<int>(json['downvotes']),
      threadId: serializer.fromJson<int?>(json['threadId']),
      status: serializer.fromJson<String>(json['status']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      categorySlug: serializer.fromJson<String?>(json['categorySlug']),
      contentHtml: serializer.fromJson<String?>(json['contentHtml']),
      bookmarkId: serializer.fromJson<int?>(json['bookmarkId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'courseId': serializer.toJson<String?>(courseId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'authorName': serializer.toJson<String>(authorName),
      'authorAvatar': serializer.toJson<String?>(authorAvatar),
      'createdAt': serializer.toJson<String>(createdAt),
      'replyCount': serializer.toJson<int>(replyCount),
      'upvotes': serializer.toJson<int>(upvotes),
      'downvotes': serializer.toJson<int>(downvotes),
      'threadId': serializer.toJson<int?>(threadId),
      'status': serializer.toJson<String>(status),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'categorySlug': serializer.toJson<String?>(categorySlug),
      'contentHtml': serializer.toJson<String?>(contentHtml),
      'bookmarkId': serializer.toJson<int?>(bookmarkId),
    };
  }

  ForumThreadsTableData copyWith({
    String? id,
    Value<String?> courseId = const Value.absent(),
    String? title,
    String? description,
    String? authorName,
    Value<String?> authorAvatar = const Value.absent(),
    String? createdAt,
    int? replyCount,
    int? upvotes,
    int? downvotes,
    Value<int?> threadId = const Value.absent(),
    String? status,
    Value<String?> imageUrl = const Value.absent(),
    Value<String?> categorySlug = const Value.absent(),
    Value<String?> contentHtml = const Value.absent(),
    Value<int?> bookmarkId = const Value.absent(),
  }) => ForumThreadsTableData(
    id: id ?? this.id,
    courseId: courseId.present ? courseId.value : this.courseId,
    title: title ?? this.title,
    description: description ?? this.description,
    authorName: authorName ?? this.authorName,
    authorAvatar: authorAvatar.present ? authorAvatar.value : this.authorAvatar,
    createdAt: createdAt ?? this.createdAt,
    replyCount: replyCount ?? this.replyCount,
    upvotes: upvotes ?? this.upvotes,
    downvotes: downvotes ?? this.downvotes,
    threadId: threadId.present ? threadId.value : this.threadId,
    status: status ?? this.status,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    categorySlug: categorySlug.present ? categorySlug.value : this.categorySlug,
    contentHtml: contentHtml.present ? contentHtml.value : this.contentHtml,
    bookmarkId: bookmarkId.present ? bookmarkId.value : this.bookmarkId,
  );
  ForumThreadsTableData copyWithCompanion(ForumThreadsTableCompanion data) {
    return ForumThreadsTableData(
      id: data.id.present ? data.id.value : this.id,
      courseId: data.courseId.present ? data.courseId.value : this.courseId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      authorName: data.authorName.present
          ? data.authorName.value
          : this.authorName,
      authorAvatar: data.authorAvatar.present
          ? data.authorAvatar.value
          : this.authorAvatar,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      replyCount: data.replyCount.present
          ? data.replyCount.value
          : this.replyCount,
      upvotes: data.upvotes.present ? data.upvotes.value : this.upvotes,
      downvotes: data.downvotes.present ? data.downvotes.value : this.downvotes,
      threadId: data.threadId.present ? data.threadId.value : this.threadId,
      status: data.status.present ? data.status.value : this.status,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      categorySlug: data.categorySlug.present
          ? data.categorySlug.value
          : this.categorySlug,
      contentHtml: data.contentHtml.present
          ? data.contentHtml.value
          : this.contentHtml,
      bookmarkId: data.bookmarkId.present
          ? data.bookmarkId.value
          : this.bookmarkId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ForumThreadsTableData(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('authorName: $authorName, ')
          ..write('authorAvatar: $authorAvatar, ')
          ..write('createdAt: $createdAt, ')
          ..write('replyCount: $replyCount, ')
          ..write('upvotes: $upvotes, ')
          ..write('downvotes: $downvotes, ')
          ..write('threadId: $threadId, ')
          ..write('status: $status, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('categorySlug: $categorySlug, ')
          ..write('contentHtml: $contentHtml, ')
          ..write('bookmarkId: $bookmarkId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    courseId,
    title,
    description,
    authorName,
    authorAvatar,
    createdAt,
    replyCount,
    upvotes,
    downvotes,
    threadId,
    status,
    imageUrl,
    categorySlug,
    contentHtml,
    bookmarkId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ForumThreadsTableData &&
          other.id == this.id &&
          other.courseId == this.courseId &&
          other.title == this.title &&
          other.description == this.description &&
          other.authorName == this.authorName &&
          other.authorAvatar == this.authorAvatar &&
          other.createdAt == this.createdAt &&
          other.replyCount == this.replyCount &&
          other.upvotes == this.upvotes &&
          other.downvotes == this.downvotes &&
          other.threadId == this.threadId &&
          other.status == this.status &&
          other.imageUrl == this.imageUrl &&
          other.categorySlug == this.categorySlug &&
          other.contentHtml == this.contentHtml &&
          other.bookmarkId == this.bookmarkId);
}

class ForumThreadsTableCompanion
    extends UpdateCompanion<ForumThreadsTableData> {
  final Value<String> id;
  final Value<String?> courseId;
  final Value<String> title;
  final Value<String> description;
  final Value<String> authorName;
  final Value<String?> authorAvatar;
  final Value<String> createdAt;
  final Value<int> replyCount;
  final Value<int> upvotes;
  final Value<int> downvotes;
  final Value<int?> threadId;
  final Value<String> status;
  final Value<String?> imageUrl;
  final Value<String?> categorySlug;
  final Value<String?> contentHtml;
  final Value<int?> bookmarkId;
  final Value<int> rowid;
  const ForumThreadsTableCompanion({
    this.id = const Value.absent(),
    this.courseId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.authorName = const Value.absent(),
    this.authorAvatar = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.replyCount = const Value.absent(),
    this.upvotes = const Value.absent(),
    this.downvotes = const Value.absent(),
    this.threadId = const Value.absent(),
    this.status = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.categorySlug = const Value.absent(),
    this.contentHtml = const Value.absent(),
    this.bookmarkId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ForumThreadsTableCompanion.insert({
    required String id,
    this.courseId = const Value.absent(),
    required String title,
    required String description,
    required String authorName,
    this.authorAvatar = const Value.absent(),
    required String createdAt,
    this.replyCount = const Value.absent(),
    this.upvotes = const Value.absent(),
    this.downvotes = const Value.absent(),
    this.threadId = const Value.absent(),
    required String status,
    this.imageUrl = const Value.absent(),
    this.categorySlug = const Value.absent(),
    this.contentHtml = const Value.absent(),
    this.bookmarkId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       description = Value(description),
       authorName = Value(authorName),
       createdAt = Value(createdAt),
       status = Value(status);
  static Insertable<ForumThreadsTableData> custom({
    Expression<String>? id,
    Expression<String>? courseId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? authorName,
    Expression<String>? authorAvatar,
    Expression<String>? createdAt,
    Expression<int>? replyCount,
    Expression<int>? upvotes,
    Expression<int>? downvotes,
    Expression<int>? threadId,
    Expression<String>? status,
    Expression<String>? imageUrl,
    Expression<String>? categorySlug,
    Expression<String>? contentHtml,
    Expression<int>? bookmarkId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (courseId != null) 'course_id': courseId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (authorName != null) 'author_name': authorName,
      if (authorAvatar != null) 'author_avatar': authorAvatar,
      if (createdAt != null) 'created_at': createdAt,
      if (replyCount != null) 'reply_count': replyCount,
      if (upvotes != null) 'upvotes': upvotes,
      if (downvotes != null) 'downvotes': downvotes,
      if (threadId != null) 'thread_id': threadId,
      if (status != null) 'status': status,
      if (imageUrl != null) 'image_url': imageUrl,
      if (categorySlug != null) 'category_slug': categorySlug,
      if (contentHtml != null) 'content_html': contentHtml,
      if (bookmarkId != null) 'bookmark_id': bookmarkId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ForumThreadsTableCompanion copyWith({
    Value<String>? id,
    Value<String?>? courseId,
    Value<String>? title,
    Value<String>? description,
    Value<String>? authorName,
    Value<String?>? authorAvatar,
    Value<String>? createdAt,
    Value<int>? replyCount,
    Value<int>? upvotes,
    Value<int>? downvotes,
    Value<int?>? threadId,
    Value<String>? status,
    Value<String?>? imageUrl,
    Value<String?>? categorySlug,
    Value<String?>? contentHtml,
    Value<int?>? bookmarkId,
    Value<int>? rowid,
  }) {
    return ForumThreadsTableCompanion(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      title: title ?? this.title,
      description: description ?? this.description,
      authorName: authorName ?? this.authorName,
      authorAvatar: authorAvatar ?? this.authorAvatar,
      createdAt: createdAt ?? this.createdAt,
      replyCount: replyCount ?? this.replyCount,
      upvotes: upvotes ?? this.upvotes,
      downvotes: downvotes ?? this.downvotes,
      threadId: threadId ?? this.threadId,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
      categorySlug: categorySlug ?? this.categorySlug,
      contentHtml: contentHtml ?? this.contentHtml,
      bookmarkId: bookmarkId ?? this.bookmarkId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (courseId.present) {
      map['course_id'] = Variable<String>(courseId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (authorName.present) {
      map['author_name'] = Variable<String>(authorName.value);
    }
    if (authorAvatar.present) {
      map['author_avatar'] = Variable<String>(authorAvatar.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (replyCount.present) {
      map['reply_count'] = Variable<int>(replyCount.value);
    }
    if (upvotes.present) {
      map['upvotes'] = Variable<int>(upvotes.value);
    }
    if (downvotes.present) {
      map['downvotes'] = Variable<int>(downvotes.value);
    }
    if (threadId.present) {
      map['thread_id'] = Variable<int>(threadId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (categorySlug.present) {
      map['category_slug'] = Variable<String>(categorySlug.value);
    }
    if (contentHtml.present) {
      map['content_html'] = Variable<String>(contentHtml.value);
    }
    if (bookmarkId.present) {
      map['bookmark_id'] = Variable<int>(bookmarkId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ForumThreadsTableCompanion(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('authorName: $authorName, ')
          ..write('authorAvatar: $authorAvatar, ')
          ..write('createdAt: $createdAt, ')
          ..write('replyCount: $replyCount, ')
          ..write('upvotes: $upvotes, ')
          ..write('downvotes: $downvotes, ')
          ..write('threadId: $threadId, ')
          ..write('status: $status, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('categorySlug: $categorySlug, ')
          ..write('contentHtml: $contentHtml, ')
          ..write('bookmarkId: $bookmarkId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ForumCommentsTableTable extends ForumCommentsTable
    with TableInfo<$ForumCommentsTableTable, ForumCommentsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ForumCommentsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _threadIdMeta = const VerificationMeta(
    'threadId',
  );
  @override
  late final GeneratedColumn<int> threadId = GeneratedColumn<int>(
    'thread_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorNameMeta = const VerificationMeta(
    'authorName',
  );
  @override
  late final GeneratedColumn<String> authorName = GeneratedColumn<String>(
    'author_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorAvatarMeta = const VerificationMeta(
    'authorAvatar',
  );
  @override
  late final GeneratedColumn<String> authorAvatar = GeneratedColumn<String>(
    'author_avatar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _upvotesMeta = const VerificationMeta(
    'upvotes',
  );
  @override
  late final GeneratedColumn<int> upvotes = GeneratedColumn<int>(
    'upvotes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _downvotesMeta = const VerificationMeta(
    'downvotes',
  );
  @override
  late final GeneratedColumn<int> downvotes = GeneratedColumn<int>(
    'downvotes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isInstructorMeta = const VerificationMeta(
    'isInstructor',
  );
  @override
  late final GeneratedColumn<bool> isInstructor = GeneratedColumn<bool>(
    'is_instructor',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_instructor" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isPublicMeta = const VerificationMeta(
    'isPublic',
  );
  @override
  late final GeneratedColumn<bool> isPublic = GeneratedColumn<bool>(
    'is_public',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_public" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    threadId,
    authorName,
    authorAvatar,
    content,
    createdAt,
    upvotes,
    downvotes,
    isInstructor,
    isPublic,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'forum_comments_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ForumCommentsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('thread_id')) {
      context.handle(
        _threadIdMeta,
        threadId.isAcceptableOrUnknown(data['thread_id']!, _threadIdMeta),
      );
    } else if (isInserting) {
      context.missing(_threadIdMeta);
    }
    if (data.containsKey('author_name')) {
      context.handle(
        _authorNameMeta,
        authorName.isAcceptableOrUnknown(data['author_name']!, _authorNameMeta),
      );
    } else if (isInserting) {
      context.missing(_authorNameMeta);
    }
    if (data.containsKey('author_avatar')) {
      context.handle(
        _authorAvatarMeta,
        authorAvatar.isAcceptableOrUnknown(
          data['author_avatar']!,
          _authorAvatarMeta,
        ),
      );
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('upvotes')) {
      context.handle(
        _upvotesMeta,
        upvotes.isAcceptableOrUnknown(data['upvotes']!, _upvotesMeta),
      );
    }
    if (data.containsKey('downvotes')) {
      context.handle(
        _downvotesMeta,
        downvotes.isAcceptableOrUnknown(data['downvotes']!, _downvotesMeta),
      );
    }
    if (data.containsKey('is_instructor')) {
      context.handle(
        _isInstructorMeta,
        isInstructor.isAcceptableOrUnknown(
          data['is_instructor']!,
          _isInstructorMeta,
        ),
      );
    }
    if (data.containsKey('is_public')) {
      context.handle(
        _isPublicMeta,
        isPublic.isAcceptableOrUnknown(data['is_public']!, _isPublicMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ForumCommentsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ForumCommentsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      threadId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}thread_id'],
      )!,
      authorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_name'],
      )!,
      authorAvatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_avatar'],
      ),
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      upvotes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}upvotes'],
      )!,
      downvotes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}downvotes'],
      )!,
      isInstructor: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_instructor'],
      )!,
      isPublic: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_public'],
      )!,
    );
  }

  @override
  $ForumCommentsTableTable createAlias(String alias) {
    return $ForumCommentsTableTable(attachedDatabase, alias);
  }
}

class ForumCommentsTableData extends DataClass
    implements Insertable<ForumCommentsTableData> {
  final String id;
  final int threadId;
  final String authorName;
  final String? authorAvatar;
  final String content;
  final String createdAt;
  final int upvotes;
  final int downvotes;
  final bool isInstructor;
  final bool isPublic;
  const ForumCommentsTableData({
    required this.id,
    required this.threadId,
    required this.authorName,
    this.authorAvatar,
    required this.content,
    required this.createdAt,
    required this.upvotes,
    required this.downvotes,
    required this.isInstructor,
    required this.isPublic,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['thread_id'] = Variable<int>(threadId);
    map['author_name'] = Variable<String>(authorName);
    if (!nullToAbsent || authorAvatar != null) {
      map['author_avatar'] = Variable<String>(authorAvatar);
    }
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<String>(createdAt);
    map['upvotes'] = Variable<int>(upvotes);
    map['downvotes'] = Variable<int>(downvotes);
    map['is_instructor'] = Variable<bool>(isInstructor);
    map['is_public'] = Variable<bool>(isPublic);
    return map;
  }

  ForumCommentsTableCompanion toCompanion(bool nullToAbsent) {
    return ForumCommentsTableCompanion(
      id: Value(id),
      threadId: Value(threadId),
      authorName: Value(authorName),
      authorAvatar: authorAvatar == null && nullToAbsent
          ? const Value.absent()
          : Value(authorAvatar),
      content: Value(content),
      createdAt: Value(createdAt),
      upvotes: Value(upvotes),
      downvotes: Value(downvotes),
      isInstructor: Value(isInstructor),
      isPublic: Value(isPublic),
    );
  }

  factory ForumCommentsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ForumCommentsTableData(
      id: serializer.fromJson<String>(json['id']),
      threadId: serializer.fromJson<int>(json['threadId']),
      authorName: serializer.fromJson<String>(json['authorName']),
      authorAvatar: serializer.fromJson<String?>(json['authorAvatar']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      upvotes: serializer.fromJson<int>(json['upvotes']),
      downvotes: serializer.fromJson<int>(json['downvotes']),
      isInstructor: serializer.fromJson<bool>(json['isInstructor']),
      isPublic: serializer.fromJson<bool>(json['isPublic']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'threadId': serializer.toJson<int>(threadId),
      'authorName': serializer.toJson<String>(authorName),
      'authorAvatar': serializer.toJson<String?>(authorAvatar),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<String>(createdAt),
      'upvotes': serializer.toJson<int>(upvotes),
      'downvotes': serializer.toJson<int>(downvotes),
      'isInstructor': serializer.toJson<bool>(isInstructor),
      'isPublic': serializer.toJson<bool>(isPublic),
    };
  }

  ForumCommentsTableData copyWith({
    String? id,
    int? threadId,
    String? authorName,
    Value<String?> authorAvatar = const Value.absent(),
    String? content,
    String? createdAt,
    int? upvotes,
    int? downvotes,
    bool? isInstructor,
    bool? isPublic,
  }) => ForumCommentsTableData(
    id: id ?? this.id,
    threadId: threadId ?? this.threadId,
    authorName: authorName ?? this.authorName,
    authorAvatar: authorAvatar.present ? authorAvatar.value : this.authorAvatar,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
    upvotes: upvotes ?? this.upvotes,
    downvotes: downvotes ?? this.downvotes,
    isInstructor: isInstructor ?? this.isInstructor,
    isPublic: isPublic ?? this.isPublic,
  );
  ForumCommentsTableData copyWithCompanion(ForumCommentsTableCompanion data) {
    return ForumCommentsTableData(
      id: data.id.present ? data.id.value : this.id,
      threadId: data.threadId.present ? data.threadId.value : this.threadId,
      authorName: data.authorName.present
          ? data.authorName.value
          : this.authorName,
      authorAvatar: data.authorAvatar.present
          ? data.authorAvatar.value
          : this.authorAvatar,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      upvotes: data.upvotes.present ? data.upvotes.value : this.upvotes,
      downvotes: data.downvotes.present ? data.downvotes.value : this.downvotes,
      isInstructor: data.isInstructor.present
          ? data.isInstructor.value
          : this.isInstructor,
      isPublic: data.isPublic.present ? data.isPublic.value : this.isPublic,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ForumCommentsTableData(')
          ..write('id: $id, ')
          ..write('threadId: $threadId, ')
          ..write('authorName: $authorName, ')
          ..write('authorAvatar: $authorAvatar, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('upvotes: $upvotes, ')
          ..write('downvotes: $downvotes, ')
          ..write('isInstructor: $isInstructor, ')
          ..write('isPublic: $isPublic')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    threadId,
    authorName,
    authorAvatar,
    content,
    createdAt,
    upvotes,
    downvotes,
    isInstructor,
    isPublic,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ForumCommentsTableData &&
          other.id == this.id &&
          other.threadId == this.threadId &&
          other.authorName == this.authorName &&
          other.authorAvatar == this.authorAvatar &&
          other.content == this.content &&
          other.createdAt == this.createdAt &&
          other.upvotes == this.upvotes &&
          other.downvotes == this.downvotes &&
          other.isInstructor == this.isInstructor &&
          other.isPublic == this.isPublic);
}

class ForumCommentsTableCompanion
    extends UpdateCompanion<ForumCommentsTableData> {
  final Value<String> id;
  final Value<int> threadId;
  final Value<String> authorName;
  final Value<String?> authorAvatar;
  final Value<String> content;
  final Value<String> createdAt;
  final Value<int> upvotes;
  final Value<int> downvotes;
  final Value<bool> isInstructor;
  final Value<bool> isPublic;
  final Value<int> rowid;
  const ForumCommentsTableCompanion({
    this.id = const Value.absent(),
    this.threadId = const Value.absent(),
    this.authorName = const Value.absent(),
    this.authorAvatar = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.upvotes = const Value.absent(),
    this.downvotes = const Value.absent(),
    this.isInstructor = const Value.absent(),
    this.isPublic = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ForumCommentsTableCompanion.insert({
    required String id,
    required int threadId,
    required String authorName,
    this.authorAvatar = const Value.absent(),
    required String content,
    required String createdAt,
    this.upvotes = const Value.absent(),
    this.downvotes = const Value.absent(),
    this.isInstructor = const Value.absent(),
    this.isPublic = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       threadId = Value(threadId),
       authorName = Value(authorName),
       content = Value(content),
       createdAt = Value(createdAt);
  static Insertable<ForumCommentsTableData> custom({
    Expression<String>? id,
    Expression<int>? threadId,
    Expression<String>? authorName,
    Expression<String>? authorAvatar,
    Expression<String>? content,
    Expression<String>? createdAt,
    Expression<int>? upvotes,
    Expression<int>? downvotes,
    Expression<bool>? isInstructor,
    Expression<bool>? isPublic,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (threadId != null) 'thread_id': threadId,
      if (authorName != null) 'author_name': authorName,
      if (authorAvatar != null) 'author_avatar': authorAvatar,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
      if (upvotes != null) 'upvotes': upvotes,
      if (downvotes != null) 'downvotes': downvotes,
      if (isInstructor != null) 'is_instructor': isInstructor,
      if (isPublic != null) 'is_public': isPublic,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ForumCommentsTableCompanion copyWith({
    Value<String>? id,
    Value<int>? threadId,
    Value<String>? authorName,
    Value<String?>? authorAvatar,
    Value<String>? content,
    Value<String>? createdAt,
    Value<int>? upvotes,
    Value<int>? downvotes,
    Value<bool>? isInstructor,
    Value<bool>? isPublic,
    Value<int>? rowid,
  }) {
    return ForumCommentsTableCompanion(
      id: id ?? this.id,
      threadId: threadId ?? this.threadId,
      authorName: authorName ?? this.authorName,
      authorAvatar: authorAvatar ?? this.authorAvatar,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      upvotes: upvotes ?? this.upvotes,
      downvotes: downvotes ?? this.downvotes,
      isInstructor: isInstructor ?? this.isInstructor,
      isPublic: isPublic ?? this.isPublic,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (threadId.present) {
      map['thread_id'] = Variable<int>(threadId.value);
    }
    if (authorName.present) {
      map['author_name'] = Variable<String>(authorName.value);
    }
    if (authorAvatar.present) {
      map['author_avatar'] = Variable<String>(authorAvatar.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (upvotes.present) {
      map['upvotes'] = Variable<int>(upvotes.value);
    }
    if (downvotes.present) {
      map['downvotes'] = Variable<int>(downvotes.value);
    }
    if (isInstructor.present) {
      map['is_instructor'] = Variable<bool>(isInstructor.value);
    }
    if (isPublic.present) {
      map['is_public'] = Variable<bool>(isPublic.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ForumCommentsTableCompanion(')
          ..write('id: $id, ')
          ..write('threadId: $threadId, ')
          ..write('authorName: $authorName, ')
          ..write('authorAvatar: $authorAvatar, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('upvotes: $upvotes, ')
          ..write('downvotes: $downvotes, ')
          ..write('isInstructor: $isInstructor, ')
          ..write('isPublic: $isPublic, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserProgressTableTable extends UserProgressTable
    with TableInfo<$UserProgressTableTable, UserProgressTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProgressTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courseIdMeta = const VerificationMeta(
    'courseId',
  );
  @override
  late final GeneratedColumn<String> courseId = GeneratedColumn<String>(
    'course_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _percentCompleteMeta = const VerificationMeta(
    'percentComplete',
  );
  @override
  late final GeneratedColumn<int> percentComplete = GeneratedColumn<int>(
    'percent_complete',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastAccessedAtMeta = const VerificationMeta(
    'lastAccessedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastAccessedAt =
      GeneratedColumn<DateTime>(
        'last_accessed_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    lessonId,
    courseId,
    percentComplete,
    lastAccessedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_progress_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProgressTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('course_id')) {
      context.handle(
        _courseIdMeta,
        courseId.isAcceptableOrUnknown(data['course_id']!, _courseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_courseIdMeta);
    }
    if (data.containsKey('percent_complete')) {
      context.handle(
        _percentCompleteMeta,
        percentComplete.isAcceptableOrUnknown(
          data['percent_complete']!,
          _percentCompleteMeta,
        ),
      );
    }
    if (data.containsKey('last_accessed_at')) {
      context.handle(
        _lastAccessedAtMeta,
        lastAccessedAt.isAcceptableOrUnknown(
          data['last_accessed_at']!,
          _lastAccessedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastAccessedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, lessonId};
  @override
  UserProgressTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProgressTableData(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      courseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course_id'],
      )!,
      percentComplete: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}percent_complete'],
      )!,
      lastAccessedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_accessed_at'],
      )!,
    );
  }

  @override
  $UserProgressTableTable createAlias(String alias) {
    return $UserProgressTableTable(attachedDatabase, alias);
  }
}

class UserProgressTableData extends DataClass
    implements Insertable<UserProgressTableData> {
  final String userId;
  final String lessonId;
  final String courseId;
  final int percentComplete;
  final DateTime lastAccessedAt;
  const UserProgressTableData({
    required this.userId,
    required this.lessonId,
    required this.courseId,
    required this.percentComplete,
    required this.lastAccessedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['lesson_id'] = Variable<String>(lessonId);
    map['course_id'] = Variable<String>(courseId);
    map['percent_complete'] = Variable<int>(percentComplete);
    map['last_accessed_at'] = Variable<DateTime>(lastAccessedAt);
    return map;
  }

  UserProgressTableCompanion toCompanion(bool nullToAbsent) {
    return UserProgressTableCompanion(
      userId: Value(userId),
      lessonId: Value(lessonId),
      courseId: Value(courseId),
      percentComplete: Value(percentComplete),
      lastAccessedAt: Value(lastAccessedAt),
    );
  }

  factory UserProgressTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProgressTableData(
      userId: serializer.fromJson<String>(json['userId']),
      lessonId: serializer.fromJson<String>(json['lessonId']),
      courseId: serializer.fromJson<String>(json['courseId']),
      percentComplete: serializer.fromJson<int>(json['percentComplete']),
      lastAccessedAt: serializer.fromJson<DateTime>(json['lastAccessedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'lessonId': serializer.toJson<String>(lessonId),
      'courseId': serializer.toJson<String>(courseId),
      'percentComplete': serializer.toJson<int>(percentComplete),
      'lastAccessedAt': serializer.toJson<DateTime>(lastAccessedAt),
    };
  }

  UserProgressTableData copyWith({
    String? userId,
    String? lessonId,
    String? courseId,
    int? percentComplete,
    DateTime? lastAccessedAt,
  }) => UserProgressTableData(
    userId: userId ?? this.userId,
    lessonId: lessonId ?? this.lessonId,
    courseId: courseId ?? this.courseId,
    percentComplete: percentComplete ?? this.percentComplete,
    lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
  );
  UserProgressTableData copyWithCompanion(UserProgressTableCompanion data) {
    return UserProgressTableData(
      userId: data.userId.present ? data.userId.value : this.userId,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      courseId: data.courseId.present ? data.courseId.value : this.courseId,
      percentComplete: data.percentComplete.present
          ? data.percentComplete.value
          : this.percentComplete,
      lastAccessedAt: data.lastAccessedAt.present
          ? data.lastAccessedAt.value
          : this.lastAccessedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProgressTableData(')
          ..write('userId: $userId, ')
          ..write('lessonId: $lessonId, ')
          ..write('courseId: $courseId, ')
          ..write('percentComplete: $percentComplete, ')
          ..write('lastAccessedAt: $lastAccessedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(userId, lessonId, courseId, percentComplete, lastAccessedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProgressTableData &&
          other.userId == this.userId &&
          other.lessonId == this.lessonId &&
          other.courseId == this.courseId &&
          other.percentComplete == this.percentComplete &&
          other.lastAccessedAt == this.lastAccessedAt);
}

class UserProgressTableCompanion
    extends UpdateCompanion<UserProgressTableData> {
  final Value<String> userId;
  final Value<String> lessonId;
  final Value<String> courseId;
  final Value<int> percentComplete;
  final Value<DateTime> lastAccessedAt;
  final Value<int> rowid;
  const UserProgressTableCompanion({
    this.userId = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.courseId = const Value.absent(),
    this.percentComplete = const Value.absent(),
    this.lastAccessedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserProgressTableCompanion.insert({
    required String userId,
    required String lessonId,
    required String courseId,
    this.percentComplete = const Value.absent(),
    required DateTime lastAccessedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       lessonId = Value(lessonId),
       courseId = Value(courseId),
       lastAccessedAt = Value(lastAccessedAt);
  static Insertable<UserProgressTableData> custom({
    Expression<String>? userId,
    Expression<String>? lessonId,
    Expression<String>? courseId,
    Expression<int>? percentComplete,
    Expression<DateTime>? lastAccessedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (lessonId != null) 'lesson_id': lessonId,
      if (courseId != null) 'course_id': courseId,
      if (percentComplete != null) 'percent_complete': percentComplete,
      if (lastAccessedAt != null) 'last_accessed_at': lastAccessedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserProgressTableCompanion copyWith({
    Value<String>? userId,
    Value<String>? lessonId,
    Value<String>? courseId,
    Value<int>? percentComplete,
    Value<DateTime>? lastAccessedAt,
    Value<int>? rowid,
  }) {
    return UserProgressTableCompanion(
      userId: userId ?? this.userId,
      lessonId: lessonId ?? this.lessonId,
      courseId: courseId ?? this.courseId,
      percentComplete: percentComplete ?? this.percentComplete,
      lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (courseId.present) {
      map['course_id'] = Variable<String>(courseId.value);
    }
    if (percentComplete.present) {
      map['percent_complete'] = Variable<int>(percentComplete.value);
    }
    if (lastAccessedAt.present) {
      map['last_accessed_at'] = Variable<DateTime>(lastAccessedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProgressTableCompanion(')
          ..write('userId: $userId, ')
          ..write('lessonId: $lessonId, ')
          ..write('courseId: $courseId, ')
          ..write('percentComplete: $percentComplete, ')
          ..write('lastAccessedAt: $lastAccessedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettingsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _appearanceModeMeta = const VerificationMeta(
    'appearanceMode',
  );
  @override
  late final GeneratedColumn<String> appearanceMode = GeneratedColumn<String>(
    'appearance_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(AppSettingsDefaults.appearanceMode),
  );
  static const VerificationMeta _videoQualityMeta = const VerificationMeta(
    'videoQuality',
  );
  @override
  late final GeneratedColumn<String> videoQuality = GeneratedColumn<String>(
    'video_quality',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(AppSettingsDefaults.videoQuality),
  );
  static const VerificationMeta _autoPlayNextMeta = const VerificationMeta(
    'autoPlayNext',
  );
  @override
  late final GeneratedColumn<bool> autoPlayNext = GeneratedColumn<bool>(
    'auto_play_next',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_play_next" IN (0, 1))',
    ),
    defaultValue: const Constant(AppSettingsDefaults.autoPlayNext),
  );
  static const VerificationMeta _textSizeMeta = const VerificationMeta(
    'textSize',
  );
  @override
  late final GeneratedColumn<String> textSize = GeneratedColumn<String>(
    'text_size',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(AppSettingsDefaults.textSize),
  );
  static const VerificationMeta _highContrastMeta = const VerificationMeta(
    'highContrast',
  );
  @override
  late final GeneratedColumn<bool> highContrast = GeneratedColumn<bool>(
    'high_contrast',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("high_contrast" IN (0, 1))',
    ),
    defaultValue: const Constant(AppSettingsDefaults.highContrast),
  );
  static const VerificationMeta _appLanguageMeta = const VerificationMeta(
    'appLanguage',
  );
  @override
  late final GeneratedColumn<String> appLanguage = GeneratedColumn<String>(
    'app_language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(AppSettingsDefaults.appLanguage),
  );
  static const VerificationMeta _rememberPlaybackSpeedMeta =
      const VerificationMeta('rememberPlaybackSpeed');
  @override
  late final GeneratedColumn<bool> rememberPlaybackSpeed =
      GeneratedColumn<bool>(
        'remember_playback_speed',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("remember_playback_speed" IN (0, 1))',
        ),
        defaultValue: const Constant(AppSettingsDefaults.rememberPlaybackSpeed),
      );
  static const VerificationMeta _globalPlaybackSpeedMeta =
      const VerificationMeta('globalPlaybackSpeed');
  @override
  late final GeneratedColumn<double> globalPlaybackSpeed =
      GeneratedColumn<double>(
        'global_playback_speed',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _quizModeAttemptsJsonMeta =
      const VerificationMeta('quizModeAttemptsJson');
  @override
  late final GeneratedColumn<String> quizModeAttemptsJson =
      GeneratedColumn<String>(
        'quiz_mode_attempts_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    appearanceMode,
    videoQuality,
    autoPlayNext,
    textSize,
    highContrast,
    appLanguage,
    rememberPlaybackSpeed,
    globalPlaybackSpeed,
    quizModeAttemptsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('appearance_mode')) {
      context.handle(
        _appearanceModeMeta,
        appearanceMode.isAcceptableOrUnknown(
          data['appearance_mode']!,
          _appearanceModeMeta,
        ),
      );
    }
    if (data.containsKey('video_quality')) {
      context.handle(
        _videoQualityMeta,
        videoQuality.isAcceptableOrUnknown(
          data['video_quality']!,
          _videoQualityMeta,
        ),
      );
    }
    if (data.containsKey('auto_play_next')) {
      context.handle(
        _autoPlayNextMeta,
        autoPlayNext.isAcceptableOrUnknown(
          data['auto_play_next']!,
          _autoPlayNextMeta,
        ),
      );
    }
    if (data.containsKey('text_size')) {
      context.handle(
        _textSizeMeta,
        textSize.isAcceptableOrUnknown(data['text_size']!, _textSizeMeta),
      );
    }
    if (data.containsKey('high_contrast')) {
      context.handle(
        _highContrastMeta,
        highContrast.isAcceptableOrUnknown(
          data['high_contrast']!,
          _highContrastMeta,
        ),
      );
    }
    if (data.containsKey('app_language')) {
      context.handle(
        _appLanguageMeta,
        appLanguage.isAcceptableOrUnknown(
          data['app_language']!,
          _appLanguageMeta,
        ),
      );
    }
    if (data.containsKey('remember_playback_speed')) {
      context.handle(
        _rememberPlaybackSpeedMeta,
        rememberPlaybackSpeed.isAcceptableOrUnknown(
          data['remember_playback_speed']!,
          _rememberPlaybackSpeedMeta,
        ),
      );
    }
    if (data.containsKey('global_playback_speed')) {
      context.handle(
        _globalPlaybackSpeedMeta,
        globalPlaybackSpeed.isAcceptableOrUnknown(
          data['global_playback_speed']!,
          _globalPlaybackSpeedMeta,
        ),
      );
    }
    if (data.containsKey('quiz_mode_attempts_json')) {
      context.handle(
        _quizModeAttemptsJsonMeta,
        quizModeAttemptsJson.isAcceptableOrUnknown(
          data['quiz_mode_attempts_json']!,
          _quizModeAttemptsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      appearanceMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}appearance_mode'],
      )!,
      videoQuality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_quality'],
      )!,
      autoPlayNext: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_play_next'],
      )!,
      textSize: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_size'],
      )!,
      highContrast: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}high_contrast'],
      )!,
      appLanguage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_language'],
      )!,
      rememberPlaybackSpeed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}remember_playback_speed'],
      )!,
      globalPlaybackSpeed: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}global_playback_speed'],
      ),
      quizModeAttemptsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quiz_mode_attempts_json'],
      ),
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class AppSettingsTableData extends DataClass
    implements Insertable<AppSettingsTableData> {
  final int id;
  final String appearanceMode;
  final String videoQuality;
  final bool autoPlayNext;
  final String textSize;
  final bool highContrast;
  final String appLanguage;
  final bool rememberPlaybackSpeed;

  /// Last-used global playback speed (e.g. 2.0). Null when not set.
  final double? globalPlaybackSpeed;

  /// JSON-encoded map of attemptId → true for quiz-mode attempts.
  /// Used to restore quiz mode on resume when the backend drops `attempt_type`.
  final String? quizModeAttemptsJson;
  const AppSettingsTableData({
    required this.id,
    required this.appearanceMode,
    required this.videoQuality,
    required this.autoPlayNext,
    required this.textSize,
    required this.highContrast,
    required this.appLanguage,
    required this.rememberPlaybackSpeed,
    this.globalPlaybackSpeed,
    this.quizModeAttemptsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['appearance_mode'] = Variable<String>(appearanceMode);
    map['video_quality'] = Variable<String>(videoQuality);
    map['auto_play_next'] = Variable<bool>(autoPlayNext);
    map['text_size'] = Variable<String>(textSize);
    map['high_contrast'] = Variable<bool>(highContrast);
    map['app_language'] = Variable<String>(appLanguage);
    map['remember_playback_speed'] = Variable<bool>(rememberPlaybackSpeed);
    if (!nullToAbsent || globalPlaybackSpeed != null) {
      map['global_playback_speed'] = Variable<double>(globalPlaybackSpeed);
    }
    if (!nullToAbsent || quizModeAttemptsJson != null) {
      map['quiz_mode_attempts_json'] = Variable<String>(quizModeAttemptsJson);
    }
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      id: Value(id),
      appearanceMode: Value(appearanceMode),
      videoQuality: Value(videoQuality),
      autoPlayNext: Value(autoPlayNext),
      textSize: Value(textSize),
      highContrast: Value(highContrast),
      appLanguage: Value(appLanguage),
      rememberPlaybackSpeed: Value(rememberPlaybackSpeed),
      globalPlaybackSpeed: globalPlaybackSpeed == null && nullToAbsent
          ? const Value.absent()
          : Value(globalPlaybackSpeed),
      quizModeAttemptsJson: quizModeAttemptsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(quizModeAttemptsJson),
    );
  }

  factory AppSettingsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsTableData(
      id: serializer.fromJson<int>(json['id']),
      appearanceMode: serializer.fromJson<String>(json['appearanceMode']),
      videoQuality: serializer.fromJson<String>(json['videoQuality']),
      autoPlayNext: serializer.fromJson<bool>(json['autoPlayNext']),
      textSize: serializer.fromJson<String>(json['textSize']),
      highContrast: serializer.fromJson<bool>(json['highContrast']),
      appLanguage: serializer.fromJson<String>(json['appLanguage']),
      rememberPlaybackSpeed: serializer.fromJson<bool>(
        json['rememberPlaybackSpeed'],
      ),
      globalPlaybackSpeed: serializer.fromJson<double?>(
        json['globalPlaybackSpeed'],
      ),
      quizModeAttemptsJson: serializer.fromJson<String?>(
        json['quizModeAttemptsJson'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'appearanceMode': serializer.toJson<String>(appearanceMode),
      'videoQuality': serializer.toJson<String>(videoQuality),
      'autoPlayNext': serializer.toJson<bool>(autoPlayNext),
      'textSize': serializer.toJson<String>(textSize),
      'highContrast': serializer.toJson<bool>(highContrast),
      'appLanguage': serializer.toJson<String>(appLanguage),
      'rememberPlaybackSpeed': serializer.toJson<bool>(rememberPlaybackSpeed),
      'globalPlaybackSpeed': serializer.toJson<double?>(globalPlaybackSpeed),
      'quizModeAttemptsJson': serializer.toJson<String?>(quizModeAttemptsJson),
    };
  }

  AppSettingsTableData copyWith({
    int? id,
    String? appearanceMode,
    String? videoQuality,
    bool? autoPlayNext,
    String? textSize,
    bool? highContrast,
    String? appLanguage,
    bool? rememberPlaybackSpeed,
    Value<double?> globalPlaybackSpeed = const Value.absent(),
    Value<String?> quizModeAttemptsJson = const Value.absent(),
  }) => AppSettingsTableData(
    id: id ?? this.id,
    appearanceMode: appearanceMode ?? this.appearanceMode,
    videoQuality: videoQuality ?? this.videoQuality,
    autoPlayNext: autoPlayNext ?? this.autoPlayNext,
    textSize: textSize ?? this.textSize,
    highContrast: highContrast ?? this.highContrast,
    appLanguage: appLanguage ?? this.appLanguage,
    rememberPlaybackSpeed: rememberPlaybackSpeed ?? this.rememberPlaybackSpeed,
    globalPlaybackSpeed: globalPlaybackSpeed.present
        ? globalPlaybackSpeed.value
        : this.globalPlaybackSpeed,
    quizModeAttemptsJson: quizModeAttemptsJson.present
        ? quizModeAttemptsJson.value
        : this.quizModeAttemptsJson,
  );
  AppSettingsTableData copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSettingsTableData(
      id: data.id.present ? data.id.value : this.id,
      appearanceMode: data.appearanceMode.present
          ? data.appearanceMode.value
          : this.appearanceMode,
      videoQuality: data.videoQuality.present
          ? data.videoQuality.value
          : this.videoQuality,
      autoPlayNext: data.autoPlayNext.present
          ? data.autoPlayNext.value
          : this.autoPlayNext,
      textSize: data.textSize.present ? data.textSize.value : this.textSize,
      highContrast: data.highContrast.present
          ? data.highContrast.value
          : this.highContrast,
      appLanguage: data.appLanguage.present
          ? data.appLanguage.value
          : this.appLanguage,
      rememberPlaybackSpeed: data.rememberPlaybackSpeed.present
          ? data.rememberPlaybackSpeed.value
          : this.rememberPlaybackSpeed,
      globalPlaybackSpeed: data.globalPlaybackSpeed.present
          ? data.globalPlaybackSpeed.value
          : this.globalPlaybackSpeed,
      quizModeAttemptsJson: data.quizModeAttemptsJson.present
          ? data.quizModeAttemptsJson.value
          : this.quizModeAttemptsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableData(')
          ..write('id: $id, ')
          ..write('appearanceMode: $appearanceMode, ')
          ..write('videoQuality: $videoQuality, ')
          ..write('autoPlayNext: $autoPlayNext, ')
          ..write('textSize: $textSize, ')
          ..write('highContrast: $highContrast, ')
          ..write('appLanguage: $appLanguage, ')
          ..write('rememberPlaybackSpeed: $rememberPlaybackSpeed, ')
          ..write('globalPlaybackSpeed: $globalPlaybackSpeed, ')
          ..write('quizModeAttemptsJson: $quizModeAttemptsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    appearanceMode,
    videoQuality,
    autoPlayNext,
    textSize,
    highContrast,
    appLanguage,
    rememberPlaybackSpeed,
    globalPlaybackSpeed,
    quizModeAttemptsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsTableData &&
          other.id == this.id &&
          other.appearanceMode == this.appearanceMode &&
          other.videoQuality == this.videoQuality &&
          other.autoPlayNext == this.autoPlayNext &&
          other.textSize == this.textSize &&
          other.highContrast == this.highContrast &&
          other.appLanguage == this.appLanguage &&
          other.rememberPlaybackSpeed == this.rememberPlaybackSpeed &&
          other.globalPlaybackSpeed == this.globalPlaybackSpeed &&
          other.quizModeAttemptsJson == this.quizModeAttemptsJson);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettingsTableData> {
  final Value<int> id;
  final Value<String> appearanceMode;
  final Value<String> videoQuality;
  final Value<bool> autoPlayNext;
  final Value<String> textSize;
  final Value<bool> highContrast;
  final Value<String> appLanguage;
  final Value<bool> rememberPlaybackSpeed;
  final Value<double?> globalPlaybackSpeed;
  final Value<String?> quizModeAttemptsJson;
  const AppSettingsTableCompanion({
    this.id = const Value.absent(),
    this.appearanceMode = const Value.absent(),
    this.videoQuality = const Value.absent(),
    this.autoPlayNext = const Value.absent(),
    this.textSize = const Value.absent(),
    this.highContrast = const Value.absent(),
    this.appLanguage = const Value.absent(),
    this.rememberPlaybackSpeed = const Value.absent(),
    this.globalPlaybackSpeed = const Value.absent(),
    this.quizModeAttemptsJson = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    this.id = const Value.absent(),
    this.appearanceMode = const Value.absent(),
    this.videoQuality = const Value.absent(),
    this.autoPlayNext = const Value.absent(),
    this.textSize = const Value.absent(),
    this.highContrast = const Value.absent(),
    this.appLanguage = const Value.absent(),
    this.rememberPlaybackSpeed = const Value.absent(),
    this.globalPlaybackSpeed = const Value.absent(),
    this.quizModeAttemptsJson = const Value.absent(),
  });
  static Insertable<AppSettingsTableData> custom({
    Expression<int>? id,
    Expression<String>? appearanceMode,
    Expression<String>? videoQuality,
    Expression<bool>? autoPlayNext,
    Expression<String>? textSize,
    Expression<bool>? highContrast,
    Expression<String>? appLanguage,
    Expression<bool>? rememberPlaybackSpeed,
    Expression<double>? globalPlaybackSpeed,
    Expression<String>? quizModeAttemptsJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (appearanceMode != null) 'appearance_mode': appearanceMode,
      if (videoQuality != null) 'video_quality': videoQuality,
      if (autoPlayNext != null) 'auto_play_next': autoPlayNext,
      if (textSize != null) 'text_size': textSize,
      if (highContrast != null) 'high_contrast': highContrast,
      if (appLanguage != null) 'app_language': appLanguage,
      if (rememberPlaybackSpeed != null)
        'remember_playback_speed': rememberPlaybackSpeed,
      if (globalPlaybackSpeed != null)
        'global_playback_speed': globalPlaybackSpeed,
      if (quizModeAttemptsJson != null)
        'quiz_mode_attempts_json': quizModeAttemptsJson,
    });
  }

  AppSettingsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? appearanceMode,
    Value<String>? videoQuality,
    Value<bool>? autoPlayNext,
    Value<String>? textSize,
    Value<bool>? highContrast,
    Value<String>? appLanguage,
    Value<bool>? rememberPlaybackSpeed,
    Value<double?>? globalPlaybackSpeed,
    Value<String?>? quizModeAttemptsJson,
  }) {
    return AppSettingsTableCompanion(
      id: id ?? this.id,
      appearanceMode: appearanceMode ?? this.appearanceMode,
      videoQuality: videoQuality ?? this.videoQuality,
      autoPlayNext: autoPlayNext ?? this.autoPlayNext,
      textSize: textSize ?? this.textSize,
      highContrast: highContrast ?? this.highContrast,
      appLanguage: appLanguage ?? this.appLanguage,
      rememberPlaybackSpeed:
          rememberPlaybackSpeed ?? this.rememberPlaybackSpeed,
      globalPlaybackSpeed: globalPlaybackSpeed ?? this.globalPlaybackSpeed,
      quizModeAttemptsJson: quizModeAttemptsJson ?? this.quizModeAttemptsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (appearanceMode.present) {
      map['appearance_mode'] = Variable<String>(appearanceMode.value);
    }
    if (videoQuality.present) {
      map['video_quality'] = Variable<String>(videoQuality.value);
    }
    if (autoPlayNext.present) {
      map['auto_play_next'] = Variable<bool>(autoPlayNext.value);
    }
    if (textSize.present) {
      map['text_size'] = Variable<String>(textSize.value);
    }
    if (highContrast.present) {
      map['high_contrast'] = Variable<bool>(highContrast.value);
    }
    if (appLanguage.present) {
      map['app_language'] = Variable<String>(appLanguage.value);
    }
    if (rememberPlaybackSpeed.present) {
      map['remember_playback_speed'] = Variable<bool>(
        rememberPlaybackSpeed.value,
      );
    }
    if (globalPlaybackSpeed.present) {
      map['global_playback_speed'] = Variable<double>(
        globalPlaybackSpeed.value,
      );
    }
    if (quizModeAttemptsJson.present) {
      map['quiz_mode_attempts_json'] = Variable<String>(
        quizModeAttemptsJson.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('id: $id, ')
          ..write('appearanceMode: $appearanceMode, ')
          ..write('videoQuality: $videoQuality, ')
          ..write('autoPlayNext: $autoPlayNext, ')
          ..write('textSize: $textSize, ')
          ..write('highContrast: $highContrast, ')
          ..write('appLanguage: $appLanguage, ')
          ..write('rememberPlaybackSpeed: $rememberPlaybackSpeed, ')
          ..write('globalPlaybackSpeed: $globalPlaybackSpeed, ')
          ..write('quizModeAttemptsJson: $quizModeAttemptsJson')
          ..write(')'))
        .toString();
  }
}

class $UsersTableTable extends UsersTable
    with TableInfo<$UsersTableTable, UsersTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstNameMeta = const VerificationMeta(
    'firstName',
  );
  @override
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
    'first_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastNameMeta = const VerificationMeta(
    'lastName',
  );
  @override
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
    'last_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarMeta = const VerificationMeta('avatar');
  @override
  late final GeneratedColumn<String> avatar = GeneratedColumn<String>(
    'avatar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hasCustomAvatarMeta = const VerificationMeta(
    'hasCustomAvatar',
  );
  @override
  late final GeneratedColumn<bool> hasCustomAvatar = GeneratedColumn<bool>(
    'has_custom_avatar',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_custom_avatar" IN (0, 1))',
    ),
  );
  static const VerificationMeta _joinedDateMeta = const VerificationMeta(
    'joinedDate',
  );
  @override
  late final GeneratedColumn<DateTime> joinedDate = GeneratedColumn<DateTime>(
    'joined_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    username,
    firstName,
    lastName,
    email,
    phone,
    avatar,
    hasCustomAvatar,
    joinedDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsersTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    }
    if (data.containsKey('first_name')) {
      context.handle(
        _firstNameMeta,
        firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta),
      );
    }
    if (data.containsKey('last_name')) {
      context.handle(
        _lastNameMeta,
        lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('avatar')) {
      context.handle(
        _avatarMeta,
        avatar.isAcceptableOrUnknown(data['avatar']!, _avatarMeta),
      );
    }
    if (data.containsKey('has_custom_avatar')) {
      context.handle(
        _hasCustomAvatarMeta,
        hasCustomAvatar.isAcceptableOrUnknown(
          data['has_custom_avatar']!,
          _hasCustomAvatarMeta,
        ),
      );
    }
    if (data.containsKey('joined_date')) {
      context.handle(
        _joinedDateMeta,
        joinedDate.isAcceptableOrUnknown(data['joined_date']!, _joinedDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UsersTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsersTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      ),
      firstName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_name'],
      ),
      lastName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_name'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      avatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar'],
      ),
      hasCustomAvatar: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_custom_avatar'],
      ),
      joinedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}joined_date'],
      ),
    );
  }

  @override
  $UsersTableTable createAlias(String alias) {
    return $UsersTableTable(attachedDatabase, alias);
  }
}

class UsersTableData extends DataClass implements Insertable<UsersTableData> {
  final String id;
  final String? name;
  final String? username;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? phone;
  final String? avatar;
  final bool? hasCustomAvatar;
  final DateTime? joinedDate;
  const UsersTableData({
    required this.id,
    this.name,
    this.username,
    this.firstName,
    this.lastName,
    this.email,
    this.phone,
    this.avatar,
    this.hasCustomAvatar,
    this.joinedDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || username != null) {
      map['username'] = Variable<String>(username);
    }
    if (!nullToAbsent || firstName != null) {
      map['first_name'] = Variable<String>(firstName);
    }
    if (!nullToAbsent || lastName != null) {
      map['last_name'] = Variable<String>(lastName);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || avatar != null) {
      map['avatar'] = Variable<String>(avatar);
    }
    if (!nullToAbsent || hasCustomAvatar != null) {
      map['has_custom_avatar'] = Variable<bool>(hasCustomAvatar);
    }
    if (!nullToAbsent || joinedDate != null) {
      map['joined_date'] = Variable<DateTime>(joinedDate);
    }
    return map;
  }

  UsersTableCompanion toCompanion(bool nullToAbsent) {
    return UsersTableCompanion(
      id: Value(id),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      username: username == null && nullToAbsent
          ? const Value.absent()
          : Value(username),
      firstName: firstName == null && nullToAbsent
          ? const Value.absent()
          : Value(firstName),
      lastName: lastName == null && nullToAbsent
          ? const Value.absent()
          : Value(lastName),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      avatar: avatar == null && nullToAbsent
          ? const Value.absent()
          : Value(avatar),
      hasCustomAvatar: hasCustomAvatar == null && nullToAbsent
          ? const Value.absent()
          : Value(hasCustomAvatar),
      joinedDate: joinedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(joinedDate),
    );
  }

  factory UsersTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsersTableData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String?>(json['name']),
      username: serializer.fromJson<String?>(json['username']),
      firstName: serializer.fromJson<String?>(json['firstName']),
      lastName: serializer.fromJson<String?>(json['lastName']),
      email: serializer.fromJson<String?>(json['email']),
      phone: serializer.fromJson<String?>(json['phone']),
      avatar: serializer.fromJson<String?>(json['avatar']),
      hasCustomAvatar: serializer.fromJson<bool?>(json['hasCustomAvatar']),
      joinedDate: serializer.fromJson<DateTime?>(json['joinedDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String?>(name),
      'username': serializer.toJson<String?>(username),
      'firstName': serializer.toJson<String?>(firstName),
      'lastName': serializer.toJson<String?>(lastName),
      'email': serializer.toJson<String?>(email),
      'phone': serializer.toJson<String?>(phone),
      'avatar': serializer.toJson<String?>(avatar),
      'hasCustomAvatar': serializer.toJson<bool?>(hasCustomAvatar),
      'joinedDate': serializer.toJson<DateTime?>(joinedDate),
    };
  }

  UsersTableData copyWith({
    String? id,
    Value<String?> name = const Value.absent(),
    Value<String?> username = const Value.absent(),
    Value<String?> firstName = const Value.absent(),
    Value<String?> lastName = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    Value<String?> avatar = const Value.absent(),
    Value<bool?> hasCustomAvatar = const Value.absent(),
    Value<DateTime?> joinedDate = const Value.absent(),
  }) => UsersTableData(
    id: id ?? this.id,
    name: name.present ? name.value : this.name,
    username: username.present ? username.value : this.username,
    firstName: firstName.present ? firstName.value : this.firstName,
    lastName: lastName.present ? lastName.value : this.lastName,
    email: email.present ? email.value : this.email,
    phone: phone.present ? phone.value : this.phone,
    avatar: avatar.present ? avatar.value : this.avatar,
    hasCustomAvatar: hasCustomAvatar.present
        ? hasCustomAvatar.value
        : this.hasCustomAvatar,
    joinedDate: joinedDate.present ? joinedDate.value : this.joinedDate,
  );
  UsersTableData copyWithCompanion(UsersTableCompanion data) {
    return UsersTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      username: data.username.present ? data.username.value : this.username,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      email: data.email.present ? data.email.value : this.email,
      phone: data.phone.present ? data.phone.value : this.phone,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
      hasCustomAvatar: data.hasCustomAvatar.present
          ? data.hasCustomAvatar.value
          : this.hasCustomAvatar,
      joinedDate: data.joinedDate.present
          ? data.joinedDate.value
          : this.joinedDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsersTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('username: $username, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('avatar: $avatar, ')
          ..write('hasCustomAvatar: $hasCustomAvatar, ')
          ..write('joinedDate: $joinedDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    username,
    firstName,
    lastName,
    email,
    phone,
    avatar,
    hasCustomAvatar,
    joinedDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsersTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.username == this.username &&
          other.firstName == this.firstName &&
          other.lastName == this.lastName &&
          other.email == this.email &&
          other.phone == this.phone &&
          other.avatar == this.avatar &&
          other.hasCustomAvatar == this.hasCustomAvatar &&
          other.joinedDate == this.joinedDate);
}

class UsersTableCompanion extends UpdateCompanion<UsersTableData> {
  final Value<String> id;
  final Value<String?> name;
  final Value<String?> username;
  final Value<String?> firstName;
  final Value<String?> lastName;
  final Value<String?> email;
  final Value<String?> phone;
  final Value<String?> avatar;
  final Value<bool?> hasCustomAvatar;
  final Value<DateTime?> joinedDate;
  final Value<int> rowid;
  const UsersTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.username = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.avatar = const Value.absent(),
    this.hasCustomAvatar = const Value.absent(),
    this.joinedDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersTableCompanion.insert({
    required String id,
    this.name = const Value.absent(),
    this.username = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.email = const Value.absent(),
    this.phone = const Value.absent(),
    this.avatar = const Value.absent(),
    this.hasCustomAvatar = const Value.absent(),
    this.joinedDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<UsersTableData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? username,
    Expression<String>? firstName,
    Expression<String>? lastName,
    Expression<String>? email,
    Expression<String>? phone,
    Expression<String>? avatar,
    Expression<bool>? hasCustomAvatar,
    Expression<DateTime>? joinedDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (username != null) 'username': username,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (avatar != null) 'avatar': avatar,
      if (hasCustomAvatar != null) 'has_custom_avatar': hasCustomAvatar,
      if (joinedDate != null) 'joined_date': joinedDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersTableCompanion copyWith({
    Value<String>? id,
    Value<String?>? name,
    Value<String?>? username,
    Value<String?>? firstName,
    Value<String?>? lastName,
    Value<String?>? email,
    Value<String?>? phone,
    Value<String?>? avatar,
    Value<bool?>? hasCustomAvatar,
    Value<DateTime?>? joinedDate,
    Value<int>? rowid,
  }) {
    return UsersTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      hasCustomAvatar: hasCustomAvatar ?? this.hasCustomAvatar,
      joinedDate: joinedDate ?? this.joinedDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (avatar.present) {
      map['avatar'] = Variable<String>(avatar.value);
    }
    if (hasCustomAvatar.present) {
      map['has_custom_avatar'] = Variable<bool>(hasCustomAvatar.value);
    }
    if (joinedDate.present) {
      map['joined_date'] = Variable<DateTime>(joinedDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('username: $username, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('email: $email, ')
          ..write('phone: $phone, ')
          ..write('avatar: $avatar, ')
          ..write('hasCustomAvatar: $hasCustomAvatar, ')
          ..write('joinedDate: $joinedDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DashboardBannersTableTable extends DashboardBannersTable
    with TableInfo<$DashboardBannersTableTable, DashboardBannersTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DashboardBannersTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkMeta = const VerificationMeta('link');
  @override
  late final GeneratedColumn<String> link = GeneratedColumn<String>(
    'link',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bgColorMeta = const VerificationMeta(
    'bgColor',
  );
  @override
  late final GeneratedColumn<int> bgColor = GeneratedColumn<int>(
    'bg_color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _textColorMeta = const VerificationMeta(
    'textColor',
  );
  @override
  late final GeneratedColumn<int> textColor = GeneratedColumn<int>(
    'text_color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    imageUrl,
    title,
    link,
    description,
    bgColor,
    textColor,
    tag,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dashboard_banners_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<DashboardBannersTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_imageUrlMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('link')) {
      context.handle(
        _linkMeta,
        link.isAcceptableOrUnknown(data['link']!, _linkMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('bg_color')) {
      context.handle(
        _bgColorMeta,
        bgColor.isAcceptableOrUnknown(data['bg_color']!, _bgColorMeta),
      );
    }
    if (data.containsKey('text_color')) {
      context.handle(
        _textColorMeta,
        textColor.isAcceptableOrUnknown(data['text_color']!, _textColorMeta),
      );
    }
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DashboardBannersTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DashboardBannersTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      link: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      bgColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bg_color'],
      ),
      textColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}text_color'],
      ),
      tag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag'],
      ),
    );
  }

  @override
  $DashboardBannersTableTable createAlias(String alias) {
    return $DashboardBannersTableTable(attachedDatabase, alias);
  }
}

class DashboardBannersTableData extends DataClass
    implements Insertable<DashboardBannersTableData> {
  final String id;
  final String imageUrl;
  final String? title;
  final String? link;
  final String? description;
  final int? bgColor;
  final int? textColor;
  final String? tag;
  const DashboardBannersTableData({
    required this.id,
    required this.imageUrl,
    this.title,
    this.link,
    this.description,
    this.bgColor,
    this.textColor,
    this.tag,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['image_url'] = Variable<String>(imageUrl);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || link != null) {
      map['link'] = Variable<String>(link);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || bgColor != null) {
      map['bg_color'] = Variable<int>(bgColor);
    }
    if (!nullToAbsent || textColor != null) {
      map['text_color'] = Variable<int>(textColor);
    }
    if (!nullToAbsent || tag != null) {
      map['tag'] = Variable<String>(tag);
    }
    return map;
  }

  DashboardBannersTableCompanion toCompanion(bool nullToAbsent) {
    return DashboardBannersTableCompanion(
      id: Value(id),
      imageUrl: Value(imageUrl),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      link: link == null && nullToAbsent ? const Value.absent() : Value(link),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      bgColor: bgColor == null && nullToAbsent
          ? const Value.absent()
          : Value(bgColor),
      textColor: textColor == null && nullToAbsent
          ? const Value.absent()
          : Value(textColor),
      tag: tag == null && nullToAbsent ? const Value.absent() : Value(tag),
    );
  }

  factory DashboardBannersTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DashboardBannersTableData(
      id: serializer.fromJson<String>(json['id']),
      imageUrl: serializer.fromJson<String>(json['imageUrl']),
      title: serializer.fromJson<String?>(json['title']),
      link: serializer.fromJson<String?>(json['link']),
      description: serializer.fromJson<String?>(json['description']),
      bgColor: serializer.fromJson<int?>(json['bgColor']),
      textColor: serializer.fromJson<int?>(json['textColor']),
      tag: serializer.fromJson<String?>(json['tag']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'imageUrl': serializer.toJson<String>(imageUrl),
      'title': serializer.toJson<String?>(title),
      'link': serializer.toJson<String?>(link),
      'description': serializer.toJson<String?>(description),
      'bgColor': serializer.toJson<int?>(bgColor),
      'textColor': serializer.toJson<int?>(textColor),
      'tag': serializer.toJson<String?>(tag),
    };
  }

  DashboardBannersTableData copyWith({
    String? id,
    String? imageUrl,
    Value<String?> title = const Value.absent(),
    Value<String?> link = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<int?> bgColor = const Value.absent(),
    Value<int?> textColor = const Value.absent(),
    Value<String?> tag = const Value.absent(),
  }) => DashboardBannersTableData(
    id: id ?? this.id,
    imageUrl: imageUrl ?? this.imageUrl,
    title: title.present ? title.value : this.title,
    link: link.present ? link.value : this.link,
    description: description.present ? description.value : this.description,
    bgColor: bgColor.present ? bgColor.value : this.bgColor,
    textColor: textColor.present ? textColor.value : this.textColor,
    tag: tag.present ? tag.value : this.tag,
  );
  DashboardBannersTableData copyWithCompanion(
    DashboardBannersTableCompanion data,
  ) {
    return DashboardBannersTableData(
      id: data.id.present ? data.id.value : this.id,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      title: data.title.present ? data.title.value : this.title,
      link: data.link.present ? data.link.value : this.link,
      description: data.description.present
          ? data.description.value
          : this.description,
      bgColor: data.bgColor.present ? data.bgColor.value : this.bgColor,
      textColor: data.textColor.present ? data.textColor.value : this.textColor,
      tag: data.tag.present ? data.tag.value : this.tag,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DashboardBannersTableData(')
          ..write('id: $id, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('title: $title, ')
          ..write('link: $link, ')
          ..write('description: $description, ')
          ..write('bgColor: $bgColor, ')
          ..write('textColor: $textColor, ')
          ..write('tag: $tag')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    imageUrl,
    title,
    link,
    description,
    bgColor,
    textColor,
    tag,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DashboardBannersTableData &&
          other.id == this.id &&
          other.imageUrl == this.imageUrl &&
          other.title == this.title &&
          other.link == this.link &&
          other.description == this.description &&
          other.bgColor == this.bgColor &&
          other.textColor == this.textColor &&
          other.tag == this.tag);
}

class DashboardBannersTableCompanion
    extends UpdateCompanion<DashboardBannersTableData> {
  final Value<String> id;
  final Value<String> imageUrl;
  final Value<String?> title;
  final Value<String?> link;
  final Value<String?> description;
  final Value<int?> bgColor;
  final Value<int?> textColor;
  final Value<String?> tag;
  final Value<int> rowid;
  const DashboardBannersTableCompanion({
    this.id = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.title = const Value.absent(),
    this.link = const Value.absent(),
    this.description = const Value.absent(),
    this.bgColor = const Value.absent(),
    this.textColor = const Value.absent(),
    this.tag = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DashboardBannersTableCompanion.insert({
    required String id,
    required String imageUrl,
    this.title = const Value.absent(),
    this.link = const Value.absent(),
    this.description = const Value.absent(),
    this.bgColor = const Value.absent(),
    this.textColor = const Value.absent(),
    this.tag = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       imageUrl = Value(imageUrl);
  static Insertable<DashboardBannersTableData> custom({
    Expression<String>? id,
    Expression<String>? imageUrl,
    Expression<String>? title,
    Expression<String>? link,
    Expression<String>? description,
    Expression<int>? bgColor,
    Expression<int>? textColor,
    Expression<String>? tag,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (imageUrl != null) 'image_url': imageUrl,
      if (title != null) 'title': title,
      if (link != null) 'link': link,
      if (description != null) 'description': description,
      if (bgColor != null) 'bg_color': bgColor,
      if (textColor != null) 'text_color': textColor,
      if (tag != null) 'tag': tag,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DashboardBannersTableCompanion copyWith({
    Value<String>? id,
    Value<String>? imageUrl,
    Value<String?>? title,
    Value<String?>? link,
    Value<String?>? description,
    Value<int?>? bgColor,
    Value<int?>? textColor,
    Value<String?>? tag,
    Value<int>? rowid,
  }) {
    return DashboardBannersTableCompanion(
      id: id ?? this.id,
      imageUrl: imageUrl ?? this.imageUrl,
      title: title ?? this.title,
      link: link ?? this.link,
      description: description ?? this.description,
      bgColor: bgColor ?? this.bgColor,
      textColor: textColor ?? this.textColor,
      tag: tag ?? this.tag,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (link.present) {
      map['link'] = Variable<String>(link.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (bgColor.present) {
      map['bg_color'] = Variable<int>(bgColor.value);
    }
    if (textColor.present) {
      map['text_color'] = Variable<int>(textColor.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DashboardBannersTableCompanion(')
          ..write('id: $id, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('title: $title, ')
          ..write('link: $link, ')
          ..write('description: $description, ')
          ..write('bgColor: $bgColor, ')
          ..write('textColor: $textColor, ')
          ..write('tag: $tag, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WeeklyLeaderboardTableTable extends WeeklyLeaderboardTable
    with TableInfo<$WeeklyLeaderboardTableTable, WeeklyLeaderboardData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeeklyLeaderboardTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarMeta = const VerificationMeta('avatar');
  @override
  late final GeneratedColumn<String> avatar = GeneratedColumn<String>(
    'avatar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<double> points = GeneratedColumn<double>(
    'points',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  @override
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, avatar, points, rank, page];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weekly_leaderboard';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeeklyLeaderboardData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('avatar')) {
      context.handle(
        _avatarMeta,
        avatar.isAcceptableOrUnknown(data['avatar']!, _avatarMeta),
      );
    }
    if (data.containsKey('points')) {
      context.handle(
        _pointsMeta,
        points.isAcceptableOrUnknown(data['points']!, _pointsMeta),
      );
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    if (data.containsKey('rank')) {
      context.handle(
        _rankMeta,
        rank.isAcceptableOrUnknown(data['rank']!, _rankMeta),
      );
    } else if (isInserting) {
      context.missing(_rankMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeeklyLeaderboardData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeeklyLeaderboardData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      avatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar'],
      ),
      points: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}points'],
      )!,
      rank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
    );
  }

  @override
  $WeeklyLeaderboardTableTable createAlias(String alias) {
    return $WeeklyLeaderboardTableTable(attachedDatabase, alias);
  }
}

class WeeklyLeaderboardData extends DataClass
    implements Insertable<WeeklyLeaderboardData> {
  final String id;
  final String name;
  final String? avatar;
  final double points;
  final int rank;
  final int page;
  const WeeklyLeaderboardData({
    required this.id,
    required this.name,
    this.avatar,
    required this.points,
    required this.rank,
    required this.page,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || avatar != null) {
      map['avatar'] = Variable<String>(avatar);
    }
    map['points'] = Variable<double>(points);
    map['rank'] = Variable<int>(rank);
    map['page'] = Variable<int>(page);
    return map;
  }

  WeeklyLeaderboardTableCompanion toCompanion(bool nullToAbsent) {
    return WeeklyLeaderboardTableCompanion(
      id: Value(id),
      name: Value(name),
      avatar: avatar == null && nullToAbsent
          ? const Value.absent()
          : Value(avatar),
      points: Value(points),
      rank: Value(rank),
      page: Value(page),
    );
  }

  factory WeeklyLeaderboardData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeeklyLeaderboardData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      avatar: serializer.fromJson<String?>(json['avatar']),
      points: serializer.fromJson<double>(json['points']),
      rank: serializer.fromJson<int>(json['rank']),
      page: serializer.fromJson<int>(json['page']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'avatar': serializer.toJson<String?>(avatar),
      'points': serializer.toJson<double>(points),
      'rank': serializer.toJson<int>(rank),
      'page': serializer.toJson<int>(page),
    };
  }

  WeeklyLeaderboardData copyWith({
    String? id,
    String? name,
    Value<String?> avatar = const Value.absent(),
    double? points,
    int? rank,
    int? page,
  }) => WeeklyLeaderboardData(
    id: id ?? this.id,
    name: name ?? this.name,
    avatar: avatar.present ? avatar.value : this.avatar,
    points: points ?? this.points,
    rank: rank ?? this.rank,
    page: page ?? this.page,
  );
  WeeklyLeaderboardData copyWithCompanion(
    WeeklyLeaderboardTableCompanion data,
  ) {
    return WeeklyLeaderboardData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
      points: data.points.present ? data.points.value : this.points,
      rank: data.rank.present ? data.rank.value : this.rank,
      page: data.page.present ? data.page.value : this.page,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeeklyLeaderboardData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatar: $avatar, ')
          ..write('points: $points, ')
          ..write('rank: $rank, ')
          ..write('page: $page')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, avatar, points, rank, page);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeeklyLeaderboardData &&
          other.id == this.id &&
          other.name == this.name &&
          other.avatar == this.avatar &&
          other.points == this.points &&
          other.rank == this.rank &&
          other.page == this.page);
}

class WeeklyLeaderboardTableCompanion
    extends UpdateCompanion<WeeklyLeaderboardData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> avatar;
  final Value<double> points;
  final Value<int> rank;
  final Value<int> page;
  final Value<int> rowid;
  const WeeklyLeaderboardTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.avatar = const Value.absent(),
    this.points = const Value.absent(),
    this.rank = const Value.absent(),
    this.page = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeeklyLeaderboardTableCompanion.insert({
    required String id,
    required String name,
    this.avatar = const Value.absent(),
    required double points,
    required int rank,
    this.page = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       points = Value(points),
       rank = Value(rank);
  static Insertable<WeeklyLeaderboardData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? avatar,
    Expression<double>? points,
    Expression<int>? rank,
    Expression<int>? page,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (avatar != null) 'avatar': avatar,
      if (points != null) 'points': points,
      if (rank != null) 'rank': rank,
      if (page != null) 'page': page,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeeklyLeaderboardTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? avatar,
    Value<double>? points,
    Value<int>? rank,
    Value<int>? page,
    Value<int>? rowid,
  }) {
    return WeeklyLeaderboardTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      points: points ?? this.points,
      rank: rank ?? this.rank,
      page: page ?? this.page,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (avatar.present) {
      map['avatar'] = Variable<String>(avatar.value);
    }
    if (points.present) {
      map['points'] = Variable<double>(points.value);
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeeklyLeaderboardTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatar: $avatar, ')
          ..write('points: $points, ')
          ..write('rank: $rank, ')
          ..write('page: $page, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MonthlyLeaderboardTableTable extends MonthlyLeaderboardTable
    with TableInfo<$MonthlyLeaderboardTableTable, MonthlyLeaderboardData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MonthlyLeaderboardTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarMeta = const VerificationMeta('avatar');
  @override
  late final GeneratedColumn<String> avatar = GeneratedColumn<String>(
    'avatar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<double> points = GeneratedColumn<double>(
    'points',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  @override
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, avatar, points, rank, page];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'monthly_leaderboard';
  @override
  VerificationContext validateIntegrity(
    Insertable<MonthlyLeaderboardData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('avatar')) {
      context.handle(
        _avatarMeta,
        avatar.isAcceptableOrUnknown(data['avatar']!, _avatarMeta),
      );
    }
    if (data.containsKey('points')) {
      context.handle(
        _pointsMeta,
        points.isAcceptableOrUnknown(data['points']!, _pointsMeta),
      );
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    if (data.containsKey('rank')) {
      context.handle(
        _rankMeta,
        rank.isAcceptableOrUnknown(data['rank']!, _rankMeta),
      );
    } else if (isInserting) {
      context.missing(_rankMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MonthlyLeaderboardData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthlyLeaderboardData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      avatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar'],
      ),
      points: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}points'],
      )!,
      rank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
    );
  }

  @override
  $MonthlyLeaderboardTableTable createAlias(String alias) {
    return $MonthlyLeaderboardTableTable(attachedDatabase, alias);
  }
}

class MonthlyLeaderboardData extends DataClass
    implements Insertable<MonthlyLeaderboardData> {
  final String id;
  final String name;
  final String? avatar;
  final double points;
  final int rank;
  final int page;
  const MonthlyLeaderboardData({
    required this.id,
    required this.name,
    this.avatar,
    required this.points,
    required this.rank,
    required this.page,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || avatar != null) {
      map['avatar'] = Variable<String>(avatar);
    }
    map['points'] = Variable<double>(points);
    map['rank'] = Variable<int>(rank);
    map['page'] = Variable<int>(page);
    return map;
  }

  MonthlyLeaderboardTableCompanion toCompanion(bool nullToAbsent) {
    return MonthlyLeaderboardTableCompanion(
      id: Value(id),
      name: Value(name),
      avatar: avatar == null && nullToAbsent
          ? const Value.absent()
          : Value(avatar),
      points: Value(points),
      rank: Value(rank),
      page: Value(page),
    );
  }

  factory MonthlyLeaderboardData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthlyLeaderboardData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      avatar: serializer.fromJson<String?>(json['avatar']),
      points: serializer.fromJson<double>(json['points']),
      rank: serializer.fromJson<int>(json['rank']),
      page: serializer.fromJson<int>(json['page']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'avatar': serializer.toJson<String?>(avatar),
      'points': serializer.toJson<double>(points),
      'rank': serializer.toJson<int>(rank),
      'page': serializer.toJson<int>(page),
    };
  }

  MonthlyLeaderboardData copyWith({
    String? id,
    String? name,
    Value<String?> avatar = const Value.absent(),
    double? points,
    int? rank,
    int? page,
  }) => MonthlyLeaderboardData(
    id: id ?? this.id,
    name: name ?? this.name,
    avatar: avatar.present ? avatar.value : this.avatar,
    points: points ?? this.points,
    rank: rank ?? this.rank,
    page: page ?? this.page,
  );
  MonthlyLeaderboardData copyWithCompanion(
    MonthlyLeaderboardTableCompanion data,
  ) {
    return MonthlyLeaderboardData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
      points: data.points.present ? data.points.value : this.points,
      rank: data.rank.present ? data.rank.value : this.rank,
      page: data.page.present ? data.page.value : this.page,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthlyLeaderboardData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatar: $avatar, ')
          ..write('points: $points, ')
          ..write('rank: $rank, ')
          ..write('page: $page')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, avatar, points, rank, page);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthlyLeaderboardData &&
          other.id == this.id &&
          other.name == this.name &&
          other.avatar == this.avatar &&
          other.points == this.points &&
          other.rank == this.rank &&
          other.page == this.page);
}

class MonthlyLeaderboardTableCompanion
    extends UpdateCompanion<MonthlyLeaderboardData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> avatar;
  final Value<double> points;
  final Value<int> rank;
  final Value<int> page;
  final Value<int> rowid;
  const MonthlyLeaderboardTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.avatar = const Value.absent(),
    this.points = const Value.absent(),
    this.rank = const Value.absent(),
    this.page = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MonthlyLeaderboardTableCompanion.insert({
    required String id,
    required String name,
    this.avatar = const Value.absent(),
    required double points,
    required int rank,
    this.page = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       points = Value(points),
       rank = Value(rank);
  static Insertable<MonthlyLeaderboardData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? avatar,
    Expression<double>? points,
    Expression<int>? rank,
    Expression<int>? page,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (avatar != null) 'avatar': avatar,
      if (points != null) 'points': points,
      if (rank != null) 'rank': rank,
      if (page != null) 'page': page,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MonthlyLeaderboardTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? avatar,
    Value<double>? points,
    Value<int>? rank,
    Value<int>? page,
    Value<int>? rowid,
  }) {
    return MonthlyLeaderboardTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      points: points ?? this.points,
      rank: rank ?? this.rank,
      page: page ?? this.page,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (avatar.present) {
      map['avatar'] = Variable<String>(avatar.value);
    }
    if (points.present) {
      map['points'] = Variable<double>(points.value);
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MonthlyLeaderboardTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatar: $avatar, ')
          ..write('points: $points, ')
          ..write('rank: $rank, ')
          ..write('page: $page, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AllTimeLeaderboardTableTable extends AllTimeLeaderboardTable
    with TableInfo<$AllTimeLeaderboardTableTable, AllTimeLeaderboardData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AllTimeLeaderboardTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarMeta = const VerificationMeta('avatar');
  @override
  late final GeneratedColumn<String> avatar = GeneratedColumn<String>(
    'avatar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<double> points = GeneratedColumn<double>(
    'points',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rankMeta = const VerificationMeta('rank');
  @override
  late final GeneratedColumn<int> rank = GeneratedColumn<int>(
    'rank',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, avatar, points, rank, page];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'all_time_leaderboard';
  @override
  VerificationContext validateIntegrity(
    Insertable<AllTimeLeaderboardData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('avatar')) {
      context.handle(
        _avatarMeta,
        avatar.isAcceptableOrUnknown(data['avatar']!, _avatarMeta),
      );
    }
    if (data.containsKey('points')) {
      context.handle(
        _pointsMeta,
        points.isAcceptableOrUnknown(data['points']!, _pointsMeta),
      );
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    if (data.containsKey('rank')) {
      context.handle(
        _rankMeta,
        rank.isAcceptableOrUnknown(data['rank']!, _rankMeta),
      );
    } else if (isInserting) {
      context.missing(_rankMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AllTimeLeaderboardData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AllTimeLeaderboardData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      avatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar'],
      ),
      points: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}points'],
      )!,
      rank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rank'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
    );
  }

  @override
  $AllTimeLeaderboardTableTable createAlias(String alias) {
    return $AllTimeLeaderboardTableTable(attachedDatabase, alias);
  }
}

class AllTimeLeaderboardData extends DataClass
    implements Insertable<AllTimeLeaderboardData> {
  final String id;
  final String name;
  final String? avatar;
  final double points;
  final int rank;
  final int page;
  const AllTimeLeaderboardData({
    required this.id,
    required this.name,
    this.avatar,
    required this.points,
    required this.rank,
    required this.page,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || avatar != null) {
      map['avatar'] = Variable<String>(avatar);
    }
    map['points'] = Variable<double>(points);
    map['rank'] = Variable<int>(rank);
    map['page'] = Variable<int>(page);
    return map;
  }

  AllTimeLeaderboardTableCompanion toCompanion(bool nullToAbsent) {
    return AllTimeLeaderboardTableCompanion(
      id: Value(id),
      name: Value(name),
      avatar: avatar == null && nullToAbsent
          ? const Value.absent()
          : Value(avatar),
      points: Value(points),
      rank: Value(rank),
      page: Value(page),
    );
  }

  factory AllTimeLeaderboardData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AllTimeLeaderboardData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      avatar: serializer.fromJson<String?>(json['avatar']),
      points: serializer.fromJson<double>(json['points']),
      rank: serializer.fromJson<int>(json['rank']),
      page: serializer.fromJson<int>(json['page']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'avatar': serializer.toJson<String?>(avatar),
      'points': serializer.toJson<double>(points),
      'rank': serializer.toJson<int>(rank),
      'page': serializer.toJson<int>(page),
    };
  }

  AllTimeLeaderboardData copyWith({
    String? id,
    String? name,
    Value<String?> avatar = const Value.absent(),
    double? points,
    int? rank,
    int? page,
  }) => AllTimeLeaderboardData(
    id: id ?? this.id,
    name: name ?? this.name,
    avatar: avatar.present ? avatar.value : this.avatar,
    points: points ?? this.points,
    rank: rank ?? this.rank,
    page: page ?? this.page,
  );
  AllTimeLeaderboardData copyWithCompanion(
    AllTimeLeaderboardTableCompanion data,
  ) {
    return AllTimeLeaderboardData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
      points: data.points.present ? data.points.value : this.points,
      rank: data.rank.present ? data.rank.value : this.rank,
      page: data.page.present ? data.page.value : this.page,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AllTimeLeaderboardData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatar: $avatar, ')
          ..write('points: $points, ')
          ..write('rank: $rank, ')
          ..write('page: $page')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, avatar, points, rank, page);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AllTimeLeaderboardData &&
          other.id == this.id &&
          other.name == this.name &&
          other.avatar == this.avatar &&
          other.points == this.points &&
          other.rank == this.rank &&
          other.page == this.page);
}

class AllTimeLeaderboardTableCompanion
    extends UpdateCompanion<AllTimeLeaderboardData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> avatar;
  final Value<double> points;
  final Value<int> rank;
  final Value<int> page;
  final Value<int> rowid;
  const AllTimeLeaderboardTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.avatar = const Value.absent(),
    this.points = const Value.absent(),
    this.rank = const Value.absent(),
    this.page = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AllTimeLeaderboardTableCompanion.insert({
    required String id,
    required String name,
    this.avatar = const Value.absent(),
    required double points,
    required int rank,
    this.page = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       points = Value(points),
       rank = Value(rank);
  static Insertable<AllTimeLeaderboardData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? avatar,
    Expression<double>? points,
    Expression<int>? rank,
    Expression<int>? page,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (avatar != null) 'avatar': avatar,
      if (points != null) 'points': points,
      if (rank != null) 'rank': rank,
      if (page != null) 'page': page,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AllTimeLeaderboardTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? avatar,
    Value<double>? points,
    Value<int>? rank,
    Value<int>? page,
    Value<int>? rowid,
  }) {
    return AllTimeLeaderboardTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      points: points ?? this.points,
      rank: rank ?? this.rank,
      page: page ?? this.page,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (avatar.present) {
      map['avatar'] = Variable<String>(avatar.value);
    }
    if (points.present) {
      map['points'] = Variable<double>(points.value);
    }
    if (rank.present) {
      map['rank'] = Variable<int>(rank.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AllTimeLeaderboardTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('avatar: $avatar, ')
          ..write('points: $points, ')
          ..write('rank: $rank, ')
          ..write('page: $page, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DashboardContentsTableTable extends DashboardContentsTable
    with TableInfo<$DashboardContentsTableTable, DashboardContentData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DashboardContentsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DashboardSectionType, int>
  sectionType =
      GeneratedColumn<int>(
        'section_type',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DashboardSectionType>(
        $DashboardContentsTableTable.$convertersectionType,
      );
  @override
  late final GeneratedColumnWithTypeConverter<DashboardContentType, int>
  lessonType =
      GeneratedColumn<int>(
        'lesson_type',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DashboardContentType>(
        $DashboardContentsTableTable.$converterlessonType,
      );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<String> chapterId = GeneratedColumn<String>(
    'chapter_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chapterTitleMeta = const VerificationMeta(
    'chapterTitle',
  );
  @override
  late final GeneratedColumn<String> chapterTitle = GeneratedColumn<String>(
    'chapter_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalDurationMeta = const VerificationMeta(
    'totalDuration',
  );
  @override
  late final GeneratedColumn<String> totalDuration = GeneratedColumn<String>(
    'total_duration',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remainingDurationMeta = const VerificationMeta(
    'remainingDuration',
  );
  @override
  late final GeneratedColumn<String> remainingDuration =
      GeneratedColumn<String>(
        'remaining_duration',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _coverImageMeta = const VerificationMeta(
    'coverImage',
  );
  @override
  late final GeneratedColumn<String> coverImage = GeneratedColumn<String>(
    'cover_image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _displayOrderMeta = const VerificationMeta(
    'displayOrder',
  );
  @override
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
    'display_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    lessonId,
    sectionType,
    lessonType,
    title,
    chapterId,
    chapterTitle,
    totalDuration,
    remainingDuration,
    coverImage,
    progress,
    displayOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dashboard_contents_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<DashboardContentData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    }
    if (data.containsKey('chapter_title')) {
      context.handle(
        _chapterTitleMeta,
        chapterTitle.isAcceptableOrUnknown(
          data['chapter_title']!,
          _chapterTitleMeta,
        ),
      );
    }
    if (data.containsKey('total_duration')) {
      context.handle(
        _totalDurationMeta,
        totalDuration.isAcceptableOrUnknown(
          data['total_duration']!,
          _totalDurationMeta,
        ),
      );
    }
    if (data.containsKey('remaining_duration')) {
      context.handle(
        _remainingDurationMeta,
        remainingDuration.isAcceptableOrUnknown(
          data['remaining_duration']!,
          _remainingDurationMeta,
        ),
      );
    }
    if (data.containsKey('cover_image')) {
      context.handle(
        _coverImageMeta,
        coverImage.isAcceptableOrUnknown(data['cover_image']!, _coverImageMeta),
      );
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('display_order')) {
      context.handle(
        _displayOrderMeta,
        displayOrder.isAcceptableOrUnknown(
          data['display_order']!,
          _displayOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {lessonId, sectionType};
  @override
  DashboardContentData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DashboardContentData(
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      sectionType: $DashboardContentsTableTable.$convertersectionType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}section_type'],
        )!,
      ),
      lessonType: $DashboardContentsTableTable.$converterlessonType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}lesson_type'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_id'],
      ),
      chapterTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_title'],
      ),
      totalDuration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}total_duration'],
      ),
      remainingDuration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remaining_duration'],
      ),
      coverImage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_image'],
      ),
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      ),
      displayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}display_order'],
      )!,
    );
  }

  @override
  $DashboardContentsTableTable createAlias(String alias) {
    return $DashboardContentsTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DashboardSectionType, int, int>
  $convertersectionType = const EnumIndexConverter<DashboardSectionType>(
    DashboardSectionType.values,
  );
  static JsonTypeConverter2<DashboardContentType, int, int>
  $converterlessonType = const EnumIndexConverter<LessonType>(
    LessonType.values,
  );
}

class DashboardContentData extends DataClass
    implements Insertable<DashboardContentData> {
  final String lessonId;
  final DashboardSectionType sectionType;
  final DashboardContentType lessonType;
  final String title;
  final String? chapterId;
  final String? chapterTitle;
  final String? totalDuration;
  final String? remainingDuration;
  final String? coverImage;
  final double? progress;
  final int displayOrder;
  const DashboardContentData({
    required this.lessonId,
    required this.sectionType,
    required this.lessonType,
    required this.title,
    this.chapterId,
    this.chapterTitle,
    this.totalDuration,
    this.remainingDuration,
    this.coverImage,
    this.progress,
    required this.displayOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['lesson_id'] = Variable<String>(lessonId);
    {
      map['section_type'] = Variable<int>(
        $DashboardContentsTableTable.$convertersectionType.toSql(sectionType),
      );
    }
    {
      map['lesson_type'] = Variable<int>(
        $DashboardContentsTableTable.$converterlessonType.toSql(lessonType),
      );
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || chapterId != null) {
      map['chapter_id'] = Variable<String>(chapterId);
    }
    if (!nullToAbsent || chapterTitle != null) {
      map['chapter_title'] = Variable<String>(chapterTitle);
    }
    if (!nullToAbsent || totalDuration != null) {
      map['total_duration'] = Variable<String>(totalDuration);
    }
    if (!nullToAbsent || remainingDuration != null) {
      map['remaining_duration'] = Variable<String>(remainingDuration);
    }
    if (!nullToAbsent || coverImage != null) {
      map['cover_image'] = Variable<String>(coverImage);
    }
    if (!nullToAbsent || progress != null) {
      map['progress'] = Variable<double>(progress);
    }
    map['display_order'] = Variable<int>(displayOrder);
    return map;
  }

  DashboardContentsTableCompanion toCompanion(bool nullToAbsent) {
    return DashboardContentsTableCompanion(
      lessonId: Value(lessonId),
      sectionType: Value(sectionType),
      lessonType: Value(lessonType),
      title: Value(title),
      chapterId: chapterId == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterId),
      chapterTitle: chapterTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterTitle),
      totalDuration: totalDuration == null && nullToAbsent
          ? const Value.absent()
          : Value(totalDuration),
      remainingDuration: remainingDuration == null && nullToAbsent
          ? const Value.absent()
          : Value(remainingDuration),
      coverImage: coverImage == null && nullToAbsent
          ? const Value.absent()
          : Value(coverImage),
      progress: progress == null && nullToAbsent
          ? const Value.absent()
          : Value(progress),
      displayOrder: Value(displayOrder),
    );
  }

  factory DashboardContentData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DashboardContentData(
      lessonId: serializer.fromJson<String>(json['lessonId']),
      sectionType: $DashboardContentsTableTable.$convertersectionType.fromJson(
        serializer.fromJson<int>(json['sectionType']),
      ),
      lessonType: $DashboardContentsTableTable.$converterlessonType.fromJson(
        serializer.fromJson<int>(json['lessonType']),
      ),
      title: serializer.fromJson<String>(json['title']),
      chapterId: serializer.fromJson<String?>(json['chapterId']),
      chapterTitle: serializer.fromJson<String?>(json['chapterTitle']),
      totalDuration: serializer.fromJson<String?>(json['totalDuration']),
      remainingDuration: serializer.fromJson<String?>(
        json['remainingDuration'],
      ),
      coverImage: serializer.fromJson<String?>(json['coverImage']),
      progress: serializer.fromJson<double?>(json['progress']),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'lessonId': serializer.toJson<String>(lessonId),
      'sectionType': serializer.toJson<int>(
        $DashboardContentsTableTable.$convertersectionType.toJson(sectionType),
      ),
      'lessonType': serializer.toJson<int>(
        $DashboardContentsTableTable.$converterlessonType.toJson(lessonType),
      ),
      'title': serializer.toJson<String>(title),
      'chapterId': serializer.toJson<String?>(chapterId),
      'chapterTitle': serializer.toJson<String?>(chapterTitle),
      'totalDuration': serializer.toJson<String?>(totalDuration),
      'remainingDuration': serializer.toJson<String?>(remainingDuration),
      'coverImage': serializer.toJson<String?>(coverImage),
      'progress': serializer.toJson<double?>(progress),
      'displayOrder': serializer.toJson<int>(displayOrder),
    };
  }

  DashboardContentData copyWith({
    String? lessonId,
    DashboardSectionType? sectionType,
    DashboardContentType? lessonType,
    String? title,
    Value<String?> chapterId = const Value.absent(),
    Value<String?> chapterTitle = const Value.absent(),
    Value<String?> totalDuration = const Value.absent(),
    Value<String?> remainingDuration = const Value.absent(),
    Value<String?> coverImage = const Value.absent(),
    Value<double?> progress = const Value.absent(),
    int? displayOrder,
  }) => DashboardContentData(
    lessonId: lessonId ?? this.lessonId,
    sectionType: sectionType ?? this.sectionType,
    lessonType: lessonType ?? this.lessonType,
    title: title ?? this.title,
    chapterId: chapterId.present ? chapterId.value : this.chapterId,
    chapterTitle: chapterTitle.present ? chapterTitle.value : this.chapterTitle,
    totalDuration: totalDuration.present
        ? totalDuration.value
        : this.totalDuration,
    remainingDuration: remainingDuration.present
        ? remainingDuration.value
        : this.remainingDuration,
    coverImage: coverImage.present ? coverImage.value : this.coverImage,
    progress: progress.present ? progress.value : this.progress,
    displayOrder: displayOrder ?? this.displayOrder,
  );
  DashboardContentData copyWithCompanion(DashboardContentsTableCompanion data) {
    return DashboardContentData(
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      sectionType: data.sectionType.present
          ? data.sectionType.value
          : this.sectionType,
      lessonType: data.lessonType.present
          ? data.lessonType.value
          : this.lessonType,
      title: data.title.present ? data.title.value : this.title,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      chapterTitle: data.chapterTitle.present
          ? data.chapterTitle.value
          : this.chapterTitle,
      totalDuration: data.totalDuration.present
          ? data.totalDuration.value
          : this.totalDuration,
      remainingDuration: data.remainingDuration.present
          ? data.remainingDuration.value
          : this.remainingDuration,
      coverImage: data.coverImage.present
          ? data.coverImage.value
          : this.coverImage,
      progress: data.progress.present ? data.progress.value : this.progress,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DashboardContentData(')
          ..write('lessonId: $lessonId, ')
          ..write('sectionType: $sectionType, ')
          ..write('lessonType: $lessonType, ')
          ..write('title: $title, ')
          ..write('chapterId: $chapterId, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('totalDuration: $totalDuration, ')
          ..write('remainingDuration: $remainingDuration, ')
          ..write('coverImage: $coverImage, ')
          ..write('progress: $progress, ')
          ..write('displayOrder: $displayOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    lessonId,
    sectionType,
    lessonType,
    title,
    chapterId,
    chapterTitle,
    totalDuration,
    remainingDuration,
    coverImage,
    progress,
    displayOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DashboardContentData &&
          other.lessonId == this.lessonId &&
          other.sectionType == this.sectionType &&
          other.lessonType == this.lessonType &&
          other.title == this.title &&
          other.chapterId == this.chapterId &&
          other.chapterTitle == this.chapterTitle &&
          other.totalDuration == this.totalDuration &&
          other.remainingDuration == this.remainingDuration &&
          other.coverImage == this.coverImage &&
          other.progress == this.progress &&
          other.displayOrder == this.displayOrder);
}

class DashboardContentsTableCompanion
    extends UpdateCompanion<DashboardContentData> {
  final Value<String> lessonId;
  final Value<DashboardSectionType> sectionType;
  final Value<DashboardContentType> lessonType;
  final Value<String> title;
  final Value<String?> chapterId;
  final Value<String?> chapterTitle;
  final Value<String?> totalDuration;
  final Value<String?> remainingDuration;
  final Value<String?> coverImage;
  final Value<double?> progress;
  final Value<int> displayOrder;
  final Value<int> rowid;
  const DashboardContentsTableCompanion({
    this.lessonId = const Value.absent(),
    this.sectionType = const Value.absent(),
    this.lessonType = const Value.absent(),
    this.title = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.chapterTitle = const Value.absent(),
    this.totalDuration = const Value.absent(),
    this.remainingDuration = const Value.absent(),
    this.coverImage = const Value.absent(),
    this.progress = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DashboardContentsTableCompanion.insert({
    required String lessonId,
    required DashboardSectionType sectionType,
    required DashboardContentType lessonType,
    required String title,
    this.chapterId = const Value.absent(),
    this.chapterTitle = const Value.absent(),
    this.totalDuration = const Value.absent(),
    this.remainingDuration = const Value.absent(),
    this.coverImage = const Value.absent(),
    this.progress = const Value.absent(),
    required int displayOrder,
    this.rowid = const Value.absent(),
  }) : lessonId = Value(lessonId),
       sectionType = Value(sectionType),
       lessonType = Value(lessonType),
       title = Value(title),
       displayOrder = Value(displayOrder);
  static Insertable<DashboardContentData> custom({
    Expression<String>? lessonId,
    Expression<int>? sectionType,
    Expression<int>? lessonType,
    Expression<String>? title,
    Expression<String>? chapterId,
    Expression<String>? chapterTitle,
    Expression<String>? totalDuration,
    Expression<String>? remainingDuration,
    Expression<String>? coverImage,
    Expression<double>? progress,
    Expression<int>? displayOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (lessonId != null) 'lesson_id': lessonId,
      if (sectionType != null) 'section_type': sectionType,
      if (lessonType != null) 'lesson_type': lessonType,
      if (title != null) 'title': title,
      if (chapterId != null) 'chapter_id': chapterId,
      if (chapterTitle != null) 'chapter_title': chapterTitle,
      if (totalDuration != null) 'total_duration': totalDuration,
      if (remainingDuration != null) 'remaining_duration': remainingDuration,
      if (coverImage != null) 'cover_image': coverImage,
      if (progress != null) 'progress': progress,
      if (displayOrder != null) 'display_order': displayOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DashboardContentsTableCompanion copyWith({
    Value<String>? lessonId,
    Value<DashboardSectionType>? sectionType,
    Value<DashboardContentType>? lessonType,
    Value<String>? title,
    Value<String?>? chapterId,
    Value<String?>? chapterTitle,
    Value<String?>? totalDuration,
    Value<String?>? remainingDuration,
    Value<String?>? coverImage,
    Value<double?>? progress,
    Value<int>? displayOrder,
    Value<int>? rowid,
  }) {
    return DashboardContentsTableCompanion(
      lessonId: lessonId ?? this.lessonId,
      sectionType: sectionType ?? this.sectionType,
      lessonType: lessonType ?? this.lessonType,
      title: title ?? this.title,
      chapterId: chapterId ?? this.chapterId,
      chapterTitle: chapterTitle ?? this.chapterTitle,
      totalDuration: totalDuration ?? this.totalDuration,
      remainingDuration: remainingDuration ?? this.remainingDuration,
      coverImage: coverImage ?? this.coverImage,
      progress: progress ?? this.progress,
      displayOrder: displayOrder ?? this.displayOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (sectionType.present) {
      map['section_type'] = Variable<int>(
        $DashboardContentsTableTable.$convertersectionType.toSql(
          sectionType.value,
        ),
      );
    }
    if (lessonType.present) {
      map['lesson_type'] = Variable<int>(
        $DashboardContentsTableTable.$converterlessonType.toSql(
          lessonType.value,
        ),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<String>(chapterId.value);
    }
    if (chapterTitle.present) {
      map['chapter_title'] = Variable<String>(chapterTitle.value);
    }
    if (totalDuration.present) {
      map['total_duration'] = Variable<String>(totalDuration.value);
    }
    if (remainingDuration.present) {
      map['remaining_duration'] = Variable<String>(remainingDuration.value);
    }
    if (coverImage.present) {
      map['cover_image'] = Variable<String>(coverImage.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (displayOrder.present) {
      map['display_order'] = Variable<int>(displayOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DashboardContentsTableCompanion(')
          ..write('lessonId: $lessonId, ')
          ..write('sectionType: $sectionType, ')
          ..write('lessonType: $lessonType, ')
          ..write('title: $title, ')
          ..write('chapterId: $chapterId, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('totalDuration: $totalDuration, ')
          ..write('remainingDuration: $remainingDuration, ')
          ..write('coverImage: $coverImage, ')
          ..write('progress: $progress, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DashboardProductsTableTable extends DashboardProductsTable
    with TableInfo<$DashboardProductsTableTable, DashboardProductData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DashboardProductsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DashboardProductSectionType, int>
  sectionType =
      GeneratedColumn<int>(
        'section_type',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DashboardProductSectionType>(
        $DashboardProductsTableTable.$convertersectionType,
      );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<String> price = GeneratedColumn<String>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _strikeThroughPriceMeta =
      const VerificationMeta('strikeThroughPrice');
  @override
  late final GeneratedColumn<String> strikeThroughPrice =
      GeneratedColumn<String>(
        'strike_through_price',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _shortDescriptionMeta = const VerificationMeta(
    'shortDescription',
  );
  @override
  late final GeneratedColumn<String> shortDescription = GeneratedColumn<String>(
    'short_description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionHtmlMeta = const VerificationMeta(
    'descriptionHtml',
  );
  @override
  late final GeneratedColumn<String> descriptionHtml = GeneratedColumn<String>(
    'description_html',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appleIapEnabledMeta = const VerificationMeta(
    'appleIapEnabled',
  );
  @override
  late final GeneratedColumn<bool> appleIapEnabled = GeneratedColumn<bool>(
    'apple_iap_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("apple_iap_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _appleProductIdMeta = const VerificationMeta(
    'appleProductId',
  );
  @override
  late final GeneratedColumn<String> appleProductId = GeneratedColumn<String>(
    'apple_product_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _appleFormattedPriceMeta =
      const VerificationMeta('appleFormattedPrice');
  @override
  late final GeneratedColumn<String> appleFormattedPrice =
      GeneratedColumn<String>(
        'apple_formatted_price',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _displayOrderMeta = const VerificationMeta(
    'displayOrder',
  );
  @override
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
    'display_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    productId,
    sectionType,
    title,
    slug,
    image,
    price,
    strikeThroughPrice,
    shortDescription,
    descriptionHtml,
    appleIapEnabled,
    appleProductId,
    appleFormattedPrice,
    displayOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dashboard_products_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<DashboardProductData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('strike_through_price')) {
      context.handle(
        _strikeThroughPriceMeta,
        strikeThroughPrice.isAcceptableOrUnknown(
          data['strike_through_price']!,
          _strikeThroughPriceMeta,
        ),
      );
    }
    if (data.containsKey('short_description')) {
      context.handle(
        _shortDescriptionMeta,
        shortDescription.isAcceptableOrUnknown(
          data['short_description']!,
          _shortDescriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_shortDescriptionMeta);
    }
    if (data.containsKey('description_html')) {
      context.handle(
        _descriptionHtmlMeta,
        descriptionHtml.isAcceptableOrUnknown(
          data['description_html']!,
          _descriptionHtmlMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionHtmlMeta);
    }
    if (data.containsKey('apple_iap_enabled')) {
      context.handle(
        _appleIapEnabledMeta,
        appleIapEnabled.isAcceptableOrUnknown(
          data['apple_iap_enabled']!,
          _appleIapEnabledMeta,
        ),
      );
    }
    if (data.containsKey('apple_product_id')) {
      context.handle(
        _appleProductIdMeta,
        appleProductId.isAcceptableOrUnknown(
          data['apple_product_id']!,
          _appleProductIdMeta,
        ),
      );
    }
    if (data.containsKey('apple_formatted_price')) {
      context.handle(
        _appleFormattedPriceMeta,
        appleFormattedPrice.isAcceptableOrUnknown(
          data['apple_formatted_price']!,
          _appleFormattedPriceMeta,
        ),
      );
    }
    if (data.containsKey('display_order')) {
      context.handle(
        _displayOrderMeta,
        displayOrder.isAcceptableOrUnknown(
          data['display_order']!,
          _displayOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {productId, sectionType};
  @override
  DashboardProductData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DashboardProductData(
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      )!,
      sectionType: $DashboardProductsTableTable.$convertersectionType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}section_type'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      ),
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price'],
      )!,
      strikeThroughPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}strike_through_price'],
      ),
      shortDescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_description'],
      )!,
      descriptionHtml: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description_html'],
      )!,
      appleIapEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}apple_iap_enabled'],
      )!,
      appleProductId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}apple_product_id'],
      ),
      appleFormattedPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}apple_formatted_price'],
      ),
      displayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}display_order'],
      )!,
    );
  }

  @override
  $DashboardProductsTableTable createAlias(String alias) {
    return $DashboardProductsTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DashboardProductSectionType, int, int>
  $convertersectionType = const EnumIndexConverter<DashboardProductSectionType>(
    DashboardProductSectionType.values,
  );
}

class DashboardProductData extends DataClass
    implements Insertable<DashboardProductData> {
  final int productId;
  final DashboardProductSectionType sectionType;
  final String title;
  final String slug;
  final String? image;
  final String price;
  final String? strikeThroughPrice;
  final String shortDescription;
  final String descriptionHtml;
  final bool appleIapEnabled;
  final String? appleProductId;
  final String? appleFormattedPrice;
  final int displayOrder;
  const DashboardProductData({
    required this.productId,
    required this.sectionType,
    required this.title,
    required this.slug,
    this.image,
    required this.price,
    this.strikeThroughPrice,
    required this.shortDescription,
    required this.descriptionHtml,
    required this.appleIapEnabled,
    this.appleProductId,
    this.appleFormattedPrice,
    required this.displayOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['product_id'] = Variable<int>(productId);
    {
      map['section_type'] = Variable<int>(
        $DashboardProductsTableTable.$convertersectionType.toSql(sectionType),
      );
    }
    map['title'] = Variable<String>(title);
    map['slug'] = Variable<String>(slug);
    if (!nullToAbsent || image != null) {
      map['image'] = Variable<String>(image);
    }
    map['price'] = Variable<String>(price);
    if (!nullToAbsent || strikeThroughPrice != null) {
      map['strike_through_price'] = Variable<String>(strikeThroughPrice);
    }
    map['short_description'] = Variable<String>(shortDescription);
    map['description_html'] = Variable<String>(descriptionHtml);
    map['apple_iap_enabled'] = Variable<bool>(appleIapEnabled);
    if (!nullToAbsent || appleProductId != null) {
      map['apple_product_id'] = Variable<String>(appleProductId);
    }
    if (!nullToAbsent || appleFormattedPrice != null) {
      map['apple_formatted_price'] = Variable<String>(appleFormattedPrice);
    }
    map['display_order'] = Variable<int>(displayOrder);
    return map;
  }

  DashboardProductsTableCompanion toCompanion(bool nullToAbsent) {
    return DashboardProductsTableCompanion(
      productId: Value(productId),
      sectionType: Value(sectionType),
      title: Value(title),
      slug: Value(slug),
      image: image == null && nullToAbsent
          ? const Value.absent()
          : Value(image),
      price: Value(price),
      strikeThroughPrice: strikeThroughPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(strikeThroughPrice),
      shortDescription: Value(shortDescription),
      descriptionHtml: Value(descriptionHtml),
      appleIapEnabled: Value(appleIapEnabled),
      appleProductId: appleProductId == null && nullToAbsent
          ? const Value.absent()
          : Value(appleProductId),
      appleFormattedPrice: appleFormattedPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(appleFormattedPrice),
      displayOrder: Value(displayOrder),
    );
  }

  factory DashboardProductData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DashboardProductData(
      productId: serializer.fromJson<int>(json['productId']),
      sectionType: $DashboardProductsTableTable.$convertersectionType.fromJson(
        serializer.fromJson<int>(json['sectionType']),
      ),
      title: serializer.fromJson<String>(json['title']),
      slug: serializer.fromJson<String>(json['slug']),
      image: serializer.fromJson<String?>(json['image']),
      price: serializer.fromJson<String>(json['price']),
      strikeThroughPrice: serializer.fromJson<String?>(
        json['strikeThroughPrice'],
      ),
      shortDescription: serializer.fromJson<String>(json['shortDescription']),
      descriptionHtml: serializer.fromJson<String>(json['descriptionHtml']),
      appleIapEnabled: serializer.fromJson<bool>(json['appleIapEnabled']),
      appleProductId: serializer.fromJson<String?>(json['appleProductId']),
      appleFormattedPrice: serializer.fromJson<String?>(
        json['appleFormattedPrice'],
      ),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'productId': serializer.toJson<int>(productId),
      'sectionType': serializer.toJson<int>(
        $DashboardProductsTableTable.$convertersectionType.toJson(sectionType),
      ),
      'title': serializer.toJson<String>(title),
      'slug': serializer.toJson<String>(slug),
      'image': serializer.toJson<String?>(image),
      'price': serializer.toJson<String>(price),
      'strikeThroughPrice': serializer.toJson<String?>(strikeThroughPrice),
      'shortDescription': serializer.toJson<String>(shortDescription),
      'descriptionHtml': serializer.toJson<String>(descriptionHtml),
      'appleIapEnabled': serializer.toJson<bool>(appleIapEnabled),
      'appleProductId': serializer.toJson<String?>(appleProductId),
      'appleFormattedPrice': serializer.toJson<String?>(appleFormattedPrice),
      'displayOrder': serializer.toJson<int>(displayOrder),
    };
  }

  DashboardProductData copyWith({
    int? productId,
    DashboardProductSectionType? sectionType,
    String? title,
    String? slug,
    Value<String?> image = const Value.absent(),
    String? price,
    Value<String?> strikeThroughPrice = const Value.absent(),
    String? shortDescription,
    String? descriptionHtml,
    bool? appleIapEnabled,
    Value<String?> appleProductId = const Value.absent(),
    Value<String?> appleFormattedPrice = const Value.absent(),
    int? displayOrder,
  }) => DashboardProductData(
    productId: productId ?? this.productId,
    sectionType: sectionType ?? this.sectionType,
    title: title ?? this.title,
    slug: slug ?? this.slug,
    image: image.present ? image.value : this.image,
    price: price ?? this.price,
    strikeThroughPrice: strikeThroughPrice.present
        ? strikeThroughPrice.value
        : this.strikeThroughPrice,
    shortDescription: shortDescription ?? this.shortDescription,
    descriptionHtml: descriptionHtml ?? this.descriptionHtml,
    appleIapEnabled: appleIapEnabled ?? this.appleIapEnabled,
    appleProductId: appleProductId.present
        ? appleProductId.value
        : this.appleProductId,
    appleFormattedPrice: appleFormattedPrice.present
        ? appleFormattedPrice.value
        : this.appleFormattedPrice,
    displayOrder: displayOrder ?? this.displayOrder,
  );
  DashboardProductData copyWithCompanion(DashboardProductsTableCompanion data) {
    return DashboardProductData(
      productId: data.productId.present ? data.productId.value : this.productId,
      sectionType: data.sectionType.present
          ? data.sectionType.value
          : this.sectionType,
      title: data.title.present ? data.title.value : this.title,
      slug: data.slug.present ? data.slug.value : this.slug,
      image: data.image.present ? data.image.value : this.image,
      price: data.price.present ? data.price.value : this.price,
      strikeThroughPrice: data.strikeThroughPrice.present
          ? data.strikeThroughPrice.value
          : this.strikeThroughPrice,
      shortDescription: data.shortDescription.present
          ? data.shortDescription.value
          : this.shortDescription,
      descriptionHtml: data.descriptionHtml.present
          ? data.descriptionHtml.value
          : this.descriptionHtml,
      appleIapEnabled: data.appleIapEnabled.present
          ? data.appleIapEnabled.value
          : this.appleIapEnabled,
      appleProductId: data.appleProductId.present
          ? data.appleProductId.value
          : this.appleProductId,
      appleFormattedPrice: data.appleFormattedPrice.present
          ? data.appleFormattedPrice.value
          : this.appleFormattedPrice,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DashboardProductData(')
          ..write('productId: $productId, ')
          ..write('sectionType: $sectionType, ')
          ..write('title: $title, ')
          ..write('slug: $slug, ')
          ..write('image: $image, ')
          ..write('price: $price, ')
          ..write('strikeThroughPrice: $strikeThroughPrice, ')
          ..write('shortDescription: $shortDescription, ')
          ..write('descriptionHtml: $descriptionHtml, ')
          ..write('appleIapEnabled: $appleIapEnabled, ')
          ..write('appleProductId: $appleProductId, ')
          ..write('appleFormattedPrice: $appleFormattedPrice, ')
          ..write('displayOrder: $displayOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    productId,
    sectionType,
    title,
    slug,
    image,
    price,
    strikeThroughPrice,
    shortDescription,
    descriptionHtml,
    appleIapEnabled,
    appleProductId,
    appleFormattedPrice,
    displayOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DashboardProductData &&
          other.productId == this.productId &&
          other.sectionType == this.sectionType &&
          other.title == this.title &&
          other.slug == this.slug &&
          other.image == this.image &&
          other.price == this.price &&
          other.strikeThroughPrice == this.strikeThroughPrice &&
          other.shortDescription == this.shortDescription &&
          other.descriptionHtml == this.descriptionHtml &&
          other.appleIapEnabled == this.appleIapEnabled &&
          other.appleProductId == this.appleProductId &&
          other.appleFormattedPrice == this.appleFormattedPrice &&
          other.displayOrder == this.displayOrder);
}

class DashboardProductsTableCompanion
    extends UpdateCompanion<DashboardProductData> {
  final Value<int> productId;
  final Value<DashboardProductSectionType> sectionType;
  final Value<String> title;
  final Value<String> slug;
  final Value<String?> image;
  final Value<String> price;
  final Value<String?> strikeThroughPrice;
  final Value<String> shortDescription;
  final Value<String> descriptionHtml;
  final Value<bool> appleIapEnabled;
  final Value<String?> appleProductId;
  final Value<String?> appleFormattedPrice;
  final Value<int> displayOrder;
  final Value<int> rowid;
  const DashboardProductsTableCompanion({
    this.productId = const Value.absent(),
    this.sectionType = const Value.absent(),
    this.title = const Value.absent(),
    this.slug = const Value.absent(),
    this.image = const Value.absent(),
    this.price = const Value.absent(),
    this.strikeThroughPrice = const Value.absent(),
    this.shortDescription = const Value.absent(),
    this.descriptionHtml = const Value.absent(),
    this.appleIapEnabled = const Value.absent(),
    this.appleProductId = const Value.absent(),
    this.appleFormattedPrice = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DashboardProductsTableCompanion.insert({
    required int productId,
    required DashboardProductSectionType sectionType,
    required String title,
    required String slug,
    this.image = const Value.absent(),
    required String price,
    this.strikeThroughPrice = const Value.absent(),
    required String shortDescription,
    required String descriptionHtml,
    this.appleIapEnabled = const Value.absent(),
    this.appleProductId = const Value.absent(),
    this.appleFormattedPrice = const Value.absent(),
    required int displayOrder,
    this.rowid = const Value.absent(),
  }) : productId = Value(productId),
       sectionType = Value(sectionType),
       title = Value(title),
       slug = Value(slug),
       price = Value(price),
       shortDescription = Value(shortDescription),
       descriptionHtml = Value(descriptionHtml),
       displayOrder = Value(displayOrder);
  static Insertable<DashboardProductData> custom({
    Expression<int>? productId,
    Expression<int>? sectionType,
    Expression<String>? title,
    Expression<String>? slug,
    Expression<String>? image,
    Expression<String>? price,
    Expression<String>? strikeThroughPrice,
    Expression<String>? shortDescription,
    Expression<String>? descriptionHtml,
    Expression<bool>? appleIapEnabled,
    Expression<String>? appleProductId,
    Expression<String>? appleFormattedPrice,
    Expression<int>? displayOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (productId != null) 'product_id': productId,
      if (sectionType != null) 'section_type': sectionType,
      if (title != null) 'title': title,
      if (slug != null) 'slug': slug,
      if (image != null) 'image': image,
      if (price != null) 'price': price,
      if (strikeThroughPrice != null)
        'strike_through_price': strikeThroughPrice,
      if (shortDescription != null) 'short_description': shortDescription,
      if (descriptionHtml != null) 'description_html': descriptionHtml,
      if (appleIapEnabled != null) 'apple_iap_enabled': appleIapEnabled,
      if (appleProductId != null) 'apple_product_id': appleProductId,
      if (appleFormattedPrice != null)
        'apple_formatted_price': appleFormattedPrice,
      if (displayOrder != null) 'display_order': displayOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DashboardProductsTableCompanion copyWith({
    Value<int>? productId,
    Value<DashboardProductSectionType>? sectionType,
    Value<String>? title,
    Value<String>? slug,
    Value<String?>? image,
    Value<String>? price,
    Value<String?>? strikeThroughPrice,
    Value<String>? shortDescription,
    Value<String>? descriptionHtml,
    Value<bool>? appleIapEnabled,
    Value<String?>? appleProductId,
    Value<String?>? appleFormattedPrice,
    Value<int>? displayOrder,
    Value<int>? rowid,
  }) {
    return DashboardProductsTableCompanion(
      productId: productId ?? this.productId,
      sectionType: sectionType ?? this.sectionType,
      title: title ?? this.title,
      slug: slug ?? this.slug,
      image: image ?? this.image,
      price: price ?? this.price,
      strikeThroughPrice: strikeThroughPrice ?? this.strikeThroughPrice,
      shortDescription: shortDescription ?? this.shortDescription,
      descriptionHtml: descriptionHtml ?? this.descriptionHtml,
      appleIapEnabled: appleIapEnabled ?? this.appleIapEnabled,
      appleProductId: appleProductId ?? this.appleProductId,
      appleFormattedPrice: appleFormattedPrice ?? this.appleFormattedPrice,
      displayOrder: displayOrder ?? this.displayOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (sectionType.present) {
      map['section_type'] = Variable<int>(
        $DashboardProductsTableTable.$convertersectionType.toSql(
          sectionType.value,
        ),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (price.present) {
      map['price'] = Variable<String>(price.value);
    }
    if (strikeThroughPrice.present) {
      map['strike_through_price'] = Variable<String>(strikeThroughPrice.value);
    }
    if (shortDescription.present) {
      map['short_description'] = Variable<String>(shortDescription.value);
    }
    if (descriptionHtml.present) {
      map['description_html'] = Variable<String>(descriptionHtml.value);
    }
    if (appleIapEnabled.present) {
      map['apple_iap_enabled'] = Variable<bool>(appleIapEnabled.value);
    }
    if (appleProductId.present) {
      map['apple_product_id'] = Variable<String>(appleProductId.value);
    }
    if (appleFormattedPrice.present) {
      map['apple_formatted_price'] = Variable<String>(
        appleFormattedPrice.value,
      );
    }
    if (displayOrder.present) {
      map['display_order'] = Variable<int>(displayOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DashboardProductsTableCompanion(')
          ..write('productId: $productId, ')
          ..write('sectionType: $sectionType, ')
          ..write('title: $title, ')
          ..write('slug: $slug, ')
          ..write('image: $image, ')
          ..write('price: $price, ')
          ..write('strikeThroughPrice: $strikeThroughPrice, ')
          ..write('shortDescription: $shortDescription, ')
          ..write('descriptionHtml: $descriptionHtml, ')
          ..write('appleIapEnabled: $appleIapEnabled, ')
          ..write('appleProductId: $appleProductId, ')
          ..write('appleFormattedPrice: $appleFormattedPrice, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DownloadsTableTable extends DownloadsTable
    with TableInfo<$DownloadsTableTable, DownloadsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _courseMeta = const VerificationMeta('course');
  @override
  late final GeneratedColumn<String> course = GeneratedColumn<String>(
    'course',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterMeta = const VerificationMeta(
    'chapter',
  );
  @override
  late final GeneratedColumn<String> chapter = GeneratedColumn<String>(
    'chapter',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeInBytesMeta = const VerificationMeta(
    'sizeInBytes',
  );
  @override
  late final GeneratedColumn<BigInt> sizeInBytes = GeneratedColumn<BigInt>(
    'size_in_bytes',
    aliasedName,
    false,
    type: DriftSqlType.bigInt,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _downloadedDateMeta = const VerificationMeta(
    'downloadedDate',
  );
  @override
  late final GeneratedColumn<String> downloadedDate = GeneratedColumn<String>(
    'downloaded_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeIndexMeta = const VerificationMeta(
    'typeIndex',
  );
  @override
  late final GeneratedColumn<int> typeIndex = GeneratedColumn<int>(
    'type_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusIndexMeta = const VerificationMeta(
    'statusIndex',
  );
  @override
  late final GeneratedColumn<int> statusIndex = GeneratedColumn<int>(
    'status_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<int> progress = GeneratedColumn<int>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _thumbnailUrlMeta = const VerificationMeta(
    'thumbnailUrl',
  );
  @override
  late final GeneratedColumn<String> thumbnailUrl = GeneratedColumn<String>(
    'thumbnail_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMeta = const VerificationMeta(
    'duration',
  );
  @override
  late final GeneratedColumn<String> duration = GeneratedColumn<String>(
    'duration',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileTypeMeta = const VerificationMeta(
    'fileType',
  );
  @override
  late final GeneratedColumn<String> fileType = GeneratedColumn<String>(
    'file_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contentUrlMeta = const VerificationMeta(
    'contentUrl',
  );
  @override
  late final GeneratedColumn<String> contentUrl = GeneratedColumn<String>(
    'content_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isWatermarkedMeta = const VerificationMeta(
    'isWatermarked',
  );
  @override
  late final GeneratedColumn<bool> isWatermarked = GeneratedColumn<bool>(
    'is_watermarked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_watermarked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    course,
    chapter,
    filePath,
    sizeInBytes,
    downloadedDate,
    typeIndex,
    statusIndex,
    progress,
    thumbnailUrl,
    duration,
    fileType,
    contentUrl,
    isWatermarked,
    taskId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'downloads_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<DownloadsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('course')) {
      context.handle(
        _courseMeta,
        course.isAcceptableOrUnknown(data['course']!, _courseMeta),
      );
    } else if (isInserting) {
      context.missing(_courseMeta);
    }
    if (data.containsKey('chapter')) {
      context.handle(
        _chapterMeta,
        chapter.isAcceptableOrUnknown(data['chapter']!, _chapterMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    }
    if (data.containsKey('size_in_bytes')) {
      context.handle(
        _sizeInBytesMeta,
        sizeInBytes.isAcceptableOrUnknown(
          data['size_in_bytes']!,
          _sizeInBytesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sizeInBytesMeta);
    }
    if (data.containsKey('downloaded_date')) {
      context.handle(
        _downloadedDateMeta,
        downloadedDate.isAcceptableOrUnknown(
          data['downloaded_date']!,
          _downloadedDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_downloadedDateMeta);
    }
    if (data.containsKey('type_index')) {
      context.handle(
        _typeIndexMeta,
        typeIndex.isAcceptableOrUnknown(data['type_index']!, _typeIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_typeIndexMeta);
    }
    if (data.containsKey('status_index')) {
      context.handle(
        _statusIndexMeta,
        statusIndex.isAcceptableOrUnknown(
          data['status_index']!,
          _statusIndexMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_statusIndexMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('thumbnail_url')) {
      context.handle(
        _thumbnailUrlMeta,
        thumbnailUrl.isAcceptableOrUnknown(
          data['thumbnail_url']!,
          _thumbnailUrlMeta,
        ),
      );
    }
    if (data.containsKey('duration')) {
      context.handle(
        _durationMeta,
        duration.isAcceptableOrUnknown(data['duration']!, _durationMeta),
      );
    }
    if (data.containsKey('file_type')) {
      context.handle(
        _fileTypeMeta,
        fileType.isAcceptableOrUnknown(data['file_type']!, _fileTypeMeta),
      );
    }
    if (data.containsKey('content_url')) {
      context.handle(
        _contentUrlMeta,
        contentUrl.isAcceptableOrUnknown(data['content_url']!, _contentUrlMeta),
      );
    }
    if (data.containsKey('is_watermarked')) {
      context.handle(
        _isWatermarkedMeta,
        isWatermarked.isAcceptableOrUnknown(
          data['is_watermarked']!,
          _isWatermarkedMeta,
        ),
      );
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DownloadsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      course: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}course'],
      )!,
      chapter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      ),
      sizeInBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.bigInt,
        data['${effectivePrefix}size_in_bytes'],
      )!,
      downloadedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}downloaded_date'],
      )!,
      typeIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type_index'],
      )!,
      statusIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status_index'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}progress'],
      )!,
      thumbnailUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_url'],
      ),
      duration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}duration'],
      ),
      fileType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_type'],
      ),
      contentUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_url'],
      ),
      isWatermarked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_watermarked'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      ),
    );
  }

  @override
  $DownloadsTableTable createAlias(String alias) {
    return $DownloadsTableTable(attachedDatabase, alias);
  }
}

class DownloadsTableData extends DataClass
    implements Insertable<DownloadsTableData> {
  /// Unique identifier for the download item (e.g. video_id or attachment_id).
  final String id;

  /// Title of the content.
  final String title;

  /// Course title this download belongs to.
  final String course;

  /// Chapter title this download belongs to.
  final String chapter;

  /// Local file path on the device.
  final String? filePath;

  /// Total size of the file in bytes.
  final BigInt sizeInBytes;

  /// Date the download was initiated/completed.
  final String downloadedDate;

  /// Type of download (e.g. video, attachment).
  /// Stored as index of DownloadType enum.
  final int typeIndex;

  /// Current status (e.g. completed, downloading, paused, error).
  /// Stored as index of DownloadStatus enum.
  final int statusIndex;

  /// Download progress (0-100).
  final int progress;

  /// Optional thumbnail URL for the content.
  final String? thumbnailUrl;

  /// Optional duration (for videos).
  final String? duration;

  /// Optional file extension (e.g. "PDF", "DOC").
  final String? fileType;

  /// Original download URL, required to safely manage physical file paths.
  final String? contentUrl;

  /// Whether a watermark was applied to this download.
  final bool isWatermarked;

  /// background_downloader task ID — used to pause/resume attachment downloads.
  /// Null for video downloads (managed by TPStreams SDK).
  final String? taskId;
  const DownloadsTableData({
    required this.id,
    required this.title,
    required this.course,
    required this.chapter,
    this.filePath,
    required this.sizeInBytes,
    required this.downloadedDate,
    required this.typeIndex,
    required this.statusIndex,
    required this.progress,
    this.thumbnailUrl,
    this.duration,
    this.fileType,
    this.contentUrl,
    required this.isWatermarked,
    this.taskId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['course'] = Variable<String>(course);
    map['chapter'] = Variable<String>(chapter);
    if (!nullToAbsent || filePath != null) {
      map['file_path'] = Variable<String>(filePath);
    }
    map['size_in_bytes'] = Variable<BigInt>(sizeInBytes);
    map['downloaded_date'] = Variable<String>(downloadedDate);
    map['type_index'] = Variable<int>(typeIndex);
    map['status_index'] = Variable<int>(statusIndex);
    map['progress'] = Variable<int>(progress);
    if (!nullToAbsent || thumbnailUrl != null) {
      map['thumbnail_url'] = Variable<String>(thumbnailUrl);
    }
    if (!nullToAbsent || duration != null) {
      map['duration'] = Variable<String>(duration);
    }
    if (!nullToAbsent || fileType != null) {
      map['file_type'] = Variable<String>(fileType);
    }
    if (!nullToAbsent || contentUrl != null) {
      map['content_url'] = Variable<String>(contentUrl);
    }
    map['is_watermarked'] = Variable<bool>(isWatermarked);
    if (!nullToAbsent || taskId != null) {
      map['task_id'] = Variable<String>(taskId);
    }
    return map;
  }

  DownloadsTableCompanion toCompanion(bool nullToAbsent) {
    return DownloadsTableCompanion(
      id: Value(id),
      title: Value(title),
      course: Value(course),
      chapter: Value(chapter),
      filePath: filePath == null && nullToAbsent
          ? const Value.absent()
          : Value(filePath),
      sizeInBytes: Value(sizeInBytes),
      downloadedDate: Value(downloadedDate),
      typeIndex: Value(typeIndex),
      statusIndex: Value(statusIndex),
      progress: Value(progress),
      thumbnailUrl: thumbnailUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailUrl),
      duration: duration == null && nullToAbsent
          ? const Value.absent()
          : Value(duration),
      fileType: fileType == null && nullToAbsent
          ? const Value.absent()
          : Value(fileType),
      contentUrl: contentUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(contentUrl),
      isWatermarked: Value(isWatermarked),
      taskId: taskId == null && nullToAbsent
          ? const Value.absent()
          : Value(taskId),
    );
  }

  factory DownloadsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DownloadsTableData(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      course: serializer.fromJson<String>(json['course']),
      chapter: serializer.fromJson<String>(json['chapter']),
      filePath: serializer.fromJson<String?>(json['filePath']),
      sizeInBytes: serializer.fromJson<BigInt>(json['sizeInBytes']),
      downloadedDate: serializer.fromJson<String>(json['downloadedDate']),
      typeIndex: serializer.fromJson<int>(json['typeIndex']),
      statusIndex: serializer.fromJson<int>(json['statusIndex']),
      progress: serializer.fromJson<int>(json['progress']),
      thumbnailUrl: serializer.fromJson<String?>(json['thumbnailUrl']),
      duration: serializer.fromJson<String?>(json['duration']),
      fileType: serializer.fromJson<String?>(json['fileType']),
      contentUrl: serializer.fromJson<String?>(json['contentUrl']),
      isWatermarked: serializer.fromJson<bool>(json['isWatermarked']),
      taskId: serializer.fromJson<String?>(json['taskId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'course': serializer.toJson<String>(course),
      'chapter': serializer.toJson<String>(chapter),
      'filePath': serializer.toJson<String?>(filePath),
      'sizeInBytes': serializer.toJson<BigInt>(sizeInBytes),
      'downloadedDate': serializer.toJson<String>(downloadedDate),
      'typeIndex': serializer.toJson<int>(typeIndex),
      'statusIndex': serializer.toJson<int>(statusIndex),
      'progress': serializer.toJson<int>(progress),
      'thumbnailUrl': serializer.toJson<String?>(thumbnailUrl),
      'duration': serializer.toJson<String?>(duration),
      'fileType': serializer.toJson<String?>(fileType),
      'contentUrl': serializer.toJson<String?>(contentUrl),
      'isWatermarked': serializer.toJson<bool>(isWatermarked),
      'taskId': serializer.toJson<String?>(taskId),
    };
  }

  DownloadsTableData copyWith({
    String? id,
    String? title,
    String? course,
    String? chapter,
    Value<String?> filePath = const Value.absent(),
    BigInt? sizeInBytes,
    String? downloadedDate,
    int? typeIndex,
    int? statusIndex,
    int? progress,
    Value<String?> thumbnailUrl = const Value.absent(),
    Value<String?> duration = const Value.absent(),
    Value<String?> fileType = const Value.absent(),
    Value<String?> contentUrl = const Value.absent(),
    bool? isWatermarked,
    Value<String?> taskId = const Value.absent(),
  }) => DownloadsTableData(
    id: id ?? this.id,
    title: title ?? this.title,
    course: course ?? this.course,
    chapter: chapter ?? this.chapter,
    filePath: filePath.present ? filePath.value : this.filePath,
    sizeInBytes: sizeInBytes ?? this.sizeInBytes,
    downloadedDate: downloadedDate ?? this.downloadedDate,
    typeIndex: typeIndex ?? this.typeIndex,
    statusIndex: statusIndex ?? this.statusIndex,
    progress: progress ?? this.progress,
    thumbnailUrl: thumbnailUrl.present ? thumbnailUrl.value : this.thumbnailUrl,
    duration: duration.present ? duration.value : this.duration,
    fileType: fileType.present ? fileType.value : this.fileType,
    contentUrl: contentUrl.present ? contentUrl.value : this.contentUrl,
    isWatermarked: isWatermarked ?? this.isWatermarked,
    taskId: taskId.present ? taskId.value : this.taskId,
  );
  DownloadsTableData copyWithCompanion(DownloadsTableCompanion data) {
    return DownloadsTableData(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      course: data.course.present ? data.course.value : this.course,
      chapter: data.chapter.present ? data.chapter.value : this.chapter,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      sizeInBytes: data.sizeInBytes.present
          ? data.sizeInBytes.value
          : this.sizeInBytes,
      downloadedDate: data.downloadedDate.present
          ? data.downloadedDate.value
          : this.downloadedDate,
      typeIndex: data.typeIndex.present ? data.typeIndex.value : this.typeIndex,
      statusIndex: data.statusIndex.present
          ? data.statusIndex.value
          : this.statusIndex,
      progress: data.progress.present ? data.progress.value : this.progress,
      thumbnailUrl: data.thumbnailUrl.present
          ? data.thumbnailUrl.value
          : this.thumbnailUrl,
      duration: data.duration.present ? data.duration.value : this.duration,
      fileType: data.fileType.present ? data.fileType.value : this.fileType,
      contentUrl: data.contentUrl.present
          ? data.contentUrl.value
          : this.contentUrl,
      isWatermarked: data.isWatermarked.present
          ? data.isWatermarked.value
          : this.isWatermarked,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DownloadsTableData(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('course: $course, ')
          ..write('chapter: $chapter, ')
          ..write('filePath: $filePath, ')
          ..write('sizeInBytes: $sizeInBytes, ')
          ..write('downloadedDate: $downloadedDate, ')
          ..write('typeIndex: $typeIndex, ')
          ..write('statusIndex: $statusIndex, ')
          ..write('progress: $progress, ')
          ..write('thumbnailUrl: $thumbnailUrl, ')
          ..write('duration: $duration, ')
          ..write('fileType: $fileType, ')
          ..write('contentUrl: $contentUrl, ')
          ..write('isWatermarked: $isWatermarked, ')
          ..write('taskId: $taskId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    course,
    chapter,
    filePath,
    sizeInBytes,
    downloadedDate,
    typeIndex,
    statusIndex,
    progress,
    thumbnailUrl,
    duration,
    fileType,
    contentUrl,
    isWatermarked,
    taskId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DownloadsTableData &&
          other.id == this.id &&
          other.title == this.title &&
          other.course == this.course &&
          other.chapter == this.chapter &&
          other.filePath == this.filePath &&
          other.sizeInBytes == this.sizeInBytes &&
          other.downloadedDate == this.downloadedDate &&
          other.typeIndex == this.typeIndex &&
          other.statusIndex == this.statusIndex &&
          other.progress == this.progress &&
          other.thumbnailUrl == this.thumbnailUrl &&
          other.duration == this.duration &&
          other.fileType == this.fileType &&
          other.contentUrl == this.contentUrl &&
          other.isWatermarked == this.isWatermarked &&
          other.taskId == this.taskId);
}

class DownloadsTableCompanion extends UpdateCompanion<DownloadsTableData> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> course;
  final Value<String> chapter;
  final Value<String?> filePath;
  final Value<BigInt> sizeInBytes;
  final Value<String> downloadedDate;
  final Value<int> typeIndex;
  final Value<int> statusIndex;
  final Value<int> progress;
  final Value<String?> thumbnailUrl;
  final Value<String?> duration;
  final Value<String?> fileType;
  final Value<String?> contentUrl;
  final Value<bool> isWatermarked;
  final Value<String?> taskId;
  final Value<int> rowid;
  const DownloadsTableCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.course = const Value.absent(),
    this.chapter = const Value.absent(),
    this.filePath = const Value.absent(),
    this.sizeInBytes = const Value.absent(),
    this.downloadedDate = const Value.absent(),
    this.typeIndex = const Value.absent(),
    this.statusIndex = const Value.absent(),
    this.progress = const Value.absent(),
    this.thumbnailUrl = const Value.absent(),
    this.duration = const Value.absent(),
    this.fileType = const Value.absent(),
    this.contentUrl = const Value.absent(),
    this.isWatermarked = const Value.absent(),
    this.taskId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadsTableCompanion.insert({
    required String id,
    required String title,
    required String course,
    required String chapter,
    this.filePath = const Value.absent(),
    required BigInt sizeInBytes,
    required String downloadedDate,
    required int typeIndex,
    required int statusIndex,
    this.progress = const Value.absent(),
    this.thumbnailUrl = const Value.absent(),
    this.duration = const Value.absent(),
    this.fileType = const Value.absent(),
    this.contentUrl = const Value.absent(),
    this.isWatermarked = const Value.absent(),
    this.taskId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       course = Value(course),
       chapter = Value(chapter),
       sizeInBytes = Value(sizeInBytes),
       downloadedDate = Value(downloadedDate),
       typeIndex = Value(typeIndex),
       statusIndex = Value(statusIndex);
  static Insertable<DownloadsTableData> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? course,
    Expression<String>? chapter,
    Expression<String>? filePath,
    Expression<BigInt>? sizeInBytes,
    Expression<String>? downloadedDate,
    Expression<int>? typeIndex,
    Expression<int>? statusIndex,
    Expression<int>? progress,
    Expression<String>? thumbnailUrl,
    Expression<String>? duration,
    Expression<String>? fileType,
    Expression<String>? contentUrl,
    Expression<bool>? isWatermarked,
    Expression<String>? taskId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (course != null) 'course': course,
      if (chapter != null) 'chapter': chapter,
      if (filePath != null) 'file_path': filePath,
      if (sizeInBytes != null) 'size_in_bytes': sizeInBytes,
      if (downloadedDate != null) 'downloaded_date': downloadedDate,
      if (typeIndex != null) 'type_index': typeIndex,
      if (statusIndex != null) 'status_index': statusIndex,
      if (progress != null) 'progress': progress,
      if (thumbnailUrl != null) 'thumbnail_url': thumbnailUrl,
      if (duration != null) 'duration': duration,
      if (fileType != null) 'file_type': fileType,
      if (contentUrl != null) 'content_url': contentUrl,
      if (isWatermarked != null) 'is_watermarked': isWatermarked,
      if (taskId != null) 'task_id': taskId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? course,
    Value<String>? chapter,
    Value<String?>? filePath,
    Value<BigInt>? sizeInBytes,
    Value<String>? downloadedDate,
    Value<int>? typeIndex,
    Value<int>? statusIndex,
    Value<int>? progress,
    Value<String?>? thumbnailUrl,
    Value<String?>? duration,
    Value<String?>? fileType,
    Value<String?>? contentUrl,
    Value<bool>? isWatermarked,
    Value<String?>? taskId,
    Value<int>? rowid,
  }) {
    return DownloadsTableCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      course: course ?? this.course,
      chapter: chapter ?? this.chapter,
      filePath: filePath ?? this.filePath,
      sizeInBytes: sizeInBytes ?? this.sizeInBytes,
      downloadedDate: downloadedDate ?? this.downloadedDate,
      typeIndex: typeIndex ?? this.typeIndex,
      statusIndex: statusIndex ?? this.statusIndex,
      progress: progress ?? this.progress,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      duration: duration ?? this.duration,
      fileType: fileType ?? this.fileType,
      contentUrl: contentUrl ?? this.contentUrl,
      isWatermarked: isWatermarked ?? this.isWatermarked,
      taskId: taskId ?? this.taskId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (course.present) {
      map['course'] = Variable<String>(course.value);
    }
    if (chapter.present) {
      map['chapter'] = Variable<String>(chapter.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (sizeInBytes.present) {
      map['size_in_bytes'] = Variable<BigInt>(sizeInBytes.value);
    }
    if (downloadedDate.present) {
      map['downloaded_date'] = Variable<String>(downloadedDate.value);
    }
    if (typeIndex.present) {
      map['type_index'] = Variable<int>(typeIndex.value);
    }
    if (statusIndex.present) {
      map['status_index'] = Variable<int>(statusIndex.value);
    }
    if (progress.present) {
      map['progress'] = Variable<int>(progress.value);
    }
    if (thumbnailUrl.present) {
      map['thumbnail_url'] = Variable<String>(thumbnailUrl.value);
    }
    if (duration.present) {
      map['duration'] = Variable<String>(duration.value);
    }
    if (fileType.present) {
      map['file_type'] = Variable<String>(fileType.value);
    }
    if (contentUrl.present) {
      map['content_url'] = Variable<String>(contentUrl.value);
    }
    if (isWatermarked.present) {
      map['is_watermarked'] = Variable<bool>(isWatermarked.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadsTableCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('course: $course, ')
          ..write('chapter: $chapter, ')
          ..write('filePath: $filePath, ')
          ..write('sizeInBytes: $sizeInBytes, ')
          ..write('downloadedDate: $downloadedDate, ')
          ..write('typeIndex: $typeIndex, ')
          ..write('statusIndex: $statusIndex, ')
          ..write('progress: $progress, ')
          ..write('thumbnailUrl: $thumbnailUrl, ')
          ..write('duration: $duration, ')
          ..write('fileType: $fileType, ')
          ..write('contentUrl: $contentUrl, ')
          ..write('isWatermarked: $isWatermarked, ')
          ..write('taskId: $taskId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DoubtsTableTable extends DoubtsTable
    with TableInfo<$DoubtsTableTable, DoubtsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DoubtsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _topicIdMeta = const VerificationMeta(
    'topicId',
  );
  @override
  late final GeneratedColumn<int> topicId = GeneratedColumn<int>(
    'topic_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _topicNameMeta = const VerificationMeta(
    'topicName',
  );
  @override
  late final GeneratedColumn<String> topicName = GeneratedColumn<String>(
    'topic_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studentNameMeta = const VerificationMeta(
    'studentName',
  );
  @override
  late final GeneratedColumn<String> studentName = GeneratedColumn<String>(
    'student_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _studentAvatarMeta = const VerificationMeta(
    'studentAvatar',
  );
  @override
  late final GeneratedColumn<String> studentAvatar = GeneratedColumn<String>(
    'student_avatar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _replyCountMeta = const VerificationMeta(
    'replyCount',
  );
  @override
  late final GeneratedColumn<int> replyCount = GeneratedColumn<int>(
    'reply_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdHumanizedMeta = const VerificationMeta(
    'createdHumanized',
  );
  @override
  late final GeneratedColumn<String> createdHumanized = GeneratedColumn<String>(
    'created_humanized',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attachmentsMeta = const VerificationMeta(
    'attachments',
  );
  @override
  late final GeneratedColumn<String> attachments = GeneratedColumn<String>(
    'attachments',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _queryTypeMeta = const VerificationMeta(
    'queryType',
  );
  @override
  late final GeneratedColumn<String> queryType = GeneratedColumn<String>(
    'query_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    topicId,
    topicName,
    lessonId,
    title,
    content,
    studentName,
    studentAvatar,
    replyCount,
    status,
    createdAt,
    createdHumanized,
    attachments,
    queryType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'doubts_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<DoubtsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('topic_id')) {
      context.handle(
        _topicIdMeta,
        topicId.isAcceptableOrUnknown(data['topic_id']!, _topicIdMeta),
      );
    }
    if (data.containsKey('topic_name')) {
      context.handle(
        _topicNameMeta,
        topicName.isAcceptableOrUnknown(data['topic_name']!, _topicNameMeta),
      );
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('student_name')) {
      context.handle(
        _studentNameMeta,
        studentName.isAcceptableOrUnknown(
          data['student_name']!,
          _studentNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_studentNameMeta);
    }
    if (data.containsKey('student_avatar')) {
      context.handle(
        _studentAvatarMeta,
        studentAvatar.isAcceptableOrUnknown(
          data['student_avatar']!,
          _studentAvatarMeta,
        ),
      );
    }
    if (data.containsKey('reply_count')) {
      context.handle(
        _replyCountMeta,
        replyCount.isAcceptableOrUnknown(data['reply_count']!, _replyCountMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('created_humanized')) {
      context.handle(
        _createdHumanizedMeta,
        createdHumanized.isAcceptableOrUnknown(
          data['created_humanized']!,
          _createdHumanizedMeta,
        ),
      );
    }
    if (data.containsKey('attachments')) {
      context.handle(
        _attachmentsMeta,
        attachments.isAcceptableOrUnknown(
          data['attachments']!,
          _attachmentsMeta,
        ),
      );
    }
    if (data.containsKey('query_type')) {
      context.handle(
        _queryTypeMeta,
        queryType.isAcceptableOrUnknown(data['query_type']!, _queryTypeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DoubtsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DoubtsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      topicId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}topic_id'],
      ),
      topicName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topic_name'],
      ),
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      studentName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}student_name'],
      )!,
      studentAvatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}student_avatar'],
      ),
      replyCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reply_count'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      createdHumanized: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_humanized'],
      ),
      attachments: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attachments'],
      ),
      queryType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}query_type'],
      ),
    );
  }

  @override
  $DoubtsTableTable createAlias(String alias) {
    return $DoubtsTableTable(attachedDatabase, alias);
  }
}

class DoubtsTableData extends DataClass implements Insertable<DoubtsTableData> {
  final String id;
  final int? topicId;
  final String? topicName;
  final String? lessonId;
  final String title;
  final String content;
  final String studentName;
  final String? studentAvatar;
  final int? replyCount;
  final String status;
  final DateTime createdAt;
  final String? createdHumanized;
  final String? attachments;
  final String? queryType;
  const DoubtsTableData({
    required this.id,
    this.topicId,
    this.topicName,
    this.lessonId,
    required this.title,
    required this.content,
    required this.studentName,
    this.studentAvatar,
    this.replyCount,
    required this.status,
    required this.createdAt,
    this.createdHumanized,
    this.attachments,
    this.queryType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || topicId != null) {
      map['topic_id'] = Variable<int>(topicId);
    }
    if (!nullToAbsent || topicName != null) {
      map['topic_name'] = Variable<String>(topicName);
    }
    if (!nullToAbsent || lessonId != null) {
      map['lesson_id'] = Variable<String>(lessonId);
    }
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['student_name'] = Variable<String>(studentName);
    if (!nullToAbsent || studentAvatar != null) {
      map['student_avatar'] = Variable<String>(studentAvatar);
    }
    if (!nullToAbsent || replyCount != null) {
      map['reply_count'] = Variable<int>(replyCount);
    }
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || createdHumanized != null) {
      map['created_humanized'] = Variable<String>(createdHumanized);
    }
    if (!nullToAbsent || attachments != null) {
      map['attachments'] = Variable<String>(attachments);
    }
    if (!nullToAbsent || queryType != null) {
      map['query_type'] = Variable<String>(queryType);
    }
    return map;
  }

  DoubtsTableCompanion toCompanion(bool nullToAbsent) {
    return DoubtsTableCompanion(
      id: Value(id),
      topicId: topicId == null && nullToAbsent
          ? const Value.absent()
          : Value(topicId),
      topicName: topicName == null && nullToAbsent
          ? const Value.absent()
          : Value(topicName),
      lessonId: lessonId == null && nullToAbsent
          ? const Value.absent()
          : Value(lessonId),
      title: Value(title),
      content: Value(content),
      studentName: Value(studentName),
      studentAvatar: studentAvatar == null && nullToAbsent
          ? const Value.absent()
          : Value(studentAvatar),
      replyCount: replyCount == null && nullToAbsent
          ? const Value.absent()
          : Value(replyCount),
      status: Value(status),
      createdAt: Value(createdAt),
      createdHumanized: createdHumanized == null && nullToAbsent
          ? const Value.absent()
          : Value(createdHumanized),
      attachments: attachments == null && nullToAbsent
          ? const Value.absent()
          : Value(attachments),
      queryType: queryType == null && nullToAbsent
          ? const Value.absent()
          : Value(queryType),
    );
  }

  factory DoubtsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DoubtsTableData(
      id: serializer.fromJson<String>(json['id']),
      topicId: serializer.fromJson<int?>(json['topicId']),
      topicName: serializer.fromJson<String?>(json['topicName']),
      lessonId: serializer.fromJson<String?>(json['lessonId']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      studentName: serializer.fromJson<String>(json['studentName']),
      studentAvatar: serializer.fromJson<String?>(json['studentAvatar']),
      replyCount: serializer.fromJson<int?>(json['replyCount']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      createdHumanized: serializer.fromJson<String?>(json['createdHumanized']),
      attachments: serializer.fromJson<String?>(json['attachments']),
      queryType: serializer.fromJson<String?>(json['queryType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'topicId': serializer.toJson<int?>(topicId),
      'topicName': serializer.toJson<String?>(topicName),
      'lessonId': serializer.toJson<String?>(lessonId),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'studentName': serializer.toJson<String>(studentName),
      'studentAvatar': serializer.toJson<String?>(studentAvatar),
      'replyCount': serializer.toJson<int?>(replyCount),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'createdHumanized': serializer.toJson<String?>(createdHumanized),
      'attachments': serializer.toJson<String?>(attachments),
      'queryType': serializer.toJson<String?>(queryType),
    };
  }

  DoubtsTableData copyWith({
    String? id,
    Value<int?> topicId = const Value.absent(),
    Value<String?> topicName = const Value.absent(),
    Value<String?> lessonId = const Value.absent(),
    String? title,
    String? content,
    String? studentName,
    Value<String?> studentAvatar = const Value.absent(),
    Value<int?> replyCount = const Value.absent(),
    String? status,
    DateTime? createdAt,
    Value<String?> createdHumanized = const Value.absent(),
    Value<String?> attachments = const Value.absent(),
    Value<String?> queryType = const Value.absent(),
  }) => DoubtsTableData(
    id: id ?? this.id,
    topicId: topicId.present ? topicId.value : this.topicId,
    topicName: topicName.present ? topicName.value : this.topicName,
    lessonId: lessonId.present ? lessonId.value : this.lessonId,
    title: title ?? this.title,
    content: content ?? this.content,
    studentName: studentName ?? this.studentName,
    studentAvatar: studentAvatar.present
        ? studentAvatar.value
        : this.studentAvatar,
    replyCount: replyCount.present ? replyCount.value : this.replyCount,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    createdHumanized: createdHumanized.present
        ? createdHumanized.value
        : this.createdHumanized,
    attachments: attachments.present ? attachments.value : this.attachments,
    queryType: queryType.present ? queryType.value : this.queryType,
  );
  DoubtsTableData copyWithCompanion(DoubtsTableCompanion data) {
    return DoubtsTableData(
      id: data.id.present ? data.id.value : this.id,
      topicId: data.topicId.present ? data.topicId.value : this.topicId,
      topicName: data.topicName.present ? data.topicName.value : this.topicName,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      studentName: data.studentName.present
          ? data.studentName.value
          : this.studentName,
      studentAvatar: data.studentAvatar.present
          ? data.studentAvatar.value
          : this.studentAvatar,
      replyCount: data.replyCount.present
          ? data.replyCount.value
          : this.replyCount,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      createdHumanized: data.createdHumanized.present
          ? data.createdHumanized.value
          : this.createdHumanized,
      attachments: data.attachments.present
          ? data.attachments.value
          : this.attachments,
      queryType: data.queryType.present ? data.queryType.value : this.queryType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DoubtsTableData(')
          ..write('id: $id, ')
          ..write('topicId: $topicId, ')
          ..write('topicName: $topicName, ')
          ..write('lessonId: $lessonId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('studentName: $studentName, ')
          ..write('studentAvatar: $studentAvatar, ')
          ..write('replyCount: $replyCount, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdHumanized: $createdHumanized, ')
          ..write('attachments: $attachments, ')
          ..write('queryType: $queryType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    topicId,
    topicName,
    lessonId,
    title,
    content,
    studentName,
    studentAvatar,
    replyCount,
    status,
    createdAt,
    createdHumanized,
    attachments,
    queryType,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DoubtsTableData &&
          other.id == this.id &&
          other.topicId == this.topicId &&
          other.topicName == this.topicName &&
          other.lessonId == this.lessonId &&
          other.title == this.title &&
          other.content == this.content &&
          other.studentName == this.studentName &&
          other.studentAvatar == this.studentAvatar &&
          other.replyCount == this.replyCount &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.createdHumanized == this.createdHumanized &&
          other.attachments == this.attachments &&
          other.queryType == this.queryType);
}

class DoubtsTableCompanion extends UpdateCompanion<DoubtsTableData> {
  final Value<String> id;
  final Value<int?> topicId;
  final Value<String?> topicName;
  final Value<String?> lessonId;
  final Value<String> title;
  final Value<String> content;
  final Value<String> studentName;
  final Value<String?> studentAvatar;
  final Value<int?> replyCount;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<String?> createdHumanized;
  final Value<String?> attachments;
  final Value<String?> queryType;
  final Value<int> rowid;
  const DoubtsTableCompanion({
    this.id = const Value.absent(),
    this.topicId = const Value.absent(),
    this.topicName = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.studentName = const Value.absent(),
    this.studentAvatar = const Value.absent(),
    this.replyCount = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.createdHumanized = const Value.absent(),
    this.attachments = const Value.absent(),
    this.queryType = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DoubtsTableCompanion.insert({
    required String id,
    this.topicId = const Value.absent(),
    this.topicName = const Value.absent(),
    this.lessonId = const Value.absent(),
    required String title,
    required String content,
    required String studentName,
    this.studentAvatar = const Value.absent(),
    this.replyCount = const Value.absent(),
    required String status,
    required DateTime createdAt,
    this.createdHumanized = const Value.absent(),
    this.attachments = const Value.absent(),
    this.queryType = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       content = Value(content),
       studentName = Value(studentName),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<DoubtsTableData> custom({
    Expression<String>? id,
    Expression<int>? topicId,
    Expression<String>? topicName,
    Expression<String>? lessonId,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? studentName,
    Expression<String>? studentAvatar,
    Expression<int>? replyCount,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<String>? createdHumanized,
    Expression<String>? attachments,
    Expression<String>? queryType,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (topicId != null) 'topic_id': topicId,
      if (topicName != null) 'topic_name': topicName,
      if (lessonId != null) 'lesson_id': lessonId,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (studentName != null) 'student_name': studentName,
      if (studentAvatar != null) 'student_avatar': studentAvatar,
      if (replyCount != null) 'reply_count': replyCount,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (createdHumanized != null) 'created_humanized': createdHumanized,
      if (attachments != null) 'attachments': attachments,
      if (queryType != null) 'query_type': queryType,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DoubtsTableCompanion copyWith({
    Value<String>? id,
    Value<int?>? topicId,
    Value<String?>? topicName,
    Value<String?>? lessonId,
    Value<String>? title,
    Value<String>? content,
    Value<String>? studentName,
    Value<String?>? studentAvatar,
    Value<int?>? replyCount,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<String?>? createdHumanized,
    Value<String?>? attachments,
    Value<String?>? queryType,
    Value<int>? rowid,
  }) {
    return DoubtsTableCompanion(
      id: id ?? this.id,
      topicId: topicId ?? this.topicId,
      topicName: topicName ?? this.topicName,
      lessonId: lessonId ?? this.lessonId,
      title: title ?? this.title,
      content: content ?? this.content,
      studentName: studentName ?? this.studentName,
      studentAvatar: studentAvatar ?? this.studentAvatar,
      replyCount: replyCount ?? this.replyCount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      createdHumanized: createdHumanized ?? this.createdHumanized,
      attachments: attachments ?? this.attachments,
      queryType: queryType ?? this.queryType,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (topicId.present) {
      map['topic_id'] = Variable<int>(topicId.value);
    }
    if (topicName.present) {
      map['topic_name'] = Variable<String>(topicName.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (studentName.present) {
      map['student_name'] = Variable<String>(studentName.value);
    }
    if (studentAvatar.present) {
      map['student_avatar'] = Variable<String>(studentAvatar.value);
    }
    if (replyCount.present) {
      map['reply_count'] = Variable<int>(replyCount.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (createdHumanized.present) {
      map['created_humanized'] = Variable<String>(createdHumanized.value);
    }
    if (attachments.present) {
      map['attachments'] = Variable<String>(attachments.value);
    }
    if (queryType.present) {
      map['query_type'] = Variable<String>(queryType.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DoubtsTableCompanion(')
          ..write('id: $id, ')
          ..write('topicId: $topicId, ')
          ..write('topicName: $topicName, ')
          ..write('lessonId: $lessonId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('studentName: $studentName, ')
          ..write('studentAvatar: $studentAvatar, ')
          ..write('replyCount: $replyCount, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdHumanized: $createdHumanized, ')
          ..write('attachments: $attachments, ')
          ..write('queryType: $queryType, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DoubtRepliesTableTable extends DoubtRepliesTable
    with TableInfo<$DoubtRepliesTableTable, DoubtRepliesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DoubtRepliesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doubtIdMeta = const VerificationMeta(
    'doubtId',
  );
  @override
  late final GeneratedColumn<String> doubtId = GeneratedColumn<String>(
    'doubt_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorNameMeta = const VerificationMeta(
    'authorName',
  );
  @override
  late final GeneratedColumn<String> authorName = GeneratedColumn<String>(
    'author_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorAvatarMeta = const VerificationMeta(
    'authorAvatar',
  );
  @override
  late final GeneratedColumn<String> authorAvatar = GeneratedColumn<String>(
    'author_avatar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isMentorMeta = const VerificationMeta(
    'isMentor',
  );
  @override
  late final GeneratedColumn<bool> isMentor = GeneratedColumn<bool>(
    'is_mentor',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_mentor" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdHumanizedMeta = const VerificationMeta(
    'createdHumanized',
  );
  @override
  late final GeneratedColumn<String> createdHumanized = GeneratedColumn<String>(
    'created_humanized',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attachmentsMeta = const VerificationMeta(
    'attachments',
  );
  @override
  late final GeneratedColumn<String> attachments = GeneratedColumn<String>(
    'attachments',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    doubtId,
    content,
    authorName,
    authorAvatar,
    isMentor,
    createdAt,
    createdHumanized,
    attachments,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'doubt_replies_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<DoubtRepliesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('doubt_id')) {
      context.handle(
        _doubtIdMeta,
        doubtId.isAcceptableOrUnknown(data['doubt_id']!, _doubtIdMeta),
      );
    } else if (isInserting) {
      context.missing(_doubtIdMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('author_name')) {
      context.handle(
        _authorNameMeta,
        authorName.isAcceptableOrUnknown(data['author_name']!, _authorNameMeta),
      );
    } else if (isInserting) {
      context.missing(_authorNameMeta);
    }
    if (data.containsKey('author_avatar')) {
      context.handle(
        _authorAvatarMeta,
        authorAvatar.isAcceptableOrUnknown(
          data['author_avatar']!,
          _authorAvatarMeta,
        ),
      );
    }
    if (data.containsKey('is_mentor')) {
      context.handle(
        _isMentorMeta,
        isMentor.isAcceptableOrUnknown(data['is_mentor']!, _isMentorMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('created_humanized')) {
      context.handle(
        _createdHumanizedMeta,
        createdHumanized.isAcceptableOrUnknown(
          data['created_humanized']!,
          _createdHumanizedMeta,
        ),
      );
    }
    if (data.containsKey('attachments')) {
      context.handle(
        _attachmentsMeta,
        attachments.isAcceptableOrUnknown(
          data['attachments']!,
          _attachmentsMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DoubtRepliesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DoubtRepliesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      doubtId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doubt_id'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      authorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_name'],
      )!,
      authorAvatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_avatar'],
      ),
      isMentor: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_mentor'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      createdHumanized: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_humanized'],
      ),
      attachments: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attachments'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
    );
  }

  @override
  $DoubtRepliesTableTable createAlias(String alias) {
    return $DoubtRepliesTableTable(attachedDatabase, alias);
  }
}

class DoubtRepliesTableData extends DataClass
    implements Insertable<DoubtRepliesTableData> {
  final String id;
  final String doubtId;
  final String content;
  final String authorName;
  final String? authorAvatar;
  final bool isMentor;
  final DateTime createdAt;
  final String? createdHumanized;
  final String? attachments;
  final String? source;
  const DoubtRepliesTableData({
    required this.id,
    required this.doubtId,
    required this.content,
    required this.authorName,
    this.authorAvatar,
    required this.isMentor,
    required this.createdAt,
    this.createdHumanized,
    this.attachments,
    this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['doubt_id'] = Variable<String>(doubtId);
    map['content'] = Variable<String>(content);
    map['author_name'] = Variable<String>(authorName);
    if (!nullToAbsent || authorAvatar != null) {
      map['author_avatar'] = Variable<String>(authorAvatar);
    }
    map['is_mentor'] = Variable<bool>(isMentor);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || createdHumanized != null) {
      map['created_humanized'] = Variable<String>(createdHumanized);
    }
    if (!nullToAbsent || attachments != null) {
      map['attachments'] = Variable<String>(attachments);
    }
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    return map;
  }

  DoubtRepliesTableCompanion toCompanion(bool nullToAbsent) {
    return DoubtRepliesTableCompanion(
      id: Value(id),
      doubtId: Value(doubtId),
      content: Value(content),
      authorName: Value(authorName),
      authorAvatar: authorAvatar == null && nullToAbsent
          ? const Value.absent()
          : Value(authorAvatar),
      isMentor: Value(isMentor),
      createdAt: Value(createdAt),
      createdHumanized: createdHumanized == null && nullToAbsent
          ? const Value.absent()
          : Value(createdHumanized),
      attachments: attachments == null && nullToAbsent
          ? const Value.absent()
          : Value(attachments),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
    );
  }

  factory DoubtRepliesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DoubtRepliesTableData(
      id: serializer.fromJson<String>(json['id']),
      doubtId: serializer.fromJson<String>(json['doubtId']),
      content: serializer.fromJson<String>(json['content']),
      authorName: serializer.fromJson<String>(json['authorName']),
      authorAvatar: serializer.fromJson<String?>(json['authorAvatar']),
      isMentor: serializer.fromJson<bool>(json['isMentor']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      createdHumanized: serializer.fromJson<String?>(json['createdHumanized']),
      attachments: serializer.fromJson<String?>(json['attachments']),
      source: serializer.fromJson<String?>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'doubtId': serializer.toJson<String>(doubtId),
      'content': serializer.toJson<String>(content),
      'authorName': serializer.toJson<String>(authorName),
      'authorAvatar': serializer.toJson<String?>(authorAvatar),
      'isMentor': serializer.toJson<bool>(isMentor),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'createdHumanized': serializer.toJson<String?>(createdHumanized),
      'attachments': serializer.toJson<String?>(attachments),
      'source': serializer.toJson<String?>(source),
    };
  }

  DoubtRepliesTableData copyWith({
    String? id,
    String? doubtId,
    String? content,
    String? authorName,
    Value<String?> authorAvatar = const Value.absent(),
    bool? isMentor,
    DateTime? createdAt,
    Value<String?> createdHumanized = const Value.absent(),
    Value<String?> attachments = const Value.absent(),
    Value<String?> source = const Value.absent(),
  }) => DoubtRepliesTableData(
    id: id ?? this.id,
    doubtId: doubtId ?? this.doubtId,
    content: content ?? this.content,
    authorName: authorName ?? this.authorName,
    authorAvatar: authorAvatar.present ? authorAvatar.value : this.authorAvatar,
    isMentor: isMentor ?? this.isMentor,
    createdAt: createdAt ?? this.createdAt,
    createdHumanized: createdHumanized.present
        ? createdHumanized.value
        : this.createdHumanized,
    attachments: attachments.present ? attachments.value : this.attachments,
    source: source.present ? source.value : this.source,
  );
  DoubtRepliesTableData copyWithCompanion(DoubtRepliesTableCompanion data) {
    return DoubtRepliesTableData(
      id: data.id.present ? data.id.value : this.id,
      doubtId: data.doubtId.present ? data.doubtId.value : this.doubtId,
      content: data.content.present ? data.content.value : this.content,
      authorName: data.authorName.present
          ? data.authorName.value
          : this.authorName,
      authorAvatar: data.authorAvatar.present
          ? data.authorAvatar.value
          : this.authorAvatar,
      isMentor: data.isMentor.present ? data.isMentor.value : this.isMentor,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      createdHumanized: data.createdHumanized.present
          ? data.createdHumanized.value
          : this.createdHumanized,
      attachments: data.attachments.present
          ? data.attachments.value
          : this.attachments,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DoubtRepliesTableData(')
          ..write('id: $id, ')
          ..write('doubtId: $doubtId, ')
          ..write('content: $content, ')
          ..write('authorName: $authorName, ')
          ..write('authorAvatar: $authorAvatar, ')
          ..write('isMentor: $isMentor, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdHumanized: $createdHumanized, ')
          ..write('attachments: $attachments, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    doubtId,
    content,
    authorName,
    authorAvatar,
    isMentor,
    createdAt,
    createdHumanized,
    attachments,
    source,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DoubtRepliesTableData &&
          other.id == this.id &&
          other.doubtId == this.doubtId &&
          other.content == this.content &&
          other.authorName == this.authorName &&
          other.authorAvatar == this.authorAvatar &&
          other.isMentor == this.isMentor &&
          other.createdAt == this.createdAt &&
          other.createdHumanized == this.createdHumanized &&
          other.attachments == this.attachments &&
          other.source == this.source);
}

class DoubtRepliesTableCompanion
    extends UpdateCompanion<DoubtRepliesTableData> {
  final Value<String> id;
  final Value<String> doubtId;
  final Value<String> content;
  final Value<String> authorName;
  final Value<String?> authorAvatar;
  final Value<bool> isMentor;
  final Value<DateTime> createdAt;
  final Value<String?> createdHumanized;
  final Value<String?> attachments;
  final Value<String?> source;
  final Value<int> rowid;
  const DoubtRepliesTableCompanion({
    this.id = const Value.absent(),
    this.doubtId = const Value.absent(),
    this.content = const Value.absent(),
    this.authorName = const Value.absent(),
    this.authorAvatar = const Value.absent(),
    this.isMentor = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.createdHumanized = const Value.absent(),
    this.attachments = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DoubtRepliesTableCompanion.insert({
    required String id,
    required String doubtId,
    required String content,
    required String authorName,
    this.authorAvatar = const Value.absent(),
    this.isMentor = const Value.absent(),
    required DateTime createdAt,
    this.createdHumanized = const Value.absent(),
    this.attachments = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       doubtId = Value(doubtId),
       content = Value(content),
       authorName = Value(authorName),
       createdAt = Value(createdAt);
  static Insertable<DoubtRepliesTableData> custom({
    Expression<String>? id,
    Expression<String>? doubtId,
    Expression<String>? content,
    Expression<String>? authorName,
    Expression<String>? authorAvatar,
    Expression<bool>? isMentor,
    Expression<DateTime>? createdAt,
    Expression<String>? createdHumanized,
    Expression<String>? attachments,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (doubtId != null) 'doubt_id': doubtId,
      if (content != null) 'content': content,
      if (authorName != null) 'author_name': authorName,
      if (authorAvatar != null) 'author_avatar': authorAvatar,
      if (isMentor != null) 'is_mentor': isMentor,
      if (createdAt != null) 'created_at': createdAt,
      if (createdHumanized != null) 'created_humanized': createdHumanized,
      if (attachments != null) 'attachments': attachments,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DoubtRepliesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? doubtId,
    Value<String>? content,
    Value<String>? authorName,
    Value<String?>? authorAvatar,
    Value<bool>? isMentor,
    Value<DateTime>? createdAt,
    Value<String?>? createdHumanized,
    Value<String?>? attachments,
    Value<String?>? source,
    Value<int>? rowid,
  }) {
    return DoubtRepliesTableCompanion(
      id: id ?? this.id,
      doubtId: doubtId ?? this.doubtId,
      content: content ?? this.content,
      authorName: authorName ?? this.authorName,
      authorAvatar: authorAvatar ?? this.authorAvatar,
      isMentor: isMentor ?? this.isMentor,
      createdAt: createdAt ?? this.createdAt,
      createdHumanized: createdHumanized ?? this.createdHumanized,
      attachments: attachments ?? this.attachments,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (doubtId.present) {
      map['doubt_id'] = Variable<String>(doubtId.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (authorName.present) {
      map['author_name'] = Variable<String>(authorName.value);
    }
    if (authorAvatar.present) {
      map['author_avatar'] = Variable<String>(authorAvatar.value);
    }
    if (isMentor.present) {
      map['is_mentor'] = Variable<bool>(isMentor.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (createdHumanized.present) {
      map['created_humanized'] = Variable<String>(createdHumanized.value);
    }
    if (attachments.present) {
      map['attachments'] = Variable<String>(attachments.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DoubtRepliesTableCompanion(')
          ..write('id: $id, ')
          ..write('doubtId: $doubtId, ')
          ..write('content: $content, ')
          ..write('authorName: $authorName, ')
          ..write('authorAvatar: $authorAvatar, ')
          ..write('isMentor: $isMentor, ')
          ..write('createdAt: $createdAt, ')
          ..write('createdHumanized: $createdHumanized, ')
          ..write('attachments: $attachments, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DoubtTopicsTableTable extends DoubtTopicsTable
    with TableInfo<$DoubtTopicsTableTable, DoubtTopicsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DoubtTopicsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<int> parentId = GeneratedColumn<int>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hasChildrenMeta = const VerificationMeta(
    'hasChildren',
  );
  @override
  late final GeneratedColumn<bool> hasChildren = GeneratedColumn<bool>(
    'has_children',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_children" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, parentId, hasChildren];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'doubt_topics_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<DoubtTopicsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('has_children')) {
      context.handle(
        _hasChildrenMeta,
        hasChildren.isAcceptableOrUnknown(
          data['has_children']!,
          _hasChildrenMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DoubtTopicsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DoubtTopicsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_id'],
      ),
      hasChildren: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_children'],
      )!,
    );
  }

  @override
  $DoubtTopicsTableTable createAlias(String alias) {
    return $DoubtTopicsTableTable(attachedDatabase, alias);
  }
}

class DoubtTopicsTableData extends DataClass
    implements Insertable<DoubtTopicsTableData> {
  final int id;
  final String title;
  final int? parentId;
  final bool hasChildren;
  const DoubtTopicsTableData({
    required this.id,
    required this.title,
    this.parentId,
    required this.hasChildren,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<int>(parentId);
    }
    map['has_children'] = Variable<bool>(hasChildren);
    return map;
  }

  DoubtTopicsTableCompanion toCompanion(bool nullToAbsent) {
    return DoubtTopicsTableCompanion(
      id: Value(id),
      title: Value(title),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      hasChildren: Value(hasChildren),
    );
  }

  factory DoubtTopicsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DoubtTopicsTableData(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      parentId: serializer.fromJson<int?>(json['parentId']),
      hasChildren: serializer.fromJson<bool>(json['hasChildren']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'parentId': serializer.toJson<int?>(parentId),
      'hasChildren': serializer.toJson<bool>(hasChildren),
    };
  }

  DoubtTopicsTableData copyWith({
    int? id,
    String? title,
    Value<int?> parentId = const Value.absent(),
    bool? hasChildren,
  }) => DoubtTopicsTableData(
    id: id ?? this.id,
    title: title ?? this.title,
    parentId: parentId.present ? parentId.value : this.parentId,
    hasChildren: hasChildren ?? this.hasChildren,
  );
  DoubtTopicsTableData copyWithCompanion(DoubtTopicsTableCompanion data) {
    return DoubtTopicsTableData(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      hasChildren: data.hasChildren.present
          ? data.hasChildren.value
          : this.hasChildren,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DoubtTopicsTableData(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('parentId: $parentId, ')
          ..write('hasChildren: $hasChildren')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, parentId, hasChildren);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DoubtTopicsTableData &&
          other.id == this.id &&
          other.title == this.title &&
          other.parentId == this.parentId &&
          other.hasChildren == this.hasChildren);
}

class DoubtTopicsTableCompanion extends UpdateCompanion<DoubtTopicsTableData> {
  final Value<int> id;
  final Value<String> title;
  final Value<int?> parentId;
  final Value<bool> hasChildren;
  const DoubtTopicsTableCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.parentId = const Value.absent(),
    this.hasChildren = const Value.absent(),
  });
  DoubtTopicsTableCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.parentId = const Value.absent(),
    this.hasChildren = const Value.absent(),
  }) : title = Value(title);
  static Insertable<DoubtTopicsTableData> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<int>? parentId,
    Expression<bool>? hasChildren,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (parentId != null) 'parent_id': parentId,
      if (hasChildren != null) 'has_children': hasChildren,
    });
  }

  DoubtTopicsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<int?>? parentId,
    Value<bool>? hasChildren,
  }) {
    return DoubtTopicsTableCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      parentId: parentId ?? this.parentId,
      hasChildren: hasChildren ?? this.hasChildren,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<int>(parentId.value);
    }
    if (hasChildren.present) {
      map['has_children'] = Variable<bool>(hasChildren.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DoubtTopicsTableCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('parentId: $parentId, ')
          ..write('hasChildren: $hasChildren')
          ..write(')'))
        .toString();
  }
}

class $BookmarkFoldersTableTable extends BookmarkFoldersTable
    with TableInfo<$BookmarkFoldersTableTable, BookmarkFoldersTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarkFoldersTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookmarksCountMeta = const VerificationMeta(
    'bookmarksCount',
  );
  @override
  late final GeneratedColumn<int> bookmarksCount = GeneratedColumn<int>(
    'bookmarks_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, bookmarksCount, userId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmark_folders_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookmarkFoldersTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('bookmarks_count')) {
      context.handle(
        _bookmarksCountMeta,
        bookmarksCount.isAcceptableOrUnknown(
          data['bookmarks_count']!,
          _bookmarksCountMeta,
        ),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookmarkFoldersTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookmarkFoldersTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      bookmarksCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bookmarks_count'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      ),
    );
  }

  @override
  $BookmarkFoldersTableTable createAlias(String alias) {
    return $BookmarkFoldersTableTable(attachedDatabase, alias);
  }
}

class BookmarkFoldersTableData extends DataClass
    implements Insertable<BookmarkFoldersTableData> {
  final int id;
  final String name;
  final int bookmarksCount;
  final int? userId;
  const BookmarkFoldersTableData({
    required this.id,
    required this.name,
    required this.bookmarksCount,
    this.userId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['bookmarks_count'] = Variable<int>(bookmarksCount);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<int>(userId);
    }
    return map;
  }

  BookmarkFoldersTableCompanion toCompanion(bool nullToAbsent) {
    return BookmarkFoldersTableCompanion(
      id: Value(id),
      name: Value(name),
      bookmarksCount: Value(bookmarksCount),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
    );
  }

  factory BookmarkFoldersTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookmarkFoldersTableData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      bookmarksCount: serializer.fromJson<int>(json['bookmarksCount']),
      userId: serializer.fromJson<int?>(json['userId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'bookmarksCount': serializer.toJson<int>(bookmarksCount),
      'userId': serializer.toJson<int?>(userId),
    };
  }

  BookmarkFoldersTableData copyWith({
    int? id,
    String? name,
    int? bookmarksCount,
    Value<int?> userId = const Value.absent(),
  }) => BookmarkFoldersTableData(
    id: id ?? this.id,
    name: name ?? this.name,
    bookmarksCount: bookmarksCount ?? this.bookmarksCount,
    userId: userId.present ? userId.value : this.userId,
  );
  BookmarkFoldersTableData copyWithCompanion(
    BookmarkFoldersTableCompanion data,
  ) {
    return BookmarkFoldersTableData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      bookmarksCount: data.bookmarksCount.present
          ? data.bookmarksCount.value
          : this.bookmarksCount,
      userId: data.userId.present ? data.userId.value : this.userId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookmarkFoldersTableData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bookmarksCount: $bookmarksCount, ')
          ..write('userId: $userId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, bookmarksCount, userId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookmarkFoldersTableData &&
          other.id == this.id &&
          other.name == this.name &&
          other.bookmarksCount == this.bookmarksCount &&
          other.userId == this.userId);
}

class BookmarkFoldersTableCompanion
    extends UpdateCompanion<BookmarkFoldersTableData> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> bookmarksCount;
  final Value<int?> userId;
  const BookmarkFoldersTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.bookmarksCount = const Value.absent(),
    this.userId = const Value.absent(),
  });
  BookmarkFoldersTableCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.bookmarksCount = const Value.absent(),
    this.userId = const Value.absent(),
  }) : name = Value(name);
  static Insertable<BookmarkFoldersTableData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? bookmarksCount,
    Expression<int>? userId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (bookmarksCount != null) 'bookmarks_count': bookmarksCount,
      if (userId != null) 'user_id': userId,
    });
  }

  BookmarkFoldersTableCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? bookmarksCount,
    Value<int?>? userId,
  }) {
    return BookmarkFoldersTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      bookmarksCount: bookmarksCount ?? this.bookmarksCount,
      userId: userId ?? this.userId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (bookmarksCount.present) {
      map['bookmarks_count'] = Variable<int>(bookmarksCount.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarkFoldersTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bookmarksCount: $bookmarksCount, ')
          ..write('userId: $userId')
          ..write(')'))
        .toString();
  }
}

class $BookmarkItemsTableTable extends BookmarkItemsTable
    with TableInfo<$BookmarkItemsTableTable, BookmarkItemsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarkItemsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<int> folderId = GeneratedColumn<int>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bookmark_folders_table (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _folderNameMeta = const VerificationMeta(
    'folderName',
  );
  @override
  late final GeneratedColumn<String> folderName = GeneratedColumn<String>(
    'folder_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<int> lessonId = GeneratedColumn<int>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookmarkTypeMeta = const VerificationMeta(
    'bookmarkType',
  );
  @override
  late final GeneratedColumn<String> bookmarkType = GeneratedColumn<String>(
    'bookmark_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _chapterNameMeta = const VerificationMeta(
    'chapterName',
  );
  @override
  late final GeneratedColumn<String> chapterName = GeneratedColumn<String>(
    'chapter_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isForumPostMeta = const VerificationMeta(
    'isForumPost',
  );
  @override
  late final GeneratedColumn<bool> isForumPost = GeneratedColumn<bool>(
    'is_forum_post',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_forum_post" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdMeta = const VerificationMeta(
    'created',
  );
  @override
  late final GeneratedColumn<DateTime> created = GeneratedColumn<DateTime>(
    'created',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptIdMeta = const VerificationMeta(
    'attemptId',
  );
  @override
  late final GeneratedColumn<int> attemptId = GeneratedColumn<int>(
    'attempt_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    folderId,
    folderName,
    lessonId,
    bookmarkType,
    title,
    chapterName,
    slug,
    isForumPost,
    created,
    attemptId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmark_items_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookmarkItemsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    if (data.containsKey('folder_name')) {
      context.handle(
        _folderNameMeta,
        folderName.isAcceptableOrUnknown(data['folder_name']!, _folderNameMeta),
      );
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('bookmark_type')) {
      context.handle(
        _bookmarkTypeMeta,
        bookmarkType.isAcceptableOrUnknown(
          data['bookmark_type']!,
          _bookmarkTypeMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('chapter_name')) {
      context.handle(
        _chapterNameMeta,
        chapterName.isAcceptableOrUnknown(
          data['chapter_name']!,
          _chapterNameMeta,
        ),
      );
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    }
    if (data.containsKey('is_forum_post')) {
      context.handle(
        _isForumPostMeta,
        isForumPost.isAcceptableOrUnknown(
          data['is_forum_post']!,
          _isForumPostMeta,
        ),
      );
    }
    if (data.containsKey('created')) {
      context.handle(
        _createdMeta,
        created.isAcceptableOrUnknown(data['created']!, _createdMeta),
      );
    }
    if (data.containsKey('attempt_id')) {
      context.handle(
        _attemptIdMeta,
        attemptId.isAcceptableOrUnknown(data['attempt_id']!, _attemptIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookmarkItemsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookmarkItemsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}folder_id'],
      ),
      folderName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_name'],
      ),
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_id'],
      )!,
      bookmarkType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookmark_type'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      chapterName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_name'],
      ),
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      ),
      isForumPost: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_forum_post'],
      )!,
      created: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created'],
      ),
      attemptId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempt_id'],
      ),
    );
  }

  @override
  $BookmarkItemsTableTable createAlias(String alias) {
    return $BookmarkItemsTableTable(attachedDatabase, alias);
  }
}

class BookmarkItemsTableData extends DataClass
    implements Insertable<BookmarkItemsTableData> {
  final int id;
  final int? folderId;
  final String? folderName;
  final int lessonId;
  final String? bookmarkType;
  final String? title;
  final String? chapterName;
  final String? slug;
  final bool isForumPost;
  final DateTime? created;
  final int? attemptId;
  const BookmarkItemsTableData({
    required this.id,
    this.folderId,
    this.folderName,
    required this.lessonId,
    this.bookmarkType,
    this.title,
    this.chapterName,
    this.slug,
    required this.isForumPost,
    this.created,
    this.attemptId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<int>(folderId);
    }
    if (!nullToAbsent || folderName != null) {
      map['folder_name'] = Variable<String>(folderName);
    }
    map['lesson_id'] = Variable<int>(lessonId);
    if (!nullToAbsent || bookmarkType != null) {
      map['bookmark_type'] = Variable<String>(bookmarkType);
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || chapterName != null) {
      map['chapter_name'] = Variable<String>(chapterName);
    }
    if (!nullToAbsent || slug != null) {
      map['slug'] = Variable<String>(slug);
    }
    map['is_forum_post'] = Variable<bool>(isForumPost);
    if (!nullToAbsent || created != null) {
      map['created'] = Variable<DateTime>(created);
    }
    if (!nullToAbsent || attemptId != null) {
      map['attempt_id'] = Variable<int>(attemptId);
    }
    return map;
  }

  BookmarkItemsTableCompanion toCompanion(bool nullToAbsent) {
    return BookmarkItemsTableCompanion(
      id: Value(id),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
      folderName: folderName == null && nullToAbsent
          ? const Value.absent()
          : Value(folderName),
      lessonId: Value(lessonId),
      bookmarkType: bookmarkType == null && nullToAbsent
          ? const Value.absent()
          : Value(bookmarkType),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      chapterName: chapterName == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterName),
      slug: slug == null && nullToAbsent ? const Value.absent() : Value(slug),
      isForumPost: Value(isForumPost),
      created: created == null && nullToAbsent
          ? const Value.absent()
          : Value(created),
      attemptId: attemptId == null && nullToAbsent
          ? const Value.absent()
          : Value(attemptId),
    );
  }

  factory BookmarkItemsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookmarkItemsTableData(
      id: serializer.fromJson<int>(json['id']),
      folderId: serializer.fromJson<int?>(json['folderId']),
      folderName: serializer.fromJson<String?>(json['folderName']),
      lessonId: serializer.fromJson<int>(json['lessonId']),
      bookmarkType: serializer.fromJson<String?>(json['bookmarkType']),
      title: serializer.fromJson<String?>(json['title']),
      chapterName: serializer.fromJson<String?>(json['chapterName']),
      slug: serializer.fromJson<String?>(json['slug']),
      isForumPost: serializer.fromJson<bool>(json['isForumPost']),
      created: serializer.fromJson<DateTime?>(json['created']),
      attemptId: serializer.fromJson<int?>(json['attemptId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'folderId': serializer.toJson<int?>(folderId),
      'folderName': serializer.toJson<String?>(folderName),
      'lessonId': serializer.toJson<int>(lessonId),
      'bookmarkType': serializer.toJson<String?>(bookmarkType),
      'title': serializer.toJson<String?>(title),
      'chapterName': serializer.toJson<String?>(chapterName),
      'slug': serializer.toJson<String?>(slug),
      'isForumPost': serializer.toJson<bool>(isForumPost),
      'created': serializer.toJson<DateTime?>(created),
      'attemptId': serializer.toJson<int?>(attemptId),
    };
  }

  BookmarkItemsTableData copyWith({
    int? id,
    Value<int?> folderId = const Value.absent(),
    Value<String?> folderName = const Value.absent(),
    int? lessonId,
    Value<String?> bookmarkType = const Value.absent(),
    Value<String?> title = const Value.absent(),
    Value<String?> chapterName = const Value.absent(),
    Value<String?> slug = const Value.absent(),
    bool? isForumPost,
    Value<DateTime?> created = const Value.absent(),
    Value<int?> attemptId = const Value.absent(),
  }) => BookmarkItemsTableData(
    id: id ?? this.id,
    folderId: folderId.present ? folderId.value : this.folderId,
    folderName: folderName.present ? folderName.value : this.folderName,
    lessonId: lessonId ?? this.lessonId,
    bookmarkType: bookmarkType.present ? bookmarkType.value : this.bookmarkType,
    title: title.present ? title.value : this.title,
    chapterName: chapterName.present ? chapterName.value : this.chapterName,
    slug: slug.present ? slug.value : this.slug,
    isForumPost: isForumPost ?? this.isForumPost,
    created: created.present ? created.value : this.created,
    attemptId: attemptId.present ? attemptId.value : this.attemptId,
  );
  BookmarkItemsTableData copyWithCompanion(BookmarkItemsTableCompanion data) {
    return BookmarkItemsTableData(
      id: data.id.present ? data.id.value : this.id,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      folderName: data.folderName.present
          ? data.folderName.value
          : this.folderName,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      bookmarkType: data.bookmarkType.present
          ? data.bookmarkType.value
          : this.bookmarkType,
      title: data.title.present ? data.title.value : this.title,
      chapterName: data.chapterName.present
          ? data.chapterName.value
          : this.chapterName,
      slug: data.slug.present ? data.slug.value : this.slug,
      isForumPost: data.isForumPost.present
          ? data.isForumPost.value
          : this.isForumPost,
      created: data.created.present ? data.created.value : this.created,
      attemptId: data.attemptId.present ? data.attemptId.value : this.attemptId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookmarkItemsTableData(')
          ..write('id: $id, ')
          ..write('folderId: $folderId, ')
          ..write('folderName: $folderName, ')
          ..write('lessonId: $lessonId, ')
          ..write('bookmarkType: $bookmarkType, ')
          ..write('title: $title, ')
          ..write('chapterName: $chapterName, ')
          ..write('slug: $slug, ')
          ..write('isForumPost: $isForumPost, ')
          ..write('created: $created, ')
          ..write('attemptId: $attemptId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    folderId,
    folderName,
    lessonId,
    bookmarkType,
    title,
    chapterName,
    slug,
    isForumPost,
    created,
    attemptId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookmarkItemsTableData &&
          other.id == this.id &&
          other.folderId == this.folderId &&
          other.folderName == this.folderName &&
          other.lessonId == this.lessonId &&
          other.bookmarkType == this.bookmarkType &&
          other.title == this.title &&
          other.chapterName == this.chapterName &&
          other.slug == this.slug &&
          other.isForumPost == this.isForumPost &&
          other.created == this.created &&
          other.attemptId == this.attemptId);
}

class BookmarkItemsTableCompanion
    extends UpdateCompanion<BookmarkItemsTableData> {
  final Value<int> id;
  final Value<int?> folderId;
  final Value<String?> folderName;
  final Value<int> lessonId;
  final Value<String?> bookmarkType;
  final Value<String?> title;
  final Value<String?> chapterName;
  final Value<String?> slug;
  final Value<bool> isForumPost;
  final Value<DateTime?> created;
  final Value<int?> attemptId;
  const BookmarkItemsTableCompanion({
    this.id = const Value.absent(),
    this.folderId = const Value.absent(),
    this.folderName = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.bookmarkType = const Value.absent(),
    this.title = const Value.absent(),
    this.chapterName = const Value.absent(),
    this.slug = const Value.absent(),
    this.isForumPost = const Value.absent(),
    this.created = const Value.absent(),
    this.attemptId = const Value.absent(),
  });
  BookmarkItemsTableCompanion.insert({
    this.id = const Value.absent(),
    this.folderId = const Value.absent(),
    this.folderName = const Value.absent(),
    required int lessonId,
    this.bookmarkType = const Value.absent(),
    this.title = const Value.absent(),
    this.chapterName = const Value.absent(),
    this.slug = const Value.absent(),
    this.isForumPost = const Value.absent(),
    this.created = const Value.absent(),
    this.attemptId = const Value.absent(),
  }) : lessonId = Value(lessonId);
  static Insertable<BookmarkItemsTableData> custom({
    Expression<int>? id,
    Expression<int>? folderId,
    Expression<String>? folderName,
    Expression<int>? lessonId,
    Expression<String>? bookmarkType,
    Expression<String>? title,
    Expression<String>? chapterName,
    Expression<String>? slug,
    Expression<bool>? isForumPost,
    Expression<DateTime>? created,
    Expression<int>? attemptId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (folderId != null) 'folder_id': folderId,
      if (folderName != null) 'folder_name': folderName,
      if (lessonId != null) 'lesson_id': lessonId,
      if (bookmarkType != null) 'bookmark_type': bookmarkType,
      if (title != null) 'title': title,
      if (chapterName != null) 'chapter_name': chapterName,
      if (slug != null) 'slug': slug,
      if (isForumPost != null) 'is_forum_post': isForumPost,
      if (created != null) 'created': created,
      if (attemptId != null) 'attempt_id': attemptId,
    });
  }

  BookmarkItemsTableCompanion copyWith({
    Value<int>? id,
    Value<int?>? folderId,
    Value<String?>? folderName,
    Value<int>? lessonId,
    Value<String?>? bookmarkType,
    Value<String?>? title,
    Value<String?>? chapterName,
    Value<String?>? slug,
    Value<bool>? isForumPost,
    Value<DateTime?>? created,
    Value<int?>? attemptId,
  }) {
    return BookmarkItemsTableCompanion(
      id: id ?? this.id,
      folderId: folderId ?? this.folderId,
      folderName: folderName ?? this.folderName,
      lessonId: lessonId ?? this.lessonId,
      bookmarkType: bookmarkType ?? this.bookmarkType,
      title: title ?? this.title,
      chapterName: chapterName ?? this.chapterName,
      slug: slug ?? this.slug,
      isForumPost: isForumPost ?? this.isForumPost,
      created: created ?? this.created,
      attemptId: attemptId ?? this.attemptId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<int>(folderId.value);
    }
    if (folderName.present) {
      map['folder_name'] = Variable<String>(folderName.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<int>(lessonId.value);
    }
    if (bookmarkType.present) {
      map['bookmark_type'] = Variable<String>(bookmarkType.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (chapterName.present) {
      map['chapter_name'] = Variable<String>(chapterName.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (isForumPost.present) {
      map['is_forum_post'] = Variable<bool>(isForumPost.value);
    }
    if (created.present) {
      map['created'] = Variable<DateTime>(created.value);
    }
    if (attemptId.present) {
      map['attempt_id'] = Variable<int>(attemptId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarkItemsTableCompanion(')
          ..write('id: $id, ')
          ..write('folderId: $folderId, ')
          ..write('folderName: $folderName, ')
          ..write('lessonId: $lessonId, ')
          ..write('bookmarkType: $bookmarkType, ')
          ..write('title: $title, ')
          ..write('chapterName: $chapterName, ')
          ..write('slug: $slug, ')
          ..write('isForumPost: $isForumPost, ')
          ..write('created: $created, ')
          ..write('attemptId: $attemptId')
          ..write(')'))
        .toString();
  }
}

class $PostCategoriesTableTable extends PostCategoriesTable
    with TableInfo<$PostCategoriesTableTable, PostCategoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PostCategoriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayOrderMeta = const VerificationMeta(
    'displayOrder',
  );
  @override
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
    'display_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isStarredMeta = const VerificationMeta(
    'isStarred',
  );
  @override
  late final GeneratedColumn<bool> isStarred = GeneratedColumn<bool>(
    'is_starred',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_starred" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    displayOrder,
    color,
    slug,
    isStarred,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'post_categories_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<PostCategoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('display_order')) {
      context.handle(
        _displayOrderMeta,
        displayOrder.isAcceptableOrUnknown(
          data['display_order']!,
          _displayOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayOrderMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('is_starred')) {
      context.handle(
        _isStarredMeta,
        isStarred.isAcceptableOrUnknown(data['is_starred']!, _isStarredMeta),
      );
    } else if (isInserting) {
      context.missing(_isStarredMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PostCategoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PostCategoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      displayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}display_order'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      isStarred: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_starred'],
      )!,
    );
  }

  @override
  $PostCategoriesTableTable createAlias(String alias) {
    return $PostCategoriesTableTable(attachedDatabase, alias);
  }
}

class PostCategoryData extends DataClass
    implements Insertable<PostCategoryData> {
  final int id;
  final String name;
  final int displayOrder;
  final String color;
  final String slug;
  final bool isStarred;
  const PostCategoryData({
    required this.id,
    required this.name,
    required this.displayOrder,
    required this.color,
    required this.slug,
    required this.isStarred,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['display_order'] = Variable<int>(displayOrder);
    map['color'] = Variable<String>(color);
    map['slug'] = Variable<String>(slug);
    map['is_starred'] = Variable<bool>(isStarred);
    return map;
  }

  PostCategoriesTableCompanion toCompanion(bool nullToAbsent) {
    return PostCategoriesTableCompanion(
      id: Value(id),
      name: Value(name),
      displayOrder: Value(displayOrder),
      color: Value(color),
      slug: Value(slug),
      isStarred: Value(isStarred),
    );
  }

  factory PostCategoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PostCategoryData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
      color: serializer.fromJson<String>(json['color']),
      slug: serializer.fromJson<String>(json['slug']),
      isStarred: serializer.fromJson<bool>(json['isStarred']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'displayOrder': serializer.toJson<int>(displayOrder),
      'color': serializer.toJson<String>(color),
      'slug': serializer.toJson<String>(slug),
      'isStarred': serializer.toJson<bool>(isStarred),
    };
  }

  PostCategoryData copyWith({
    int? id,
    String? name,
    int? displayOrder,
    String? color,
    String? slug,
    bool? isStarred,
  }) => PostCategoryData(
    id: id ?? this.id,
    name: name ?? this.name,
    displayOrder: displayOrder ?? this.displayOrder,
    color: color ?? this.color,
    slug: slug ?? this.slug,
    isStarred: isStarred ?? this.isStarred,
  );
  PostCategoryData copyWithCompanion(PostCategoriesTableCompanion data) {
    return PostCategoryData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
      color: data.color.present ? data.color.value : this.color,
      slug: data.slug.present ? data.slug.value : this.slug,
      isStarred: data.isStarred.present ? data.isStarred.value : this.isStarred,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PostCategoryData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('color: $color, ')
          ..write('slug: $slug, ')
          ..write('isStarred: $isStarred')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, displayOrder, color, slug, isStarred);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PostCategoryData &&
          other.id == this.id &&
          other.name == this.name &&
          other.displayOrder == this.displayOrder &&
          other.color == this.color &&
          other.slug == this.slug &&
          other.isStarred == this.isStarred);
}

class PostCategoriesTableCompanion extends UpdateCompanion<PostCategoryData> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> displayOrder;
  final Value<String> color;
  final Value<String> slug;
  final Value<bool> isStarred;
  const PostCategoriesTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.color = const Value.absent(),
    this.slug = const Value.absent(),
    this.isStarred = const Value.absent(),
  });
  PostCategoriesTableCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int displayOrder,
    required String color,
    required String slug,
    required bool isStarred,
  }) : name = Value(name),
       displayOrder = Value(displayOrder),
       color = Value(color),
       slug = Value(slug),
       isStarred = Value(isStarred);
  static Insertable<PostCategoryData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? displayOrder,
    Expression<String>? color,
    Expression<String>? slug,
    Expression<bool>? isStarred,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (displayOrder != null) 'display_order': displayOrder,
      if (color != null) 'color': color,
      if (slug != null) 'slug': slug,
      if (isStarred != null) 'is_starred': isStarred,
    });
  }

  PostCategoriesTableCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? displayOrder,
    Value<String>? color,
    Value<String>? slug,
    Value<bool>? isStarred,
  }) {
    return PostCategoriesTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      displayOrder: displayOrder ?? this.displayOrder,
      color: color ?? this.color,
      slug: slug ?? this.slug,
      isStarred: isStarred ?? this.isStarred,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (displayOrder.present) {
      map['display_order'] = Variable<int>(displayOrder.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (isStarred.present) {
      map['is_starred'] = Variable<bool>(isStarred.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PostCategoriesTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('color: $color, ')
          ..write('slug: $slug, ')
          ..write('isStarred: $isStarred')
          ..write(')'))
        .toString();
  }
}

class $PostsTableTable extends PostsTable
    with TableInfo<$PostsTableTable, PostData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PostsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryNameMeta = const VerificationMeta(
    'categoryName',
  );
  @override
  late final GeneratedColumn<String> categoryName = GeneratedColumn<String>(
    'category_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shortLinkMeta = const VerificationMeta(
    'shortLink',
  );
  @override
  late final GeneratedColumn<String> shortLink = GeneratedColumn<String>(
    'short_link',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentHtmlMeta = const VerificationMeta(
    'contentHtml',
  );
  @override
  late final GeneratedColumn<String> contentHtml = GeneratedColumn<String>(
    'content_html',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _coverImageMeta = const VerificationMeta(
    'coverImage',
  );
  @override
  late final GeneratedColumn<String> coverImage = GeneratedColumn<String>(
    'cover_image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _publishedDateMeta = const VerificationMeta(
    'publishedDate',
  );
  @override
  late final GeneratedColumn<String> publishedDate = GeneratedColumn<String>(
    'published_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _webUrlMeta = const VerificationMeta('webUrl');
  @override
  late final GeneratedColumn<String> webUrl = GeneratedColumn<String>(
    'web_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _allowCommentsMeta = const VerificationMeta(
    'allowComments',
  );
  @override
  late final GeneratedColumn<bool> allowComments = GeneratedColumn<bool>(
    'allow_comments',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("allow_comments" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    slug,
    title,
    categoryId,
    categoryName,
    shortLink,
    summary,
    contentHtml,
    coverImage,
    publishedDate,
    webUrl,
    allowComments,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'posts_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<PostData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('category_name')) {
      context.handle(
        _categoryNameMeta,
        categoryName.isAcceptableOrUnknown(
          data['category_name']!,
          _categoryNameMeta,
        ),
      );
    }
    if (data.containsKey('short_link')) {
      context.handle(
        _shortLinkMeta,
        shortLink.isAcceptableOrUnknown(data['short_link']!, _shortLinkMeta),
      );
    } else if (isInserting) {
      context.missing(_shortLinkMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('content_html')) {
      context.handle(
        _contentHtmlMeta,
        contentHtml.isAcceptableOrUnknown(
          data['content_html']!,
          _contentHtmlMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentHtmlMeta);
    }
    if (data.containsKey('cover_image')) {
      context.handle(
        _coverImageMeta,
        coverImage.isAcceptableOrUnknown(data['cover_image']!, _coverImageMeta),
      );
    }
    if (data.containsKey('published_date')) {
      context.handle(
        _publishedDateMeta,
        publishedDate.isAcceptableOrUnknown(
          data['published_date']!,
          _publishedDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publishedDateMeta);
    }
    if (data.containsKey('web_url')) {
      context.handle(
        _webUrlMeta,
        webUrl.isAcceptableOrUnknown(data['web_url']!, _webUrlMeta),
      );
    }
    if (data.containsKey('allow_comments')) {
      context.handle(
        _allowCommentsMeta,
        allowComments.isAcceptableOrUnknown(
          data['allow_comments']!,
          _allowCommentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_allowCommentsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PostData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PostData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      ),
      categoryName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_name'],
      ),
      shortLink: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_link'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      contentHtml: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_html'],
      )!,
      coverImage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_image'],
      ),
      publishedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}published_date'],
      )!,
      webUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}web_url'],
      ),
      allowComments: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}allow_comments'],
      )!,
    );
  }

  @override
  $PostsTableTable createAlias(String alias) {
    return $PostsTableTable(attachedDatabase, alias);
  }
}

class PostData extends DataClass implements Insertable<PostData> {
  final int id;
  final String slug;
  final String title;
  final int? categoryId;
  final String? categoryName;
  final String shortLink;
  final String summary;
  final String contentHtml;
  final String? coverImage;
  final String publishedDate;
  final String? webUrl;
  final bool allowComments;
  const PostData({
    required this.id,
    required this.slug,
    required this.title,
    this.categoryId,
    this.categoryName,
    required this.shortLink,
    required this.summary,
    required this.contentHtml,
    this.coverImage,
    required this.publishedDate,
    this.webUrl,
    required this.allowComments,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['slug'] = Variable<String>(slug);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    if (!nullToAbsent || categoryName != null) {
      map['category_name'] = Variable<String>(categoryName);
    }
    map['short_link'] = Variable<String>(shortLink);
    map['summary'] = Variable<String>(summary);
    map['content_html'] = Variable<String>(contentHtml);
    if (!nullToAbsent || coverImage != null) {
      map['cover_image'] = Variable<String>(coverImage);
    }
    map['published_date'] = Variable<String>(publishedDate);
    if (!nullToAbsent || webUrl != null) {
      map['web_url'] = Variable<String>(webUrl);
    }
    map['allow_comments'] = Variable<bool>(allowComments);
    return map;
  }

  PostsTableCompanion toCompanion(bool nullToAbsent) {
    return PostsTableCompanion(
      id: Value(id),
      slug: Value(slug),
      title: Value(title),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      categoryName: categoryName == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryName),
      shortLink: Value(shortLink),
      summary: Value(summary),
      contentHtml: Value(contentHtml),
      coverImage: coverImage == null && nullToAbsent
          ? const Value.absent()
          : Value(coverImage),
      publishedDate: Value(publishedDate),
      webUrl: webUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(webUrl),
      allowComments: Value(allowComments),
    );
  }

  factory PostData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PostData(
      id: serializer.fromJson<int>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      title: serializer.fromJson<String>(json['title']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      categoryName: serializer.fromJson<String?>(json['categoryName']),
      shortLink: serializer.fromJson<String>(json['shortLink']),
      summary: serializer.fromJson<String>(json['summary']),
      contentHtml: serializer.fromJson<String>(json['contentHtml']),
      coverImage: serializer.fromJson<String?>(json['coverImage']),
      publishedDate: serializer.fromJson<String>(json['publishedDate']),
      webUrl: serializer.fromJson<String?>(json['webUrl']),
      allowComments: serializer.fromJson<bool>(json['allowComments']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'slug': serializer.toJson<String>(slug),
      'title': serializer.toJson<String>(title),
      'categoryId': serializer.toJson<int?>(categoryId),
      'categoryName': serializer.toJson<String?>(categoryName),
      'shortLink': serializer.toJson<String>(shortLink),
      'summary': serializer.toJson<String>(summary),
      'contentHtml': serializer.toJson<String>(contentHtml),
      'coverImage': serializer.toJson<String?>(coverImage),
      'publishedDate': serializer.toJson<String>(publishedDate),
      'webUrl': serializer.toJson<String?>(webUrl),
      'allowComments': serializer.toJson<bool>(allowComments),
    };
  }

  PostData copyWith({
    int? id,
    String? slug,
    String? title,
    Value<int?> categoryId = const Value.absent(),
    Value<String?> categoryName = const Value.absent(),
    String? shortLink,
    String? summary,
    String? contentHtml,
    Value<String?> coverImage = const Value.absent(),
    String? publishedDate,
    Value<String?> webUrl = const Value.absent(),
    bool? allowComments,
  }) => PostData(
    id: id ?? this.id,
    slug: slug ?? this.slug,
    title: title ?? this.title,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    categoryName: categoryName.present ? categoryName.value : this.categoryName,
    shortLink: shortLink ?? this.shortLink,
    summary: summary ?? this.summary,
    contentHtml: contentHtml ?? this.contentHtml,
    coverImage: coverImage.present ? coverImage.value : this.coverImage,
    publishedDate: publishedDate ?? this.publishedDate,
    webUrl: webUrl.present ? webUrl.value : this.webUrl,
    allowComments: allowComments ?? this.allowComments,
  );
  PostData copyWithCompanion(PostsTableCompanion data) {
    return PostData(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      title: data.title.present ? data.title.value : this.title,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      categoryName: data.categoryName.present
          ? data.categoryName.value
          : this.categoryName,
      shortLink: data.shortLink.present ? data.shortLink.value : this.shortLink,
      summary: data.summary.present ? data.summary.value : this.summary,
      contentHtml: data.contentHtml.present
          ? data.contentHtml.value
          : this.contentHtml,
      coverImage: data.coverImage.present
          ? data.coverImage.value
          : this.coverImage,
      publishedDate: data.publishedDate.present
          ? data.publishedDate.value
          : this.publishedDate,
      webUrl: data.webUrl.present ? data.webUrl.value : this.webUrl,
      allowComments: data.allowComments.present
          ? data.allowComments.value
          : this.allowComments,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PostData(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('title: $title, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('shortLink: $shortLink, ')
          ..write('summary: $summary, ')
          ..write('contentHtml: $contentHtml, ')
          ..write('coverImage: $coverImage, ')
          ..write('publishedDate: $publishedDate, ')
          ..write('webUrl: $webUrl, ')
          ..write('allowComments: $allowComments')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    slug,
    title,
    categoryId,
    categoryName,
    shortLink,
    summary,
    contentHtml,
    coverImage,
    publishedDate,
    webUrl,
    allowComments,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PostData &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.title == this.title &&
          other.categoryId == this.categoryId &&
          other.categoryName == this.categoryName &&
          other.shortLink == this.shortLink &&
          other.summary == this.summary &&
          other.contentHtml == this.contentHtml &&
          other.coverImage == this.coverImage &&
          other.publishedDate == this.publishedDate &&
          other.webUrl == this.webUrl &&
          other.allowComments == this.allowComments);
}

class PostsTableCompanion extends UpdateCompanion<PostData> {
  final Value<int> id;
  final Value<String> slug;
  final Value<String> title;
  final Value<int?> categoryId;
  final Value<String?> categoryName;
  final Value<String> shortLink;
  final Value<String> summary;
  final Value<String> contentHtml;
  final Value<String?> coverImage;
  final Value<String> publishedDate;
  final Value<String?> webUrl;
  final Value<bool> allowComments;
  const PostsTableCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.title = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.shortLink = const Value.absent(),
    this.summary = const Value.absent(),
    this.contentHtml = const Value.absent(),
    this.coverImage = const Value.absent(),
    this.publishedDate = const Value.absent(),
    this.webUrl = const Value.absent(),
    this.allowComments = const Value.absent(),
  });
  PostsTableCompanion.insert({
    this.id = const Value.absent(),
    required String slug,
    required String title,
    this.categoryId = const Value.absent(),
    this.categoryName = const Value.absent(),
    required String shortLink,
    required String summary,
    required String contentHtml,
    this.coverImage = const Value.absent(),
    required String publishedDate,
    this.webUrl = const Value.absent(),
    required bool allowComments,
  }) : slug = Value(slug),
       title = Value(title),
       shortLink = Value(shortLink),
       summary = Value(summary),
       contentHtml = Value(contentHtml),
       publishedDate = Value(publishedDate),
       allowComments = Value(allowComments);
  static Insertable<PostData> custom({
    Expression<int>? id,
    Expression<String>? slug,
    Expression<String>? title,
    Expression<int>? categoryId,
    Expression<String>? categoryName,
    Expression<String>? shortLink,
    Expression<String>? summary,
    Expression<String>? contentHtml,
    Expression<String>? coverImage,
    Expression<String>? publishedDate,
    Expression<String>? webUrl,
    Expression<bool>? allowComments,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (title != null) 'title': title,
      if (categoryId != null) 'category_id': categoryId,
      if (categoryName != null) 'category_name': categoryName,
      if (shortLink != null) 'short_link': shortLink,
      if (summary != null) 'summary': summary,
      if (contentHtml != null) 'content_html': contentHtml,
      if (coverImage != null) 'cover_image': coverImage,
      if (publishedDate != null) 'published_date': publishedDate,
      if (webUrl != null) 'web_url': webUrl,
      if (allowComments != null) 'allow_comments': allowComments,
    });
  }

  PostsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? slug,
    Value<String>? title,
    Value<int?>? categoryId,
    Value<String?>? categoryName,
    Value<String>? shortLink,
    Value<String>? summary,
    Value<String>? contentHtml,
    Value<String?>? coverImage,
    Value<String>? publishedDate,
    Value<String?>? webUrl,
    Value<bool>? allowComments,
  }) {
    return PostsTableCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      title: title ?? this.title,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      shortLink: shortLink ?? this.shortLink,
      summary: summary ?? this.summary,
      contentHtml: contentHtml ?? this.contentHtml,
      coverImage: coverImage ?? this.coverImage,
      publishedDate: publishedDate ?? this.publishedDate,
      webUrl: webUrl ?? this.webUrl,
      allowComments: allowComments ?? this.allowComments,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (categoryName.present) {
      map['category_name'] = Variable<String>(categoryName.value);
    }
    if (shortLink.present) {
      map['short_link'] = Variable<String>(shortLink.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (contentHtml.present) {
      map['content_html'] = Variable<String>(contentHtml.value);
    }
    if (coverImage.present) {
      map['cover_image'] = Variable<String>(coverImage.value);
    }
    if (publishedDate.present) {
      map['published_date'] = Variable<String>(publishedDate.value);
    }
    if (webUrl.present) {
      map['web_url'] = Variable<String>(webUrl.value);
    }
    if (allowComments.present) {
      map['allow_comments'] = Variable<bool>(allowComments.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PostsTableCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('title: $title, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('shortLink: $shortLink, ')
          ..write('summary: $summary, ')
          ..write('contentHtml: $contentHtml, ')
          ..write('coverImage: $coverImage, ')
          ..write('publishedDate: $publishedDate, ')
          ..write('webUrl: $webUrl, ')
          ..write('allowComments: $allowComments')
          ..write(')'))
        .toString();
  }
}

class $SubjectAnalyticsTableTable extends SubjectAnalyticsTable
    with TableInfo<$SubjectAnalyticsTableTable, SubjectAnalyticsData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubjectAnalyticsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalQuestionCountMeta =
      const VerificationMeta('totalQuestionCount');
  @override
  late final GeneratedColumn<int> totalQuestionCount = GeneratedColumn<int>(
    'total_question_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctAnswerCountMeta =
      const VerificationMeta('correctAnswerCount');
  @override
  late final GeneratedColumn<int> correctAnswerCount = GeneratedColumn<int>(
    'correct_answer_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _incorrectAnswerCountMeta =
      const VerificationMeta('incorrectAnswerCount');
  @override
  late final GeneratedColumn<int> incorrectAnswerCount = GeneratedColumn<int>(
    'incorrect_answer_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unansweredCountMeta = const VerificationMeta(
    'unansweredCount',
  );
  @override
  late final GeneratedColumn<int> unansweredCount = GeneratedColumn<int>(
    'unanswered_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctPercentageMeta = const VerificationMeta(
    'correctPercentage',
  );
  @override
  late final GeneratedColumn<double> correctPercentage =
      GeneratedColumn<double>(
        'correct_percentage',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<int> parentId = GeneratedColumn<int>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isLeafMeta = const VerificationMeta('isLeaf');
  @override
  late final GeneratedColumn<bool> isLeaf = GeneratedColumn<bool>(
    'is_leaf',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_leaf" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    totalQuestionCount,
    correctAnswerCount,
    incorrectAnswerCount,
    unansweredCount,
    correctPercentage,
    parentId,
    isLeaf,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subject_analytics_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubjectAnalyticsData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('total_question_count')) {
      context.handle(
        _totalQuestionCountMeta,
        totalQuestionCount.isAcceptableOrUnknown(
          data['total_question_count']!,
          _totalQuestionCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalQuestionCountMeta);
    }
    if (data.containsKey('correct_answer_count')) {
      context.handle(
        _correctAnswerCountMeta,
        correctAnswerCount.isAcceptableOrUnknown(
          data['correct_answer_count']!,
          _correctAnswerCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctAnswerCountMeta);
    }
    if (data.containsKey('incorrect_answer_count')) {
      context.handle(
        _incorrectAnswerCountMeta,
        incorrectAnswerCount.isAcceptableOrUnknown(
          data['incorrect_answer_count']!,
          _incorrectAnswerCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_incorrectAnswerCountMeta);
    }
    if (data.containsKey('unanswered_count')) {
      context.handle(
        _unansweredCountMeta,
        unansweredCount.isAcceptableOrUnknown(
          data['unanswered_count']!,
          _unansweredCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unansweredCountMeta);
    }
    if (data.containsKey('correct_percentage')) {
      context.handle(
        _correctPercentageMeta,
        correctPercentage.isAcceptableOrUnknown(
          data['correct_percentage']!,
          _correctPercentageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctPercentageMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('is_leaf')) {
      context.handle(
        _isLeafMeta,
        isLeaf.isAcceptableOrUnknown(data['is_leaf']!, _isLeafMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SubjectAnalyticsData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubjectAnalyticsData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      totalQuestionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_question_count'],
      )!,
      correctAnswerCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_answer_count'],
      )!,
      incorrectAnswerCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}incorrect_answer_count'],
      )!,
      unansweredCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unanswered_count'],
      )!,
      correctPercentage: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}correct_percentage'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_id'],
      ),
      isLeaf: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_leaf'],
      )!,
    );
  }

  @override
  $SubjectAnalyticsTableTable createAlias(String alias) {
    return $SubjectAnalyticsTableTable(attachedDatabase, alias);
  }
}

class SubjectAnalyticsData extends DataClass
    implements Insertable<SubjectAnalyticsData> {
  final int id;
  final String name;
  final int totalQuestionCount;
  final int correctAnswerCount;
  final int incorrectAnswerCount;
  final int unansweredCount;
  final double correctPercentage;
  final int? parentId;
  final bool isLeaf;
  const SubjectAnalyticsData({
    required this.id,
    required this.name,
    required this.totalQuestionCount,
    required this.correctAnswerCount,
    required this.incorrectAnswerCount,
    required this.unansweredCount,
    required this.correctPercentage,
    this.parentId,
    required this.isLeaf,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['total_question_count'] = Variable<int>(totalQuestionCount);
    map['correct_answer_count'] = Variable<int>(correctAnswerCount);
    map['incorrect_answer_count'] = Variable<int>(incorrectAnswerCount);
    map['unanswered_count'] = Variable<int>(unansweredCount);
    map['correct_percentage'] = Variable<double>(correctPercentage);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<int>(parentId);
    }
    map['is_leaf'] = Variable<bool>(isLeaf);
    return map;
  }

  SubjectAnalyticsTableCompanion toCompanion(bool nullToAbsent) {
    return SubjectAnalyticsTableCompanion(
      id: Value(id),
      name: Value(name),
      totalQuestionCount: Value(totalQuestionCount),
      correctAnswerCount: Value(correctAnswerCount),
      incorrectAnswerCount: Value(incorrectAnswerCount),
      unansweredCount: Value(unansweredCount),
      correctPercentage: Value(correctPercentage),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      isLeaf: Value(isLeaf),
    );
  }

  factory SubjectAnalyticsData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubjectAnalyticsData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      totalQuestionCount: serializer.fromJson<int>(json['totalQuestionCount']),
      correctAnswerCount: serializer.fromJson<int>(json['correctAnswerCount']),
      incorrectAnswerCount: serializer.fromJson<int>(
        json['incorrectAnswerCount'],
      ),
      unansweredCount: serializer.fromJson<int>(json['unansweredCount']),
      correctPercentage: serializer.fromJson<double>(json['correctPercentage']),
      parentId: serializer.fromJson<int?>(json['parentId']),
      isLeaf: serializer.fromJson<bool>(json['isLeaf']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'totalQuestionCount': serializer.toJson<int>(totalQuestionCount),
      'correctAnswerCount': serializer.toJson<int>(correctAnswerCount),
      'incorrectAnswerCount': serializer.toJson<int>(incorrectAnswerCount),
      'unansweredCount': serializer.toJson<int>(unansweredCount),
      'correctPercentage': serializer.toJson<double>(correctPercentage),
      'parentId': serializer.toJson<int?>(parentId),
      'isLeaf': serializer.toJson<bool>(isLeaf),
    };
  }

  SubjectAnalyticsData copyWith({
    int? id,
    String? name,
    int? totalQuestionCount,
    int? correctAnswerCount,
    int? incorrectAnswerCount,
    int? unansweredCount,
    double? correctPercentage,
    Value<int?> parentId = const Value.absent(),
    bool? isLeaf,
  }) => SubjectAnalyticsData(
    id: id ?? this.id,
    name: name ?? this.name,
    totalQuestionCount: totalQuestionCount ?? this.totalQuestionCount,
    correctAnswerCount: correctAnswerCount ?? this.correctAnswerCount,
    incorrectAnswerCount: incorrectAnswerCount ?? this.incorrectAnswerCount,
    unansweredCount: unansweredCount ?? this.unansweredCount,
    correctPercentage: correctPercentage ?? this.correctPercentage,
    parentId: parentId.present ? parentId.value : this.parentId,
    isLeaf: isLeaf ?? this.isLeaf,
  );
  SubjectAnalyticsData copyWithCompanion(SubjectAnalyticsTableCompanion data) {
    return SubjectAnalyticsData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      totalQuestionCount: data.totalQuestionCount.present
          ? data.totalQuestionCount.value
          : this.totalQuestionCount,
      correctAnswerCount: data.correctAnswerCount.present
          ? data.correctAnswerCount.value
          : this.correctAnswerCount,
      incorrectAnswerCount: data.incorrectAnswerCount.present
          ? data.incorrectAnswerCount.value
          : this.incorrectAnswerCount,
      unansweredCount: data.unansweredCount.present
          ? data.unansweredCount.value
          : this.unansweredCount,
      correctPercentage: data.correctPercentage.present
          ? data.correctPercentage.value
          : this.correctPercentage,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      isLeaf: data.isLeaf.present ? data.isLeaf.value : this.isLeaf,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubjectAnalyticsData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('totalQuestionCount: $totalQuestionCount, ')
          ..write('correctAnswerCount: $correctAnswerCount, ')
          ..write('incorrectAnswerCount: $incorrectAnswerCount, ')
          ..write('unansweredCount: $unansweredCount, ')
          ..write('correctPercentage: $correctPercentage, ')
          ..write('parentId: $parentId, ')
          ..write('isLeaf: $isLeaf')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    totalQuestionCount,
    correctAnswerCount,
    incorrectAnswerCount,
    unansweredCount,
    correctPercentage,
    parentId,
    isLeaf,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubjectAnalyticsData &&
          other.id == this.id &&
          other.name == this.name &&
          other.totalQuestionCount == this.totalQuestionCount &&
          other.correctAnswerCount == this.correctAnswerCount &&
          other.incorrectAnswerCount == this.incorrectAnswerCount &&
          other.unansweredCount == this.unansweredCount &&
          other.correctPercentage == this.correctPercentage &&
          other.parentId == this.parentId &&
          other.isLeaf == this.isLeaf);
}

class SubjectAnalyticsTableCompanion
    extends UpdateCompanion<SubjectAnalyticsData> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> totalQuestionCount;
  final Value<int> correctAnswerCount;
  final Value<int> incorrectAnswerCount;
  final Value<int> unansweredCount;
  final Value<double> correctPercentage;
  final Value<int?> parentId;
  final Value<bool> isLeaf;
  const SubjectAnalyticsTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.totalQuestionCount = const Value.absent(),
    this.correctAnswerCount = const Value.absent(),
    this.incorrectAnswerCount = const Value.absent(),
    this.unansweredCount = const Value.absent(),
    this.correctPercentage = const Value.absent(),
    this.parentId = const Value.absent(),
    this.isLeaf = const Value.absent(),
  });
  SubjectAnalyticsTableCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int totalQuestionCount,
    required int correctAnswerCount,
    required int incorrectAnswerCount,
    required int unansweredCount,
    required double correctPercentage,
    this.parentId = const Value.absent(),
    this.isLeaf = const Value.absent(),
  }) : name = Value(name),
       totalQuestionCount = Value(totalQuestionCount),
       correctAnswerCount = Value(correctAnswerCount),
       incorrectAnswerCount = Value(incorrectAnswerCount),
       unansweredCount = Value(unansweredCount),
       correctPercentage = Value(correctPercentage);
  static Insertable<SubjectAnalyticsData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? totalQuestionCount,
    Expression<int>? correctAnswerCount,
    Expression<int>? incorrectAnswerCount,
    Expression<int>? unansweredCount,
    Expression<double>? correctPercentage,
    Expression<int>? parentId,
    Expression<bool>? isLeaf,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (totalQuestionCount != null)
        'total_question_count': totalQuestionCount,
      if (correctAnswerCount != null)
        'correct_answer_count': correctAnswerCount,
      if (incorrectAnswerCount != null)
        'incorrect_answer_count': incorrectAnswerCount,
      if (unansweredCount != null) 'unanswered_count': unansweredCount,
      if (correctPercentage != null) 'correct_percentage': correctPercentage,
      if (parentId != null) 'parent_id': parentId,
      if (isLeaf != null) 'is_leaf': isLeaf,
    });
  }

  SubjectAnalyticsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? totalQuestionCount,
    Value<int>? correctAnswerCount,
    Value<int>? incorrectAnswerCount,
    Value<int>? unansweredCount,
    Value<double>? correctPercentage,
    Value<int?>? parentId,
    Value<bool>? isLeaf,
  }) {
    return SubjectAnalyticsTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      totalQuestionCount: totalQuestionCount ?? this.totalQuestionCount,
      correctAnswerCount: correctAnswerCount ?? this.correctAnswerCount,
      incorrectAnswerCount: incorrectAnswerCount ?? this.incorrectAnswerCount,
      unansweredCount: unansweredCount ?? this.unansweredCount,
      correctPercentage: correctPercentage ?? this.correctPercentage,
      parentId: parentId ?? this.parentId,
      isLeaf: isLeaf ?? this.isLeaf,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (totalQuestionCount.present) {
      map['total_question_count'] = Variable<int>(totalQuestionCount.value);
    }
    if (correctAnswerCount.present) {
      map['correct_answer_count'] = Variable<int>(correctAnswerCount.value);
    }
    if (incorrectAnswerCount.present) {
      map['incorrect_answer_count'] = Variable<int>(incorrectAnswerCount.value);
    }
    if (unansweredCount.present) {
      map['unanswered_count'] = Variable<int>(unansweredCount.value);
    }
    if (correctPercentage.present) {
      map['correct_percentage'] = Variable<double>(correctPercentage.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<int>(parentId.value);
    }
    if (isLeaf.present) {
      map['is_leaf'] = Variable<bool>(isLeaf.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubjectAnalyticsTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('totalQuestionCount: $totalQuestionCount, ')
          ..write('correctAnswerCount: $correctAnswerCount, ')
          ..write('incorrectAnswerCount: $incorrectAnswerCount, ')
          ..write('unansweredCount: $unansweredCount, ')
          ..write('correctPercentage: $correctPercentage, ')
          ..write('parentId: $parentId, ')
          ..write('isLeaf: $isLeaf')
          ..write(')'))
        .toString();
  }
}

class $OfflineExamDownloadsTableTable extends OfflineExamDownloadsTable
    with
        TableInfo<
          $OfflineExamDownloadsTableTable,
          OfflineExamDownloadsTableData
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflineExamDownloadsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _contentIdMeta = const VerificationMeta(
    'contentId',
  );
  @override
  late final GeneratedColumn<String> contentId = GeneratedColumn<String>(
    'content_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _examIdMeta = const VerificationMeta('examId');
  @override
  late final GeneratedColumn<String> examId = GeneratedColumn<String>(
    'exam_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMeta = const VerificationMeta(
    'duration',
  );
  @override
  late final GeneratedColumn<String> duration = GeneratedColumn<String>(
    'duration',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionCountMeta = const VerificationMeta(
    'questionCount',
  );
  @override
  late final GeneratedColumn<int> questionCount = GeneratedColumn<int>(
    'question_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _markPerQuestionMeta = const VerificationMeta(
    'markPerQuestion',
  );
  @override
  late final GeneratedColumn<String> markPerQuestion = GeneratedColumn<String>(
    'mark_per_question',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enableExplicitSkipOptionMeta =
      const VerificationMeta('enableExplicitSkipOption');
  @override
  late final GeneratedColumn<bool> enableExplicitSkipOption =
      GeneratedColumn<bool>(
        'enable_explicit_skip_option',
        aliasedName,
        true,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("enable_explicit_skip_option" IN (0, 1))',
        ),
      );
  static const VerificationMeta _questionsJsonMeta = const VerificationMeta(
    'questionsJson',
  );
  @override
  late final GeneratedColumn<String> questionsJson = GeneratedColumn<String>(
    'questions_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _downloadedAtMeta = const VerificationMeta(
    'downloadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> downloadedAt = GeneratedColumn<DateTime>(
    'downloaded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('DOWNLOADED'),
  );
  static const VerificationMeta _elapsedSecondsMeta = const VerificationMeta(
    'elapsedSeconds',
  );
  @override
  late final GeneratedColumn<int> elapsedSeconds = GeneratedColumn<int>(
    'elapsed_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    contentId,
    examId,
    title,
    duration,
    questionCount,
    markPerQuestion,
    enableExplicitSkipOption,
    questionsJson,
    downloadedAt,
    startedAt,
    completedAt,
    status,
    elapsedSeconds,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_exam_downloads_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<OfflineExamDownloadsTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('content_id')) {
      context.handle(
        _contentIdMeta,
        contentId.isAcceptableOrUnknown(data['content_id']!, _contentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_contentIdMeta);
    }
    if (data.containsKey('exam_id')) {
      context.handle(
        _examIdMeta,
        examId.isAcceptableOrUnknown(data['exam_id']!, _examIdMeta),
      );
    } else if (isInserting) {
      context.missing(_examIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('duration')) {
      context.handle(
        _durationMeta,
        duration.isAcceptableOrUnknown(data['duration']!, _durationMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMeta);
    }
    if (data.containsKey('question_count')) {
      context.handle(
        _questionCountMeta,
        questionCount.isAcceptableOrUnknown(
          data['question_count']!,
          _questionCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionCountMeta);
    }
    if (data.containsKey('mark_per_question')) {
      context.handle(
        _markPerQuestionMeta,
        markPerQuestion.isAcceptableOrUnknown(
          data['mark_per_question']!,
          _markPerQuestionMeta,
        ),
      );
    }
    if (data.containsKey('enable_explicit_skip_option')) {
      context.handle(
        _enableExplicitSkipOptionMeta,
        enableExplicitSkipOption.isAcceptableOrUnknown(
          data['enable_explicit_skip_option']!,
          _enableExplicitSkipOptionMeta,
        ),
      );
    }
    if (data.containsKey('questions_json')) {
      context.handle(
        _questionsJsonMeta,
        questionsJson.isAcceptableOrUnknown(
          data['questions_json']!,
          _questionsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_questionsJsonMeta);
    }
    if (data.containsKey('downloaded_at')) {
      context.handle(
        _downloadedAtMeta,
        downloadedAt.isAcceptableOrUnknown(
          data['downloaded_at']!,
          _downloadedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_downloadedAtMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('elapsed_seconds')) {
      context.handle(
        _elapsedSecondsMeta,
        elapsedSeconds.isAcceptableOrUnknown(
          data['elapsed_seconds']!,
          _elapsedSecondsMeta,
        ),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OfflineExamDownloadsTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OfflineExamDownloadsTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      contentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_id'],
      )!,
      examId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exam_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      duration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}duration'],
      )!,
      questionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}question_count'],
      )!,
      markPerQuestion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mark_per_question'],
      ),
      enableExplicitSkipOption: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enable_explicit_skip_option'],
      ),
      questionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}questions_json'],
      )!,
      downloadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}downloaded_at'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      elapsedSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_seconds'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      ),
    );
  }

  @override
  $OfflineExamDownloadsTableTable createAlias(String alias) {
    return $OfflineExamDownloadsTableTable(attachedDatabase, alias);
  }
}

class OfflineExamDownloadsTableData extends DataClass
    implements Insertable<OfflineExamDownloadsTableData> {
  final int id;
  final String contentId;
  final String examId;
  final String title;
  final String duration;
  final int questionCount;
  final String? markPerQuestion;
  final bool? enableExplicitSkipOption;
  final String questionsJson;
  final DateTime downloadedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String status;
  final int elapsedSeconds;
  final DateTime? syncedAt;
  const OfflineExamDownloadsTableData({
    required this.id,
    required this.contentId,
    required this.examId,
    required this.title,
    required this.duration,
    required this.questionCount,
    this.markPerQuestion,
    this.enableExplicitSkipOption,
    required this.questionsJson,
    required this.downloadedAt,
    this.startedAt,
    this.completedAt,
    required this.status,
    required this.elapsedSeconds,
    this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['content_id'] = Variable<String>(contentId);
    map['exam_id'] = Variable<String>(examId);
    map['title'] = Variable<String>(title);
    map['duration'] = Variable<String>(duration);
    map['question_count'] = Variable<int>(questionCount);
    if (!nullToAbsent || markPerQuestion != null) {
      map['mark_per_question'] = Variable<String>(markPerQuestion);
    }
    if (!nullToAbsent || enableExplicitSkipOption != null) {
      map['enable_explicit_skip_option'] = Variable<bool>(
        enableExplicitSkipOption,
      );
    }
    map['questions_json'] = Variable<String>(questionsJson);
    map['downloaded_at'] = Variable<DateTime>(downloadedAt);
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<DateTime>(startedAt);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['status'] = Variable<String>(status);
    map['elapsed_seconds'] = Variable<int>(elapsedSeconds);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<DateTime>(syncedAt);
    }
    return map;
  }

  OfflineExamDownloadsTableCompanion toCompanion(bool nullToAbsent) {
    return OfflineExamDownloadsTableCompanion(
      id: Value(id),
      contentId: Value(contentId),
      examId: Value(examId),
      title: Value(title),
      duration: Value(duration),
      questionCount: Value(questionCount),
      markPerQuestion: markPerQuestion == null && nullToAbsent
          ? const Value.absent()
          : Value(markPerQuestion),
      enableExplicitSkipOption: enableExplicitSkipOption == null && nullToAbsent
          ? const Value.absent()
          : Value(enableExplicitSkipOption),
      questionsJson: Value(questionsJson),
      downloadedAt: Value(downloadedAt),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      status: Value(status),
      elapsedSeconds: Value(elapsedSeconds),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory OfflineExamDownloadsTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OfflineExamDownloadsTableData(
      id: serializer.fromJson<int>(json['id']),
      contentId: serializer.fromJson<String>(json['contentId']),
      examId: serializer.fromJson<String>(json['examId']),
      title: serializer.fromJson<String>(json['title']),
      duration: serializer.fromJson<String>(json['duration']),
      questionCount: serializer.fromJson<int>(json['questionCount']),
      markPerQuestion: serializer.fromJson<String?>(json['markPerQuestion']),
      enableExplicitSkipOption: serializer.fromJson<bool?>(
        json['enableExplicitSkipOption'],
      ),
      questionsJson: serializer.fromJson<String>(json['questionsJson']),
      downloadedAt: serializer.fromJson<DateTime>(json['downloadedAt']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      status: serializer.fromJson<String>(json['status']),
      elapsedSeconds: serializer.fromJson<int>(json['elapsedSeconds']),
      syncedAt: serializer.fromJson<DateTime?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'contentId': serializer.toJson<String>(contentId),
      'examId': serializer.toJson<String>(examId),
      'title': serializer.toJson<String>(title),
      'duration': serializer.toJson<String>(duration),
      'questionCount': serializer.toJson<int>(questionCount),
      'markPerQuestion': serializer.toJson<String?>(markPerQuestion),
      'enableExplicitSkipOption': serializer.toJson<bool?>(
        enableExplicitSkipOption,
      ),
      'questionsJson': serializer.toJson<String>(questionsJson),
      'downloadedAt': serializer.toJson<DateTime>(downloadedAt),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'status': serializer.toJson<String>(status),
      'elapsedSeconds': serializer.toJson<int>(elapsedSeconds),
      'syncedAt': serializer.toJson<DateTime?>(syncedAt),
    };
  }

  OfflineExamDownloadsTableData copyWith({
    int? id,
    String? contentId,
    String? examId,
    String? title,
    String? duration,
    int? questionCount,
    Value<String?> markPerQuestion = const Value.absent(),
    Value<bool?> enableExplicitSkipOption = const Value.absent(),
    String? questionsJson,
    DateTime? downloadedAt,
    Value<DateTime?> startedAt = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
    String? status,
    int? elapsedSeconds,
    Value<DateTime?> syncedAt = const Value.absent(),
  }) => OfflineExamDownloadsTableData(
    id: id ?? this.id,
    contentId: contentId ?? this.contentId,
    examId: examId ?? this.examId,
    title: title ?? this.title,
    duration: duration ?? this.duration,
    questionCount: questionCount ?? this.questionCount,
    markPerQuestion: markPerQuestion.present
        ? markPerQuestion.value
        : this.markPerQuestion,
    enableExplicitSkipOption: enableExplicitSkipOption.present
        ? enableExplicitSkipOption.value
        : this.enableExplicitSkipOption,
    questionsJson: questionsJson ?? this.questionsJson,
    downloadedAt: downloadedAt ?? this.downloadedAt,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    status: status ?? this.status,
    elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
  );
  OfflineExamDownloadsTableData copyWithCompanion(
    OfflineExamDownloadsTableCompanion data,
  ) {
    return OfflineExamDownloadsTableData(
      id: data.id.present ? data.id.value : this.id,
      contentId: data.contentId.present ? data.contentId.value : this.contentId,
      examId: data.examId.present ? data.examId.value : this.examId,
      title: data.title.present ? data.title.value : this.title,
      duration: data.duration.present ? data.duration.value : this.duration,
      questionCount: data.questionCount.present
          ? data.questionCount.value
          : this.questionCount,
      markPerQuestion: data.markPerQuestion.present
          ? data.markPerQuestion.value
          : this.markPerQuestion,
      enableExplicitSkipOption: data.enableExplicitSkipOption.present
          ? data.enableExplicitSkipOption.value
          : this.enableExplicitSkipOption,
      questionsJson: data.questionsJson.present
          ? data.questionsJson.value
          : this.questionsJson,
      downloadedAt: data.downloadedAt.present
          ? data.downloadedAt.value
          : this.downloadedAt,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      status: data.status.present ? data.status.value : this.status,
      elapsedSeconds: data.elapsedSeconds.present
          ? data.elapsedSeconds.value
          : this.elapsedSeconds,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OfflineExamDownloadsTableData(')
          ..write('id: $id, ')
          ..write('contentId: $contentId, ')
          ..write('examId: $examId, ')
          ..write('title: $title, ')
          ..write('duration: $duration, ')
          ..write('questionCount: $questionCount, ')
          ..write('markPerQuestion: $markPerQuestion, ')
          ..write('enableExplicitSkipOption: $enableExplicitSkipOption, ')
          ..write('questionsJson: $questionsJson, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('status: $status, ')
          ..write('elapsedSeconds: $elapsedSeconds, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    contentId,
    examId,
    title,
    duration,
    questionCount,
    markPerQuestion,
    enableExplicitSkipOption,
    questionsJson,
    downloadedAt,
    startedAt,
    completedAt,
    status,
    elapsedSeconds,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OfflineExamDownloadsTableData &&
          other.id == this.id &&
          other.contentId == this.contentId &&
          other.examId == this.examId &&
          other.title == this.title &&
          other.duration == this.duration &&
          other.questionCount == this.questionCount &&
          other.markPerQuestion == this.markPerQuestion &&
          other.enableExplicitSkipOption == this.enableExplicitSkipOption &&
          other.questionsJson == this.questionsJson &&
          other.downloadedAt == this.downloadedAt &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.status == this.status &&
          other.elapsedSeconds == this.elapsedSeconds &&
          other.syncedAt == this.syncedAt);
}

class OfflineExamDownloadsTableCompanion
    extends UpdateCompanion<OfflineExamDownloadsTableData> {
  final Value<int> id;
  final Value<String> contentId;
  final Value<String> examId;
  final Value<String> title;
  final Value<String> duration;
  final Value<int> questionCount;
  final Value<String?> markPerQuestion;
  final Value<bool?> enableExplicitSkipOption;
  final Value<String> questionsJson;
  final Value<DateTime> downloadedAt;
  final Value<DateTime?> startedAt;
  final Value<DateTime?> completedAt;
  final Value<String> status;
  final Value<int> elapsedSeconds;
  final Value<DateTime?> syncedAt;
  const OfflineExamDownloadsTableCompanion({
    this.id = const Value.absent(),
    this.contentId = const Value.absent(),
    this.examId = const Value.absent(),
    this.title = const Value.absent(),
    this.duration = const Value.absent(),
    this.questionCount = const Value.absent(),
    this.markPerQuestion = const Value.absent(),
    this.enableExplicitSkipOption = const Value.absent(),
    this.questionsJson = const Value.absent(),
    this.downloadedAt = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.elapsedSeconds = const Value.absent(),
    this.syncedAt = const Value.absent(),
  });
  OfflineExamDownloadsTableCompanion.insert({
    this.id = const Value.absent(),
    required String contentId,
    required String examId,
    required String title,
    required String duration,
    required int questionCount,
    this.markPerQuestion = const Value.absent(),
    this.enableExplicitSkipOption = const Value.absent(),
    required String questionsJson,
    required DateTime downloadedAt,
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.elapsedSeconds = const Value.absent(),
    this.syncedAt = const Value.absent(),
  }) : contentId = Value(contentId),
       examId = Value(examId),
       title = Value(title),
       duration = Value(duration),
       questionCount = Value(questionCount),
       questionsJson = Value(questionsJson),
       downloadedAt = Value(downloadedAt);
  static Insertable<OfflineExamDownloadsTableData> custom({
    Expression<int>? id,
    Expression<String>? contentId,
    Expression<String>? examId,
    Expression<String>? title,
    Expression<String>? duration,
    Expression<int>? questionCount,
    Expression<String>? markPerQuestion,
    Expression<bool>? enableExplicitSkipOption,
    Expression<String>? questionsJson,
    Expression<DateTime>? downloadedAt,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<String>? status,
    Expression<int>? elapsedSeconds,
    Expression<DateTime>? syncedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contentId != null) 'content_id': contentId,
      if (examId != null) 'exam_id': examId,
      if (title != null) 'title': title,
      if (duration != null) 'duration': duration,
      if (questionCount != null) 'question_count': questionCount,
      if (markPerQuestion != null) 'mark_per_question': markPerQuestion,
      if (enableExplicitSkipOption != null)
        'enable_explicit_skip_option': enableExplicitSkipOption,
      if (questionsJson != null) 'questions_json': questionsJson,
      if (downloadedAt != null) 'downloaded_at': downloadedAt,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (status != null) 'status': status,
      if (elapsedSeconds != null) 'elapsed_seconds': elapsedSeconds,
      if (syncedAt != null) 'synced_at': syncedAt,
    });
  }

  OfflineExamDownloadsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? contentId,
    Value<String>? examId,
    Value<String>? title,
    Value<String>? duration,
    Value<int>? questionCount,
    Value<String?>? markPerQuestion,
    Value<bool?>? enableExplicitSkipOption,
    Value<String>? questionsJson,
    Value<DateTime>? downloadedAt,
    Value<DateTime?>? startedAt,
    Value<DateTime?>? completedAt,
    Value<String>? status,
    Value<int>? elapsedSeconds,
    Value<DateTime?>? syncedAt,
  }) {
    return OfflineExamDownloadsTableCompanion(
      id: id ?? this.id,
      contentId: contentId ?? this.contentId,
      examId: examId ?? this.examId,
      title: title ?? this.title,
      duration: duration ?? this.duration,
      questionCount: questionCount ?? this.questionCount,
      markPerQuestion: markPerQuestion ?? this.markPerQuestion,
      enableExplicitSkipOption:
          enableExplicitSkipOption ?? this.enableExplicitSkipOption,
      questionsJson: questionsJson ?? this.questionsJson,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      status: status ?? this.status,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (contentId.present) {
      map['content_id'] = Variable<String>(contentId.value);
    }
    if (examId.present) {
      map['exam_id'] = Variable<String>(examId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (duration.present) {
      map['duration'] = Variable<String>(duration.value);
    }
    if (questionCount.present) {
      map['question_count'] = Variable<int>(questionCount.value);
    }
    if (markPerQuestion.present) {
      map['mark_per_question'] = Variable<String>(markPerQuestion.value);
    }
    if (enableExplicitSkipOption.present) {
      map['enable_explicit_skip_option'] = Variable<bool>(
        enableExplicitSkipOption.value,
      );
    }
    if (questionsJson.present) {
      map['questions_json'] = Variable<String>(questionsJson.value);
    }
    if (downloadedAt.present) {
      map['downloaded_at'] = Variable<DateTime>(downloadedAt.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (elapsedSeconds.present) {
      map['elapsed_seconds'] = Variable<int>(elapsedSeconds.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OfflineExamDownloadsTableCompanion(')
          ..write('id: $id, ')
          ..write('contentId: $contentId, ')
          ..write('examId: $examId, ')
          ..write('title: $title, ')
          ..write('duration: $duration, ')
          ..write('questionCount: $questionCount, ')
          ..write('markPerQuestion: $markPerQuestion, ')
          ..write('enableExplicitSkipOption: $enableExplicitSkipOption, ')
          ..write('questionsJson: $questionsJson, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('status: $status, ')
          ..write('elapsedSeconds: $elapsedSeconds, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }
}

class $OfflineExamAnswersTableTable extends OfflineExamAnswersTable
    with TableInfo<$OfflineExamAnswersTableTable, OfflineExamAnswersTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OfflineExamAnswersTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _downloadIdMeta = const VerificationMeta(
    'downloadId',
  );
  @override
  late final GeneratedColumn<int> downloadId = GeneratedColumn<int>(
    'download_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES offline_exam_downloads_table (id)',
    ),
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedChoicesMeta = const VerificationMeta(
    'selectedChoices',
  );
  @override
  late final GeneratedColumn<String> selectedChoices = GeneratedColumn<String>(
    'selected_choices',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shortAnswerMeta = const VerificationMeta(
    'shortAnswer',
  );
  @override
  late final GeneratedColumn<String> shortAnswer = GeneratedColumn<String>(
    'short_answer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reviewMeta = const VerificationMeta('review');
  @override
  late final GeneratedColumn<bool> review = GeneratedColumn<bool>(
    'review',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("review" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _explicitlySkippedMeta = const VerificationMeta(
    'explicitlySkipped',
  );
  @override
  late final GeneratedColumn<bool> explicitlySkipped = GeneratedColumn<bool>(
    'explicitly_skipped',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("explicitly_skipped" IN (0, 1))',
    ),
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unSyncedFilesMeta = const VerificationMeta(
    'unSyncedFiles',
  );
  @override
  late final GeneratedColumn<String> unSyncedFiles = GeneratedColumn<String>(
    'un_synced_files',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    downloadId,
    questionId,
    selectedChoices,
    shortAnswer,
    review,
    explicitlySkipped,
    savedAt,
    unSyncedFiles,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offline_exam_answers_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<OfflineExamAnswersTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('download_id')) {
      context.handle(
        _downloadIdMeta,
        downloadId.isAcceptableOrUnknown(data['download_id']!, _downloadIdMeta),
      );
    } else if (isInserting) {
      context.missing(_downloadIdMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('selected_choices')) {
      context.handle(
        _selectedChoicesMeta,
        selectedChoices.isAcceptableOrUnknown(
          data['selected_choices']!,
          _selectedChoicesMeta,
        ),
      );
    }
    if (data.containsKey('short_answer')) {
      context.handle(
        _shortAnswerMeta,
        shortAnswer.isAcceptableOrUnknown(
          data['short_answer']!,
          _shortAnswerMeta,
        ),
      );
    }
    if (data.containsKey('review')) {
      context.handle(
        _reviewMeta,
        review.isAcceptableOrUnknown(data['review']!, _reviewMeta),
      );
    }
    if (data.containsKey('explicitly_skipped')) {
      context.handle(
        _explicitlySkippedMeta,
        explicitlySkipped.isAcceptableOrUnknown(
          data['explicitly_skipped']!,
          _explicitlySkippedMeta,
        ),
      );
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    if (data.containsKey('un_synced_files')) {
      context.handle(
        _unSyncedFilesMeta,
        unSyncedFiles.isAcceptableOrUnknown(
          data['un_synced_files']!,
          _unSyncedFilesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {downloadId, questionId},
  ];
  @override
  OfflineExamAnswersTableData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OfflineExamAnswersTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      downloadId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}download_id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      selectedChoices: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_choices'],
      ),
      shortAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}short_answer'],
      ),
      review: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}review'],
      )!,
      explicitlySkipped: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}explicitly_skipped'],
      ),
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
      unSyncedFiles: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}un_synced_files'],
      ),
    );
  }

  @override
  $OfflineExamAnswersTableTable createAlias(String alias) {
    return $OfflineExamAnswersTableTable(attachedDatabase, alias);
  }
}

class OfflineExamAnswersTableData extends DataClass
    implements Insertable<OfflineExamAnswersTableData> {
  final int id;
  final int downloadId;
  final String questionId;
  final String? selectedChoices;
  final String? shortAnswer;
  final bool review;
  final bool? explicitlySkipped;
  final DateTime savedAt;
  final String? unSyncedFiles;
  const OfflineExamAnswersTableData({
    required this.id,
    required this.downloadId,
    required this.questionId,
    this.selectedChoices,
    this.shortAnswer,
    required this.review,
    this.explicitlySkipped,
    required this.savedAt,
    this.unSyncedFiles,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['download_id'] = Variable<int>(downloadId);
    map['question_id'] = Variable<String>(questionId);
    if (!nullToAbsent || selectedChoices != null) {
      map['selected_choices'] = Variable<String>(selectedChoices);
    }
    if (!nullToAbsent || shortAnswer != null) {
      map['short_answer'] = Variable<String>(shortAnswer);
    }
    map['review'] = Variable<bool>(review);
    if (!nullToAbsent || explicitlySkipped != null) {
      map['explicitly_skipped'] = Variable<bool>(explicitlySkipped);
    }
    map['saved_at'] = Variable<DateTime>(savedAt);
    if (!nullToAbsent || unSyncedFiles != null) {
      map['un_synced_files'] = Variable<String>(unSyncedFiles);
    }
    return map;
  }

  OfflineExamAnswersTableCompanion toCompanion(bool nullToAbsent) {
    return OfflineExamAnswersTableCompanion(
      id: Value(id),
      downloadId: Value(downloadId),
      questionId: Value(questionId),
      selectedChoices: selectedChoices == null && nullToAbsent
          ? const Value.absent()
          : Value(selectedChoices),
      shortAnswer: shortAnswer == null && nullToAbsent
          ? const Value.absent()
          : Value(shortAnswer),
      review: Value(review),
      explicitlySkipped: explicitlySkipped == null && nullToAbsent
          ? const Value.absent()
          : Value(explicitlySkipped),
      savedAt: Value(savedAt),
      unSyncedFiles: unSyncedFiles == null && nullToAbsent
          ? const Value.absent()
          : Value(unSyncedFiles),
    );
  }

  factory OfflineExamAnswersTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OfflineExamAnswersTableData(
      id: serializer.fromJson<int>(json['id']),
      downloadId: serializer.fromJson<int>(json['downloadId']),
      questionId: serializer.fromJson<String>(json['questionId']),
      selectedChoices: serializer.fromJson<String?>(json['selectedChoices']),
      shortAnswer: serializer.fromJson<String?>(json['shortAnswer']),
      review: serializer.fromJson<bool>(json['review']),
      explicitlySkipped: serializer.fromJson<bool?>(json['explicitlySkipped']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
      unSyncedFiles: serializer.fromJson<String?>(json['unSyncedFiles']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'downloadId': serializer.toJson<int>(downloadId),
      'questionId': serializer.toJson<String>(questionId),
      'selectedChoices': serializer.toJson<String?>(selectedChoices),
      'shortAnswer': serializer.toJson<String?>(shortAnswer),
      'review': serializer.toJson<bool>(review),
      'explicitlySkipped': serializer.toJson<bool?>(explicitlySkipped),
      'savedAt': serializer.toJson<DateTime>(savedAt),
      'unSyncedFiles': serializer.toJson<String?>(unSyncedFiles),
    };
  }

  OfflineExamAnswersTableData copyWith({
    int? id,
    int? downloadId,
    String? questionId,
    Value<String?> selectedChoices = const Value.absent(),
    Value<String?> shortAnswer = const Value.absent(),
    bool? review,
    Value<bool?> explicitlySkipped = const Value.absent(),
    DateTime? savedAt,
    Value<String?> unSyncedFiles = const Value.absent(),
  }) => OfflineExamAnswersTableData(
    id: id ?? this.id,
    downloadId: downloadId ?? this.downloadId,
    questionId: questionId ?? this.questionId,
    selectedChoices: selectedChoices.present
        ? selectedChoices.value
        : this.selectedChoices,
    shortAnswer: shortAnswer.present ? shortAnswer.value : this.shortAnswer,
    review: review ?? this.review,
    explicitlySkipped: explicitlySkipped.present
        ? explicitlySkipped.value
        : this.explicitlySkipped,
    savedAt: savedAt ?? this.savedAt,
    unSyncedFiles: unSyncedFiles.present
        ? unSyncedFiles.value
        : this.unSyncedFiles,
  );
  OfflineExamAnswersTableData copyWithCompanion(
    OfflineExamAnswersTableCompanion data,
  ) {
    return OfflineExamAnswersTableData(
      id: data.id.present ? data.id.value : this.id,
      downloadId: data.downloadId.present
          ? data.downloadId.value
          : this.downloadId,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      selectedChoices: data.selectedChoices.present
          ? data.selectedChoices.value
          : this.selectedChoices,
      shortAnswer: data.shortAnswer.present
          ? data.shortAnswer.value
          : this.shortAnswer,
      review: data.review.present ? data.review.value : this.review,
      explicitlySkipped: data.explicitlySkipped.present
          ? data.explicitlySkipped.value
          : this.explicitlySkipped,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
      unSyncedFiles: data.unSyncedFiles.present
          ? data.unSyncedFiles.value
          : this.unSyncedFiles,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OfflineExamAnswersTableData(')
          ..write('id: $id, ')
          ..write('downloadId: $downloadId, ')
          ..write('questionId: $questionId, ')
          ..write('selectedChoices: $selectedChoices, ')
          ..write('shortAnswer: $shortAnswer, ')
          ..write('review: $review, ')
          ..write('explicitlySkipped: $explicitlySkipped, ')
          ..write('savedAt: $savedAt, ')
          ..write('unSyncedFiles: $unSyncedFiles')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    downloadId,
    questionId,
    selectedChoices,
    shortAnswer,
    review,
    explicitlySkipped,
    savedAt,
    unSyncedFiles,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OfflineExamAnswersTableData &&
          other.id == this.id &&
          other.downloadId == this.downloadId &&
          other.questionId == this.questionId &&
          other.selectedChoices == this.selectedChoices &&
          other.shortAnswer == this.shortAnswer &&
          other.review == this.review &&
          other.explicitlySkipped == this.explicitlySkipped &&
          other.savedAt == this.savedAt &&
          other.unSyncedFiles == this.unSyncedFiles);
}

class OfflineExamAnswersTableCompanion
    extends UpdateCompanion<OfflineExamAnswersTableData> {
  final Value<int> id;
  final Value<int> downloadId;
  final Value<String> questionId;
  final Value<String?> selectedChoices;
  final Value<String?> shortAnswer;
  final Value<bool> review;
  final Value<bool?> explicitlySkipped;
  final Value<DateTime> savedAt;
  final Value<String?> unSyncedFiles;
  const OfflineExamAnswersTableCompanion({
    this.id = const Value.absent(),
    this.downloadId = const Value.absent(),
    this.questionId = const Value.absent(),
    this.selectedChoices = const Value.absent(),
    this.shortAnswer = const Value.absent(),
    this.review = const Value.absent(),
    this.explicitlySkipped = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.unSyncedFiles = const Value.absent(),
  });
  OfflineExamAnswersTableCompanion.insert({
    this.id = const Value.absent(),
    required int downloadId,
    required String questionId,
    this.selectedChoices = const Value.absent(),
    this.shortAnswer = const Value.absent(),
    this.review = const Value.absent(),
    this.explicitlySkipped = const Value.absent(),
    required DateTime savedAt,
    this.unSyncedFiles = const Value.absent(),
  }) : downloadId = Value(downloadId),
       questionId = Value(questionId),
       savedAt = Value(savedAt);
  static Insertable<OfflineExamAnswersTableData> custom({
    Expression<int>? id,
    Expression<int>? downloadId,
    Expression<String>? questionId,
    Expression<String>? selectedChoices,
    Expression<String>? shortAnswer,
    Expression<bool>? review,
    Expression<bool>? explicitlySkipped,
    Expression<DateTime>? savedAt,
    Expression<String>? unSyncedFiles,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (downloadId != null) 'download_id': downloadId,
      if (questionId != null) 'question_id': questionId,
      if (selectedChoices != null) 'selected_choices': selectedChoices,
      if (shortAnswer != null) 'short_answer': shortAnswer,
      if (review != null) 'review': review,
      if (explicitlySkipped != null) 'explicitly_skipped': explicitlySkipped,
      if (savedAt != null) 'saved_at': savedAt,
      if (unSyncedFiles != null) 'un_synced_files': unSyncedFiles,
    });
  }

  OfflineExamAnswersTableCompanion copyWith({
    Value<int>? id,
    Value<int>? downloadId,
    Value<String>? questionId,
    Value<String?>? selectedChoices,
    Value<String?>? shortAnswer,
    Value<bool>? review,
    Value<bool?>? explicitlySkipped,
    Value<DateTime>? savedAt,
    Value<String?>? unSyncedFiles,
  }) {
    return OfflineExamAnswersTableCompanion(
      id: id ?? this.id,
      downloadId: downloadId ?? this.downloadId,
      questionId: questionId ?? this.questionId,
      selectedChoices: selectedChoices ?? this.selectedChoices,
      shortAnswer: shortAnswer ?? this.shortAnswer,
      review: review ?? this.review,
      explicitlySkipped: explicitlySkipped ?? this.explicitlySkipped,
      savedAt: savedAt ?? this.savedAt,
      unSyncedFiles: unSyncedFiles ?? this.unSyncedFiles,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (downloadId.present) {
      map['download_id'] = Variable<int>(downloadId.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (selectedChoices.present) {
      map['selected_choices'] = Variable<String>(selectedChoices.value);
    }
    if (shortAnswer.present) {
      map['short_answer'] = Variable<String>(shortAnswer.value);
    }
    if (review.present) {
      map['review'] = Variable<bool>(review.value);
    }
    if (explicitlySkipped.present) {
      map['explicitly_skipped'] = Variable<bool>(explicitlySkipped.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (unSyncedFiles.present) {
      map['un_synced_files'] = Variable<String>(unSyncedFiles.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OfflineExamAnswersTableCompanion(')
          ..write('id: $id, ')
          ..write('downloadId: $downloadId, ')
          ..write('questionId: $questionId, ')
          ..write('selectedChoices: $selectedChoices, ')
          ..write('shortAnswer: $shortAnswer, ')
          ..write('review: $review, ')
          ..write('explicitlySkipped: $explicitlySkipped, ')
          ..write('savedAt: $savedAt, ')
          ..write('unSyncedFiles: $unSyncedFiles')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CoursesTableTable coursesTable = $CoursesTableTable(this);
  late final $ChaptersTableTable chaptersTable = $ChaptersTableTable(this);
  late final $LessonsTableTable lessonsTable = $LessonsTableTable(this);
  late final $LiveClassesTableTable liveClassesTable = $LiveClassesTableTable(
    this,
  );
  late final $ForumThreadsTableTable forumThreadsTable =
      $ForumThreadsTableTable(this);
  late final $ForumCommentsTableTable forumCommentsTable =
      $ForumCommentsTableTable(this);
  late final $UserProgressTableTable userProgressTable =
      $UserProgressTableTable(this);
  late final $AppSettingsTableTable appSettingsTable = $AppSettingsTableTable(
    this,
  );
  late final $UsersTableTable usersTable = $UsersTableTable(this);
  late final $DashboardBannersTableTable dashboardBannersTable =
      $DashboardBannersTableTable(this);
  late final $WeeklyLeaderboardTableTable weeklyLeaderboardTable =
      $WeeklyLeaderboardTableTable(this);
  late final $MonthlyLeaderboardTableTable monthlyLeaderboardTable =
      $MonthlyLeaderboardTableTable(this);
  late final $AllTimeLeaderboardTableTable allTimeLeaderboardTable =
      $AllTimeLeaderboardTableTable(this);
  late final $DashboardContentsTableTable dashboardContentsTable =
      $DashboardContentsTableTable(this);
  late final $DashboardProductsTableTable dashboardProductsTable =
      $DashboardProductsTableTable(this);
  late final $DownloadsTableTable downloadsTable = $DownloadsTableTable(this);
  late final $DoubtsTableTable doubtsTable = $DoubtsTableTable(this);
  late final $DoubtRepliesTableTable doubtRepliesTable =
      $DoubtRepliesTableTable(this);
  late final $DoubtTopicsTableTable doubtTopicsTable = $DoubtTopicsTableTable(
    this,
  );
  late final $BookmarkFoldersTableTable bookmarkFoldersTable =
      $BookmarkFoldersTableTable(this);
  late final $BookmarkItemsTableTable bookmarkItemsTable =
      $BookmarkItemsTableTable(this);
  late final $PostCategoriesTableTable postCategoriesTable =
      $PostCategoriesTableTable(this);
  late final $PostsTableTable postsTable = $PostsTableTable(this);
  late final $SubjectAnalyticsTableTable subjectAnalyticsTable =
      $SubjectAnalyticsTableTable(this);
  late final $OfflineExamDownloadsTableTable offlineExamDownloadsTable =
      $OfflineExamDownloadsTableTable(this);
  late final $OfflineExamAnswersTableTable offlineExamAnswersTable =
      $OfflineExamAnswersTableTable(this);
  late final Index lessonsChapterIdx = Index(
    'lessons_chapter_idx',
    'CREATE INDEX lessons_chapter_idx ON lessons_table (chapter_id)',
  );
  late final Index weeklyRankIdx = Index(
    'weekly_rank_idx',
    'CREATE INDEX weekly_rank_idx ON weekly_leaderboard (rank)',
  );
  late final Index weeklyPointsIdx = Index(
    'weekly_points_idx',
    'CREATE INDEX weekly_points_idx ON weekly_leaderboard (points)',
  );
  late final Index monthlyRankIdx = Index(
    'monthly_rank_idx',
    'CREATE INDEX monthly_rank_idx ON monthly_leaderboard (rank)',
  );
  late final Index monthlyPointsIdx = Index(
    'monthly_points_idx',
    'CREATE INDEX monthly_points_idx ON monthly_leaderboard (points)',
  );
  late final Index allTimeRankIdx = Index(
    'all_time_rank_idx',
    'CREATE INDEX all_time_rank_idx ON all_time_leaderboard (rank)',
  );
  late final Index allTimePointsIdx = Index(
    'all_time_points_idx',
    'CREATE INDEX all_time_points_idx ON all_time_leaderboard (points)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    coursesTable,
    chaptersTable,
    lessonsTable,
    liveClassesTable,
    forumThreadsTable,
    forumCommentsTable,
    userProgressTable,
    appSettingsTable,
    usersTable,
    dashboardBannersTable,
    weeklyLeaderboardTable,
    monthlyLeaderboardTable,
    allTimeLeaderboardTable,
    dashboardContentsTable,
    dashboardProductsTable,
    downloadsTable,
    doubtsTable,
    doubtRepliesTable,
    doubtTopicsTable,
    bookmarkFoldersTable,
    bookmarkItemsTable,
    postCategoriesTable,
    postsTable,
    subjectAnalyticsTable,
    offlineExamDownloadsTable,
    offlineExamAnswersTable,
    lessonsChapterIdx,
    weeklyRankIdx,
    weeklyPointsIdx,
    monthlyRankIdx,
    monthlyPointsIdx,
    allTimeRankIdx,
    allTimePointsIdx,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'bookmark_folders_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bookmark_items_table', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$CoursesTableTableCreateCompanionBuilder =
    CoursesTableCompanion Function({
      required String id,
      required String title,
      required int colorIndex,
      required int chapterCount,
      Value<int> totalContents,
      Value<double> progress,
      Value<int> completedLessons,
      Value<String?> image,
      Value<String?> tags,
      Value<String?> allowedDevices,
      Value<int> examsCount,
      Value<int> orderIndex,
      Value<bool> isChaptersSynced,
      Value<String?> externalContentLink,
      Value<String?> externalLinkLabel,
      Value<int> rowid,
    });
typedef $$CoursesTableTableUpdateCompanionBuilder =
    CoursesTableCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<int> colorIndex,
      Value<int> chapterCount,
      Value<int> totalContents,
      Value<double> progress,
      Value<int> completedLessons,
      Value<String?> image,
      Value<String?> tags,
      Value<String?> allowedDevices,
      Value<int> examsCount,
      Value<int> orderIndex,
      Value<bool> isChaptersSynced,
      Value<String?> externalContentLink,
      Value<String?> externalLinkLabel,
      Value<int> rowid,
    });

class $$CoursesTableTableFilterComposer
    extends Composer<_$AppDatabase, $CoursesTableTable> {
  $$CoursesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterCount => $composableBuilder(
    column: $table.chapterCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalContents => $composableBuilder(
    column: $table.totalContents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedLessons => $composableBuilder(
    column: $table.completedLessons,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get allowedDevices => $composableBuilder(
    column: $table.allowedDevices,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get examsCount => $composableBuilder(
    column: $table.examsCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isChaptersSynced => $composableBuilder(
    column: $table.isChaptersSynced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalContentLink => $composableBuilder(
    column: $table.externalContentLink,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalLinkLabel => $composableBuilder(
    column: $table.externalLinkLabel,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CoursesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $CoursesTableTable> {
  $$CoursesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterCount => $composableBuilder(
    column: $table.chapterCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalContents => $composableBuilder(
    column: $table.totalContents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedLessons => $composableBuilder(
    column: $table.completedLessons,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get allowedDevices => $composableBuilder(
    column: $table.allowedDevices,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get examsCount => $composableBuilder(
    column: $table.examsCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isChaptersSynced => $composableBuilder(
    column: $table.isChaptersSynced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalContentLink => $composableBuilder(
    column: $table.externalContentLink,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalLinkLabel => $composableBuilder(
    column: $table.externalLinkLabel,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CoursesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $CoursesTableTable> {
  $$CoursesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get colorIndex => $composableBuilder(
    column: $table.colorIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get chapterCount => $composableBuilder(
    column: $table.chapterCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalContents => $composableBuilder(
    column: $table.totalContents,
    builder: (column) => column,
  );

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<int> get completedLessons => $composableBuilder(
    column: $table.completedLessons,
    builder: (column) => column,
  );

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get allowedDevices => $composableBuilder(
    column: $table.allowedDevices,
    builder: (column) => column,
  );

  GeneratedColumn<int> get examsCount => $composableBuilder(
    column: $table.examsCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isChaptersSynced => $composableBuilder(
    column: $table.isChaptersSynced,
    builder: (column) => column,
  );

  GeneratedColumn<String> get externalContentLink => $composableBuilder(
    column: $table.externalContentLink,
    builder: (column) => column,
  );

  GeneratedColumn<String> get externalLinkLabel => $composableBuilder(
    column: $table.externalLinkLabel,
    builder: (column) => column,
  );
}

class $$CoursesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CoursesTableTable,
          CoursesTableData,
          $$CoursesTableTableFilterComposer,
          $$CoursesTableTableOrderingComposer,
          $$CoursesTableTableAnnotationComposer,
          $$CoursesTableTableCreateCompanionBuilder,
          $$CoursesTableTableUpdateCompanionBuilder,
          (
            CoursesTableData,
            BaseReferences<_$AppDatabase, $CoursesTableTable, CoursesTableData>,
          ),
          CoursesTableData,
          PrefetchHooks Function()
        > {
  $$CoursesTableTableTableManager(_$AppDatabase db, $CoursesTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CoursesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CoursesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CoursesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> colorIndex = const Value.absent(),
                Value<int> chapterCount = const Value.absent(),
                Value<int> totalContents = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<int> completedLessons = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<String?> tags = const Value.absent(),
                Value<String?> allowedDevices = const Value.absent(),
                Value<int> examsCount = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<bool> isChaptersSynced = const Value.absent(),
                Value<String?> externalContentLink = const Value.absent(),
                Value<String?> externalLinkLabel = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CoursesTableCompanion(
                id: id,
                title: title,
                colorIndex: colorIndex,
                chapterCount: chapterCount,
                totalContents: totalContents,
                progress: progress,
                completedLessons: completedLessons,
                image: image,
                tags: tags,
                allowedDevices: allowedDevices,
                examsCount: examsCount,
                orderIndex: orderIndex,
                isChaptersSynced: isChaptersSynced,
                externalContentLink: externalContentLink,
                externalLinkLabel: externalLinkLabel,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required int colorIndex,
                required int chapterCount,
                Value<int> totalContents = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<int> completedLessons = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<String?> tags = const Value.absent(),
                Value<String?> allowedDevices = const Value.absent(),
                Value<int> examsCount = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<bool> isChaptersSynced = const Value.absent(),
                Value<String?> externalContentLink = const Value.absent(),
                Value<String?> externalLinkLabel = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CoursesTableCompanion.insert(
                id: id,
                title: title,
                colorIndex: colorIndex,
                chapterCount: chapterCount,
                totalContents: totalContents,
                progress: progress,
                completedLessons: completedLessons,
                image: image,
                tags: tags,
                allowedDevices: allowedDevices,
                examsCount: examsCount,
                orderIndex: orderIndex,
                isChaptersSynced: isChaptersSynced,
                externalContentLink: externalContentLink,
                externalLinkLabel: externalLinkLabel,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CoursesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CoursesTableTable,
      CoursesTableData,
      $$CoursesTableTableFilterComposer,
      $$CoursesTableTableOrderingComposer,
      $$CoursesTableTableAnnotationComposer,
      $$CoursesTableTableCreateCompanionBuilder,
      $$CoursesTableTableUpdateCompanionBuilder,
      (
        CoursesTableData,
        BaseReferences<_$AppDatabase, $CoursesTableTable, CoursesTableData>,
      ),
      CoursesTableData,
      PrefetchHooks Function()
    >;
typedef $$ChaptersTableTableCreateCompanionBuilder =
    ChaptersTableCompanion Function({
      required String id,
      required String courseId,
      required String title,
      required int lessonCount,
      required int assessmentCount,
      required int orderIndex,
      Value<String?> parentId,
      Value<bool> isLeaf,
      Value<bool> isChaptersSynced,
      Value<String?> image,
      Value<int> rowid,
    });
typedef $$ChaptersTableTableUpdateCompanionBuilder =
    ChaptersTableCompanion Function({
      Value<String> id,
      Value<String> courseId,
      Value<String> title,
      Value<int> lessonCount,
      Value<int> assessmentCount,
      Value<int> orderIndex,
      Value<String?> parentId,
      Value<bool> isLeaf,
      Value<bool> isChaptersSynced,
      Value<String?> image,
      Value<int> rowid,
    });

class $$ChaptersTableTableFilterComposer
    extends Composer<_$AppDatabase, $ChaptersTableTable> {
  $$ChaptersTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lessonCount => $composableBuilder(
    column: $table.lessonCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get assessmentCount => $composableBuilder(
    column: $table.assessmentCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLeaf => $composableBuilder(
    column: $table.isLeaf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isChaptersSynced => $composableBuilder(
    column: $table.isChaptersSynced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChaptersTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ChaptersTableTable> {
  $$ChaptersTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lessonCount => $composableBuilder(
    column: $table.lessonCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get assessmentCount => $composableBuilder(
    column: $table.assessmentCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLeaf => $composableBuilder(
    column: $table.isLeaf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isChaptersSynced => $composableBuilder(
    column: $table.isChaptersSynced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChaptersTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChaptersTableTable> {
  $$ChaptersTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get courseId =>
      $composableBuilder(column: $table.courseId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get lessonCount => $composableBuilder(
    column: $table.lessonCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get assessmentCount => $composableBuilder(
    column: $table.assessmentCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<bool> get isLeaf =>
      $composableBuilder(column: $table.isLeaf, builder: (column) => column);

  GeneratedColumn<bool> get isChaptersSynced => $composableBuilder(
    column: $table.isChaptersSynced,
    builder: (column) => column,
  );

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);
}

class $$ChaptersTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChaptersTableTable,
          ChaptersTableData,
          $$ChaptersTableTableFilterComposer,
          $$ChaptersTableTableOrderingComposer,
          $$ChaptersTableTableAnnotationComposer,
          $$ChaptersTableTableCreateCompanionBuilder,
          $$ChaptersTableTableUpdateCompanionBuilder,
          (
            ChaptersTableData,
            BaseReferences<
              _$AppDatabase,
              $ChaptersTableTable,
              ChaptersTableData
            >,
          ),
          ChaptersTableData,
          PrefetchHooks Function()
        > {
  $$ChaptersTableTableTableManager(_$AppDatabase db, $ChaptersTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChaptersTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChaptersTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChaptersTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> courseId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> lessonCount = const Value.absent(),
                Value<int> assessmentCount = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<bool> isLeaf = const Value.absent(),
                Value<bool> isChaptersSynced = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChaptersTableCompanion(
                id: id,
                courseId: courseId,
                title: title,
                lessonCount: lessonCount,
                assessmentCount: assessmentCount,
                orderIndex: orderIndex,
                parentId: parentId,
                isLeaf: isLeaf,
                isChaptersSynced: isChaptersSynced,
                image: image,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String courseId,
                required String title,
                required int lessonCount,
                required int assessmentCount,
                required int orderIndex,
                Value<String?> parentId = const Value.absent(),
                Value<bool> isLeaf = const Value.absent(),
                Value<bool> isChaptersSynced = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChaptersTableCompanion.insert(
                id: id,
                courseId: courseId,
                title: title,
                lessonCount: lessonCount,
                assessmentCount: assessmentCount,
                orderIndex: orderIndex,
                parentId: parentId,
                isLeaf: isLeaf,
                isChaptersSynced: isChaptersSynced,
                image: image,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChaptersTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChaptersTableTable,
      ChaptersTableData,
      $$ChaptersTableTableFilterComposer,
      $$ChaptersTableTableOrderingComposer,
      $$ChaptersTableTableAnnotationComposer,
      $$ChaptersTableTableCreateCompanionBuilder,
      $$ChaptersTableTableUpdateCompanionBuilder,
      (
        ChaptersTableData,
        BaseReferences<_$AppDatabase, $ChaptersTableTable, ChaptersTableData>,
      ),
      ChaptersTableData,
      PrefetchHooks Function()
    >;
typedef $$LessonsTableTableCreateCompanionBuilder =
    LessonsTableCompanion Function({
      required String id,
      required String chapterId,
      Value<String?> courseId,
      Value<String?> ancestorChapterIds,
      required String title,
      required String type,
      required String duration,
      Value<String> progressStatus,
      Value<bool> isLocked,
      required int orderIndex,
      Value<String?> chapterTitle,
      Value<String?> uuid,
      Value<String?> contentUrl,
      Value<String?> subtitle,
      Value<String?> subjectName,
      Value<int?> subjectIndex,
      Value<int?> lessonNumber,
      Value<int?> totalLessons,
      Value<int?> bookmarkId,
      Value<bool> isRunning,
      Value<bool> isUpcoming,
      Value<bool> hasAttempts,
      Value<String?> image,
      Value<String?> nextContentId,
      Value<String?> previousContentId,
      Value<String?> htmlContent,
      Value<String?> chatEmbedUrl,
      Value<String?> streamStatus,
      Value<bool> showRecordedVideo,
      Value<String?> liveStreamProvider,
      Value<bool> isDetailFetched,
      Value<String?> conferenceId,
      Value<String?> password,
      Value<String?> accessToken,
      Value<bool> isScheduled,
      Value<String?> scheduledMessage,
      Value<String?> attemptsUrl,
      Value<String?> slug,
      Value<String?> description,
      Value<String?> examMetadataJson,
      Value<bool> enableTranscript,
      Value<String?> videoSubtitleUrl,
      Value<bool> isAiEnabled,
      Value<bool> canEnableLearnlensAi,
      Value<String?> learnlensAssetId,
      Value<String?> learnlensAssetStatus,
      Value<String?> aiNotesUrl,
      Value<String?> lastWatchedDuration,
      Value<String?> start,
      Value<String?> end,
      Value<bool> hasEnded,
      Value<bool> allowDownload,
      Value<bool> watermarkBeforeDownload,
      Value<String?> transcodingStatus,
      Value<int> rowid,
    });
typedef $$LessonsTableTableUpdateCompanionBuilder =
    LessonsTableCompanion Function({
      Value<String> id,
      Value<String> chapterId,
      Value<String?> courseId,
      Value<String?> ancestorChapterIds,
      Value<String> title,
      Value<String> type,
      Value<String> duration,
      Value<String> progressStatus,
      Value<bool> isLocked,
      Value<int> orderIndex,
      Value<String?> chapterTitle,
      Value<String?> uuid,
      Value<String?> contentUrl,
      Value<String?> subtitle,
      Value<String?> subjectName,
      Value<int?> subjectIndex,
      Value<int?> lessonNumber,
      Value<int?> totalLessons,
      Value<int?> bookmarkId,
      Value<bool> isRunning,
      Value<bool> isUpcoming,
      Value<bool> hasAttempts,
      Value<String?> image,
      Value<String?> nextContentId,
      Value<String?> previousContentId,
      Value<String?> htmlContent,
      Value<String?> chatEmbedUrl,
      Value<String?> streamStatus,
      Value<bool> showRecordedVideo,
      Value<String?> liveStreamProvider,
      Value<bool> isDetailFetched,
      Value<String?> conferenceId,
      Value<String?> password,
      Value<String?> accessToken,
      Value<bool> isScheduled,
      Value<String?> scheduledMessage,
      Value<String?> attemptsUrl,
      Value<String?> slug,
      Value<String?> description,
      Value<String?> examMetadataJson,
      Value<bool> enableTranscript,
      Value<String?> videoSubtitleUrl,
      Value<bool> isAiEnabled,
      Value<bool> canEnableLearnlensAi,
      Value<String?> learnlensAssetId,
      Value<String?> learnlensAssetStatus,
      Value<String?> aiNotesUrl,
      Value<String?> lastWatchedDuration,
      Value<String?> start,
      Value<String?> end,
      Value<bool> hasEnded,
      Value<bool> allowDownload,
      Value<bool> watermarkBeforeDownload,
      Value<String?> transcodingStatus,
      Value<int> rowid,
    });

class $$LessonsTableTableFilterComposer
    extends Composer<_$AppDatabase, $LessonsTableTable> {
  $$LessonsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ancestorChapterIds => $composableBuilder(
    column: $table.ancestorChapterIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get duration => $composableBuilder(
    column: $table.duration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get progressStatus => $composableBuilder(
    column: $table.progressStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLocked => $composableBuilder(
    column: $table.isLocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentUrl => $composableBuilder(
    column: $table.contentUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subjectName => $composableBuilder(
    column: $table.subjectName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get subjectIndex => $composableBuilder(
    column: $table.subjectIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lessonNumber => $composableBuilder(
    column: $table.lessonNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalLessons => $composableBuilder(
    column: $table.totalLessons,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bookmarkId => $composableBuilder(
    column: $table.bookmarkId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRunning => $composableBuilder(
    column: $table.isRunning,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isUpcoming => $composableBuilder(
    column: $table.isUpcoming,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasAttempts => $composableBuilder(
    column: $table.hasAttempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nextContentId => $composableBuilder(
    column: $table.nextContentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previousContentId => $composableBuilder(
    column: $table.previousContentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get htmlContent => $composableBuilder(
    column: $table.htmlContent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chatEmbedUrl => $composableBuilder(
    column: $table.chatEmbedUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get streamStatus => $composableBuilder(
    column: $table.streamStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get showRecordedVideo => $composableBuilder(
    column: $table.showRecordedVideo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get liveStreamProvider => $composableBuilder(
    column: $table.liveStreamProvider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDetailFetched => $composableBuilder(
    column: $table.isDetailFetched,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conferenceId => $composableBuilder(
    column: $table.conferenceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get password => $composableBuilder(
    column: $table.password,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accessToken => $composableBuilder(
    column: $table.accessToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isScheduled => $composableBuilder(
    column: $table.isScheduled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduledMessage => $composableBuilder(
    column: $table.scheduledMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attemptsUrl => $composableBuilder(
    column: $table.attemptsUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get examMetadataJson => $composableBuilder(
    column: $table.examMetadataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enableTranscript => $composableBuilder(
    column: $table.enableTranscript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoSubtitleUrl => $composableBuilder(
    column: $table.videoSubtitleUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAiEnabled => $composableBuilder(
    column: $table.isAiEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get canEnableLearnlensAi => $composableBuilder(
    column: $table.canEnableLearnlensAi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get learnlensAssetId => $composableBuilder(
    column: $table.learnlensAssetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get learnlensAssetStatus => $composableBuilder(
    column: $table.learnlensAssetStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiNotesUrl => $composableBuilder(
    column: $table.aiNotesUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastWatchedDuration => $composableBuilder(
    column: $table.lastWatchedDuration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get end => $composableBuilder(
    column: $table.end,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasEnded => $composableBuilder(
    column: $table.hasEnded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowDownload => $composableBuilder(
    column: $table.allowDownload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get watermarkBeforeDownload => $composableBuilder(
    column: $table.watermarkBeforeDownload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transcodingStatus => $composableBuilder(
    column: $table.transcodingStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LessonsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonsTableTable> {
  $$LessonsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ancestorChapterIds => $composableBuilder(
    column: $table.ancestorChapterIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get duration => $composableBuilder(
    column: $table.duration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get progressStatus => $composableBuilder(
    column: $table.progressStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLocked => $composableBuilder(
    column: $table.isLocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentUrl => $composableBuilder(
    column: $table.contentUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subtitle => $composableBuilder(
    column: $table.subtitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subjectName => $composableBuilder(
    column: $table.subjectName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subjectIndex => $composableBuilder(
    column: $table.subjectIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lessonNumber => $composableBuilder(
    column: $table.lessonNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalLessons => $composableBuilder(
    column: $table.totalLessons,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bookmarkId => $composableBuilder(
    column: $table.bookmarkId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRunning => $composableBuilder(
    column: $table.isRunning,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isUpcoming => $composableBuilder(
    column: $table.isUpcoming,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasAttempts => $composableBuilder(
    column: $table.hasAttempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nextContentId => $composableBuilder(
    column: $table.nextContentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previousContentId => $composableBuilder(
    column: $table.previousContentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get htmlContent => $composableBuilder(
    column: $table.htmlContent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chatEmbedUrl => $composableBuilder(
    column: $table.chatEmbedUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get streamStatus => $composableBuilder(
    column: $table.streamStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get showRecordedVideo => $composableBuilder(
    column: $table.showRecordedVideo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get liveStreamProvider => $composableBuilder(
    column: $table.liveStreamProvider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDetailFetched => $composableBuilder(
    column: $table.isDetailFetched,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conferenceId => $composableBuilder(
    column: $table.conferenceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get password => $composableBuilder(
    column: $table.password,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accessToken => $composableBuilder(
    column: $table.accessToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isScheduled => $composableBuilder(
    column: $table.isScheduled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduledMessage => $composableBuilder(
    column: $table.scheduledMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attemptsUrl => $composableBuilder(
    column: $table.attemptsUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examMetadataJson => $composableBuilder(
    column: $table.examMetadataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enableTranscript => $composableBuilder(
    column: $table.enableTranscript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoSubtitleUrl => $composableBuilder(
    column: $table.videoSubtitleUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAiEnabled => $composableBuilder(
    column: $table.isAiEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get canEnableLearnlensAi => $composableBuilder(
    column: $table.canEnableLearnlensAi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get learnlensAssetId => $composableBuilder(
    column: $table.learnlensAssetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get learnlensAssetStatus => $composableBuilder(
    column: $table.learnlensAssetStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiNotesUrl => $composableBuilder(
    column: $table.aiNotesUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastWatchedDuration => $composableBuilder(
    column: $table.lastWatchedDuration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get end => $composableBuilder(
    column: $table.end,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasEnded => $composableBuilder(
    column: $table.hasEnded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowDownload => $composableBuilder(
    column: $table.allowDownload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get watermarkBeforeDownload => $composableBuilder(
    column: $table.watermarkBeforeDownload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transcodingStatus => $composableBuilder(
    column: $table.transcodingStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LessonsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonsTableTable> {
  $$LessonsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<String> get courseId =>
      $composableBuilder(column: $table.courseId, builder: (column) => column);

  GeneratedColumn<String> get ancestorChapterIds => $composableBuilder(
    column: $table.ancestorChapterIds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get duration =>
      $composableBuilder(column: $table.duration, builder: (column) => column);

  GeneratedColumn<String> get progressStatus => $composableBuilder(
    column: $table.progressStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isLocked =>
      $composableBuilder(column: $table.isLocked, builder: (column) => column);

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get contentUrl => $composableBuilder(
    column: $table.contentUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get subtitle =>
      $composableBuilder(column: $table.subtitle, builder: (column) => column);

  GeneratedColumn<String> get subjectName => $composableBuilder(
    column: $table.subjectName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get subjectIndex => $composableBuilder(
    column: $table.subjectIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lessonNumber => $composableBuilder(
    column: $table.lessonNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalLessons => $composableBuilder(
    column: $table.totalLessons,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bookmarkId => $composableBuilder(
    column: $table.bookmarkId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isRunning =>
      $composableBuilder(column: $table.isRunning, builder: (column) => column);

  GeneratedColumn<bool> get isUpcoming => $composableBuilder(
    column: $table.isUpcoming,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasAttempts => $composableBuilder(
    column: $table.hasAttempts,
    builder: (column) => column,
  );

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);

  GeneratedColumn<String> get nextContentId => $composableBuilder(
    column: $table.nextContentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get previousContentId => $composableBuilder(
    column: $table.previousContentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get htmlContent => $composableBuilder(
    column: $table.htmlContent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get chatEmbedUrl => $composableBuilder(
    column: $table.chatEmbedUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get streamStatus => $composableBuilder(
    column: $table.streamStatus,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get showRecordedVideo => $composableBuilder(
    column: $table.showRecordedVideo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get liveStreamProvider => $composableBuilder(
    column: $table.liveStreamProvider,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDetailFetched => $composableBuilder(
    column: $table.isDetailFetched,
    builder: (column) => column,
  );

  GeneratedColumn<String> get conferenceId => $composableBuilder(
    column: $table.conferenceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get password =>
      $composableBuilder(column: $table.password, builder: (column) => column);

  GeneratedColumn<String> get accessToken => $composableBuilder(
    column: $table.accessToken,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isScheduled => $composableBuilder(
    column: $table.isScheduled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scheduledMessage => $composableBuilder(
    column: $table.scheduledMessage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get attemptsUrl => $composableBuilder(
    column: $table.attemptsUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get examMetadataJson => $composableBuilder(
    column: $table.examMetadataJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enableTranscript => $composableBuilder(
    column: $table.enableTranscript,
    builder: (column) => column,
  );

  GeneratedColumn<String> get videoSubtitleUrl => $composableBuilder(
    column: $table.videoSubtitleUrl,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAiEnabled => $composableBuilder(
    column: $table.isAiEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get canEnableLearnlensAi => $composableBuilder(
    column: $table.canEnableLearnlensAi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get learnlensAssetId => $composableBuilder(
    column: $table.learnlensAssetId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get learnlensAssetStatus => $composableBuilder(
    column: $table.learnlensAssetStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiNotesUrl => $composableBuilder(
    column: $table.aiNotesUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastWatchedDuration => $composableBuilder(
    column: $table.lastWatchedDuration,
    builder: (column) => column,
  );

  GeneratedColumn<String> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<String> get end =>
      $composableBuilder(column: $table.end, builder: (column) => column);

  GeneratedColumn<bool> get hasEnded =>
      $composableBuilder(column: $table.hasEnded, builder: (column) => column);

  GeneratedColumn<bool> get allowDownload => $composableBuilder(
    column: $table.allowDownload,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get watermarkBeforeDownload => $composableBuilder(
    column: $table.watermarkBeforeDownload,
    builder: (column) => column,
  );

  GeneratedColumn<String> get transcodingStatus => $composableBuilder(
    column: $table.transcodingStatus,
    builder: (column) => column,
  );
}

class $$LessonsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonsTableTable,
          LessonsTableData,
          $$LessonsTableTableFilterComposer,
          $$LessonsTableTableOrderingComposer,
          $$LessonsTableTableAnnotationComposer,
          $$LessonsTableTableCreateCompanionBuilder,
          $$LessonsTableTableUpdateCompanionBuilder,
          (
            LessonsTableData,
            BaseReferences<_$AppDatabase, $LessonsTableTable, LessonsTableData>,
          ),
          LessonsTableData,
          PrefetchHooks Function()
        > {
  $$LessonsTableTableTableManager(_$AppDatabase db, $LessonsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LessonsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> chapterId = const Value.absent(),
                Value<String?> courseId = const Value.absent(),
                Value<String?> ancestorChapterIds = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> duration = const Value.absent(),
                Value<String> progressStatus = const Value.absent(),
                Value<bool> isLocked = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<String?> chapterTitle = const Value.absent(),
                Value<String?> uuid = const Value.absent(),
                Value<String?> contentUrl = const Value.absent(),
                Value<String?> subtitle = const Value.absent(),
                Value<String?> subjectName = const Value.absent(),
                Value<int?> subjectIndex = const Value.absent(),
                Value<int?> lessonNumber = const Value.absent(),
                Value<int?> totalLessons = const Value.absent(),
                Value<int?> bookmarkId = const Value.absent(),
                Value<bool> isRunning = const Value.absent(),
                Value<bool> isUpcoming = const Value.absent(),
                Value<bool> hasAttempts = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<String?> nextContentId = const Value.absent(),
                Value<String?> previousContentId = const Value.absent(),
                Value<String?> htmlContent = const Value.absent(),
                Value<String?> chatEmbedUrl = const Value.absent(),
                Value<String?> streamStatus = const Value.absent(),
                Value<bool> showRecordedVideo = const Value.absent(),
                Value<String?> liveStreamProvider = const Value.absent(),
                Value<bool> isDetailFetched = const Value.absent(),
                Value<String?> conferenceId = const Value.absent(),
                Value<String?> password = const Value.absent(),
                Value<String?> accessToken = const Value.absent(),
                Value<bool> isScheduled = const Value.absent(),
                Value<String?> scheduledMessage = const Value.absent(),
                Value<String?> attemptsUrl = const Value.absent(),
                Value<String?> slug = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> examMetadataJson = const Value.absent(),
                Value<bool> enableTranscript = const Value.absent(),
                Value<String?> videoSubtitleUrl = const Value.absent(),
                Value<bool> isAiEnabled = const Value.absent(),
                Value<bool> canEnableLearnlensAi = const Value.absent(),
                Value<String?> learnlensAssetId = const Value.absent(),
                Value<String?> learnlensAssetStatus = const Value.absent(),
                Value<String?> aiNotesUrl = const Value.absent(),
                Value<String?> lastWatchedDuration = const Value.absent(),
                Value<String?> start = const Value.absent(),
                Value<String?> end = const Value.absent(),
                Value<bool> hasEnded = const Value.absent(),
                Value<bool> allowDownload = const Value.absent(),
                Value<bool> watermarkBeforeDownload = const Value.absent(),
                Value<String?> transcodingStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LessonsTableCompanion(
                id: id,
                chapterId: chapterId,
                courseId: courseId,
                ancestorChapterIds: ancestorChapterIds,
                title: title,
                type: type,
                duration: duration,
                progressStatus: progressStatus,
                isLocked: isLocked,
                orderIndex: orderIndex,
                chapterTitle: chapterTitle,
                uuid: uuid,
                contentUrl: contentUrl,
                subtitle: subtitle,
                subjectName: subjectName,
                subjectIndex: subjectIndex,
                lessonNumber: lessonNumber,
                totalLessons: totalLessons,
                bookmarkId: bookmarkId,
                isRunning: isRunning,
                isUpcoming: isUpcoming,
                hasAttempts: hasAttempts,
                image: image,
                nextContentId: nextContentId,
                previousContentId: previousContentId,
                htmlContent: htmlContent,
                chatEmbedUrl: chatEmbedUrl,
                streamStatus: streamStatus,
                showRecordedVideo: showRecordedVideo,
                liveStreamProvider: liveStreamProvider,
                isDetailFetched: isDetailFetched,
                conferenceId: conferenceId,
                password: password,
                accessToken: accessToken,
                isScheduled: isScheduled,
                scheduledMessage: scheduledMessage,
                attemptsUrl: attemptsUrl,
                slug: slug,
                description: description,
                examMetadataJson: examMetadataJson,
                enableTranscript: enableTranscript,
                videoSubtitleUrl: videoSubtitleUrl,
                isAiEnabled: isAiEnabled,
                canEnableLearnlensAi: canEnableLearnlensAi,
                learnlensAssetId: learnlensAssetId,
                learnlensAssetStatus: learnlensAssetStatus,
                aiNotesUrl: aiNotesUrl,
                lastWatchedDuration: lastWatchedDuration,
                start: start,
                end: end,
                hasEnded: hasEnded,
                allowDownload: allowDownload,
                watermarkBeforeDownload: watermarkBeforeDownload,
                transcodingStatus: transcodingStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String chapterId,
                Value<String?> courseId = const Value.absent(),
                Value<String?> ancestorChapterIds = const Value.absent(),
                required String title,
                required String type,
                required String duration,
                Value<String> progressStatus = const Value.absent(),
                Value<bool> isLocked = const Value.absent(),
                required int orderIndex,
                Value<String?> chapterTitle = const Value.absent(),
                Value<String?> uuid = const Value.absent(),
                Value<String?> contentUrl = const Value.absent(),
                Value<String?> subtitle = const Value.absent(),
                Value<String?> subjectName = const Value.absent(),
                Value<int?> subjectIndex = const Value.absent(),
                Value<int?> lessonNumber = const Value.absent(),
                Value<int?> totalLessons = const Value.absent(),
                Value<int?> bookmarkId = const Value.absent(),
                Value<bool> isRunning = const Value.absent(),
                Value<bool> isUpcoming = const Value.absent(),
                Value<bool> hasAttempts = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<String?> nextContentId = const Value.absent(),
                Value<String?> previousContentId = const Value.absent(),
                Value<String?> htmlContent = const Value.absent(),
                Value<String?> chatEmbedUrl = const Value.absent(),
                Value<String?> streamStatus = const Value.absent(),
                Value<bool> showRecordedVideo = const Value.absent(),
                Value<String?> liveStreamProvider = const Value.absent(),
                Value<bool> isDetailFetched = const Value.absent(),
                Value<String?> conferenceId = const Value.absent(),
                Value<String?> password = const Value.absent(),
                Value<String?> accessToken = const Value.absent(),
                Value<bool> isScheduled = const Value.absent(),
                Value<String?> scheduledMessage = const Value.absent(),
                Value<String?> attemptsUrl = const Value.absent(),
                Value<String?> slug = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> examMetadataJson = const Value.absent(),
                Value<bool> enableTranscript = const Value.absent(),
                Value<String?> videoSubtitleUrl = const Value.absent(),
                Value<bool> isAiEnabled = const Value.absent(),
                Value<bool> canEnableLearnlensAi = const Value.absent(),
                Value<String?> learnlensAssetId = const Value.absent(),
                Value<String?> learnlensAssetStatus = const Value.absent(),
                Value<String?> aiNotesUrl = const Value.absent(),
                Value<String?> lastWatchedDuration = const Value.absent(),
                Value<String?> start = const Value.absent(),
                Value<String?> end = const Value.absent(),
                Value<bool> hasEnded = const Value.absent(),
                Value<bool> allowDownload = const Value.absent(),
                Value<bool> watermarkBeforeDownload = const Value.absent(),
                Value<String?> transcodingStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LessonsTableCompanion.insert(
                id: id,
                chapterId: chapterId,
                courseId: courseId,
                ancestorChapterIds: ancestorChapterIds,
                title: title,
                type: type,
                duration: duration,
                progressStatus: progressStatus,
                isLocked: isLocked,
                orderIndex: orderIndex,
                chapterTitle: chapterTitle,
                uuid: uuid,
                contentUrl: contentUrl,
                subtitle: subtitle,
                subjectName: subjectName,
                subjectIndex: subjectIndex,
                lessonNumber: lessonNumber,
                totalLessons: totalLessons,
                bookmarkId: bookmarkId,
                isRunning: isRunning,
                isUpcoming: isUpcoming,
                hasAttempts: hasAttempts,
                image: image,
                nextContentId: nextContentId,
                previousContentId: previousContentId,
                htmlContent: htmlContent,
                chatEmbedUrl: chatEmbedUrl,
                streamStatus: streamStatus,
                showRecordedVideo: showRecordedVideo,
                liveStreamProvider: liveStreamProvider,
                isDetailFetched: isDetailFetched,
                conferenceId: conferenceId,
                password: password,
                accessToken: accessToken,
                isScheduled: isScheduled,
                scheduledMessage: scheduledMessage,
                attemptsUrl: attemptsUrl,
                slug: slug,
                description: description,
                examMetadataJson: examMetadataJson,
                enableTranscript: enableTranscript,
                videoSubtitleUrl: videoSubtitleUrl,
                isAiEnabled: isAiEnabled,
                canEnableLearnlensAi: canEnableLearnlensAi,
                learnlensAssetId: learnlensAssetId,
                learnlensAssetStatus: learnlensAssetStatus,
                aiNotesUrl: aiNotesUrl,
                lastWatchedDuration: lastWatchedDuration,
                start: start,
                end: end,
                hasEnded: hasEnded,
                allowDownload: allowDownload,
                watermarkBeforeDownload: watermarkBeforeDownload,
                transcodingStatus: transcodingStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LessonsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonsTableTable,
      LessonsTableData,
      $$LessonsTableTableFilterComposer,
      $$LessonsTableTableOrderingComposer,
      $$LessonsTableTableAnnotationComposer,
      $$LessonsTableTableCreateCompanionBuilder,
      $$LessonsTableTableUpdateCompanionBuilder,
      (
        LessonsTableData,
        BaseReferences<_$AppDatabase, $LessonsTableTable, LessonsTableData>,
      ),
      LessonsTableData,
      PrefetchHooks Function()
    >;
typedef $$LiveClassesTableTableCreateCompanionBuilder =
    LiveClassesTableCompanion Function({
      required String id,
      required String subject,
      required String topic,
      required String time,
      required String faculty,
      required String status,
      Value<int?> durationMinutes,
      Value<int> rowid,
    });
typedef $$LiveClassesTableTableUpdateCompanionBuilder =
    LiveClassesTableCompanion Function({
      Value<String> id,
      Value<String> subject,
      Value<String> topic,
      Value<String> time,
      Value<String> faculty,
      Value<String> status,
      Value<int?> durationMinutes,
      Value<int> rowid,
    });

class $$LiveClassesTableTableFilterComposer
    extends Composer<_$AppDatabase, $LiveClassesTableTable> {
  $$LiveClassesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get faculty => $composableBuilder(
    column: $table.faculty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LiveClassesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LiveClassesTableTable> {
  $$LiveClassesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topic => $composableBuilder(
    column: $table.topic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get time => $composableBuilder(
    column: $table.time,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get faculty => $composableBuilder(
    column: $table.faculty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LiveClassesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LiveClassesTableTable> {
  $$LiveClassesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  GeneratedColumn<String> get topic =>
      $composableBuilder(column: $table.topic, builder: (column) => column);

  GeneratedColumn<String> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumn<String> get faculty =>
      $composableBuilder(column: $table.faculty, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );
}

class $$LiveClassesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LiveClassesTableTable,
          LiveClassesTableData,
          $$LiveClassesTableTableFilterComposer,
          $$LiveClassesTableTableOrderingComposer,
          $$LiveClassesTableTableAnnotationComposer,
          $$LiveClassesTableTableCreateCompanionBuilder,
          $$LiveClassesTableTableUpdateCompanionBuilder,
          (
            LiveClassesTableData,
            BaseReferences<
              _$AppDatabase,
              $LiveClassesTableTable,
              LiveClassesTableData
            >,
          ),
          LiveClassesTableData,
          PrefetchHooks Function()
        > {
  $$LiveClassesTableTableTableManager(
    _$AppDatabase db,
    $LiveClassesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LiveClassesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LiveClassesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LiveClassesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> subject = const Value.absent(),
                Value<String> topic = const Value.absent(),
                Value<String> time = const Value.absent(),
                Value<String> faculty = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> durationMinutes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LiveClassesTableCompanion(
                id: id,
                subject: subject,
                topic: topic,
                time: time,
                faculty: faculty,
                status: status,
                durationMinutes: durationMinutes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String subject,
                required String topic,
                required String time,
                required String faculty,
                required String status,
                Value<int?> durationMinutes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LiveClassesTableCompanion.insert(
                id: id,
                subject: subject,
                topic: topic,
                time: time,
                faculty: faculty,
                status: status,
                durationMinutes: durationMinutes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LiveClassesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LiveClassesTableTable,
      LiveClassesTableData,
      $$LiveClassesTableTableFilterComposer,
      $$LiveClassesTableTableOrderingComposer,
      $$LiveClassesTableTableAnnotationComposer,
      $$LiveClassesTableTableCreateCompanionBuilder,
      $$LiveClassesTableTableUpdateCompanionBuilder,
      (
        LiveClassesTableData,
        BaseReferences<
          _$AppDatabase,
          $LiveClassesTableTable,
          LiveClassesTableData
        >,
      ),
      LiveClassesTableData,
      PrefetchHooks Function()
    >;
typedef $$ForumThreadsTableTableCreateCompanionBuilder =
    ForumThreadsTableCompanion Function({
      required String id,
      Value<String?> courseId,
      required String title,
      required String description,
      required String authorName,
      Value<String?> authorAvatar,
      required String createdAt,
      Value<int> replyCount,
      Value<int> upvotes,
      Value<int> downvotes,
      Value<int?> threadId,
      required String status,
      Value<String?> imageUrl,
      Value<String?> categorySlug,
      Value<String?> contentHtml,
      Value<int?> bookmarkId,
      Value<int> rowid,
    });
typedef $$ForumThreadsTableTableUpdateCompanionBuilder =
    ForumThreadsTableCompanion Function({
      Value<String> id,
      Value<String?> courseId,
      Value<String> title,
      Value<String> description,
      Value<String> authorName,
      Value<String?> authorAvatar,
      Value<String> createdAt,
      Value<int> replyCount,
      Value<int> upvotes,
      Value<int> downvotes,
      Value<int?> threadId,
      Value<String> status,
      Value<String?> imageUrl,
      Value<String?> categorySlug,
      Value<String?> contentHtml,
      Value<int?> bookmarkId,
      Value<int> rowid,
    });

class $$ForumThreadsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ForumThreadsTableTable> {
  $$ForumThreadsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorAvatar => $composableBuilder(
    column: $table.authorAvatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get replyCount => $composableBuilder(
    column: $table.replyCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get upvotes => $composableBuilder(
    column: $table.upvotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get downvotes => $composableBuilder(
    column: $table.downvotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get threadId => $composableBuilder(
    column: $table.threadId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categorySlug => $composableBuilder(
    column: $table.categorySlug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHtml => $composableBuilder(
    column: $table.contentHtml,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bookmarkId => $composableBuilder(
    column: $table.bookmarkId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ForumThreadsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ForumThreadsTableTable> {
  $$ForumThreadsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorAvatar => $composableBuilder(
    column: $table.authorAvatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get replyCount => $composableBuilder(
    column: $table.replyCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get upvotes => $composableBuilder(
    column: $table.upvotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get downvotes => $composableBuilder(
    column: $table.downvotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get threadId => $composableBuilder(
    column: $table.threadId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categorySlug => $composableBuilder(
    column: $table.categorySlug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHtml => $composableBuilder(
    column: $table.contentHtml,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bookmarkId => $composableBuilder(
    column: $table.bookmarkId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ForumThreadsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ForumThreadsTableTable> {
  $$ForumThreadsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get courseId =>
      $composableBuilder(column: $table.courseId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorAvatar => $composableBuilder(
    column: $table.authorAvatar,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get replyCount => $composableBuilder(
    column: $table.replyCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get upvotes =>
      $composableBuilder(column: $table.upvotes, builder: (column) => column);

  GeneratedColumn<int> get downvotes =>
      $composableBuilder(column: $table.downvotes, builder: (column) => column);

  GeneratedColumn<int> get threadId =>
      $composableBuilder(column: $table.threadId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get categorySlug => $composableBuilder(
    column: $table.categorySlug,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contentHtml => $composableBuilder(
    column: $table.contentHtml,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bookmarkId => $composableBuilder(
    column: $table.bookmarkId,
    builder: (column) => column,
  );
}

class $$ForumThreadsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ForumThreadsTableTable,
          ForumThreadsTableData,
          $$ForumThreadsTableTableFilterComposer,
          $$ForumThreadsTableTableOrderingComposer,
          $$ForumThreadsTableTableAnnotationComposer,
          $$ForumThreadsTableTableCreateCompanionBuilder,
          $$ForumThreadsTableTableUpdateCompanionBuilder,
          (
            ForumThreadsTableData,
            BaseReferences<
              _$AppDatabase,
              $ForumThreadsTableTable,
              ForumThreadsTableData
            >,
          ),
          ForumThreadsTableData,
          PrefetchHooks Function()
        > {
  $$ForumThreadsTableTableTableManager(
    _$AppDatabase db,
    $ForumThreadsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ForumThreadsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ForumThreadsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ForumThreadsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> courseId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> authorName = const Value.absent(),
                Value<String?> authorAvatar = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> replyCount = const Value.absent(),
                Value<int> upvotes = const Value.absent(),
                Value<int> downvotes = const Value.absent(),
                Value<int?> threadId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> categorySlug = const Value.absent(),
                Value<String?> contentHtml = const Value.absent(),
                Value<int?> bookmarkId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ForumThreadsTableCompanion(
                id: id,
                courseId: courseId,
                title: title,
                description: description,
                authorName: authorName,
                authorAvatar: authorAvatar,
                createdAt: createdAt,
                replyCount: replyCount,
                upvotes: upvotes,
                downvotes: downvotes,
                threadId: threadId,
                status: status,
                imageUrl: imageUrl,
                categorySlug: categorySlug,
                contentHtml: contentHtml,
                bookmarkId: bookmarkId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> courseId = const Value.absent(),
                required String title,
                required String description,
                required String authorName,
                Value<String?> authorAvatar = const Value.absent(),
                required String createdAt,
                Value<int> replyCount = const Value.absent(),
                Value<int> upvotes = const Value.absent(),
                Value<int> downvotes = const Value.absent(),
                Value<int?> threadId = const Value.absent(),
                required String status,
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> categorySlug = const Value.absent(),
                Value<String?> contentHtml = const Value.absent(),
                Value<int?> bookmarkId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ForumThreadsTableCompanion.insert(
                id: id,
                courseId: courseId,
                title: title,
                description: description,
                authorName: authorName,
                authorAvatar: authorAvatar,
                createdAt: createdAt,
                replyCount: replyCount,
                upvotes: upvotes,
                downvotes: downvotes,
                threadId: threadId,
                status: status,
                imageUrl: imageUrl,
                categorySlug: categorySlug,
                contentHtml: contentHtml,
                bookmarkId: bookmarkId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ForumThreadsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ForumThreadsTableTable,
      ForumThreadsTableData,
      $$ForumThreadsTableTableFilterComposer,
      $$ForumThreadsTableTableOrderingComposer,
      $$ForumThreadsTableTableAnnotationComposer,
      $$ForumThreadsTableTableCreateCompanionBuilder,
      $$ForumThreadsTableTableUpdateCompanionBuilder,
      (
        ForumThreadsTableData,
        BaseReferences<
          _$AppDatabase,
          $ForumThreadsTableTable,
          ForumThreadsTableData
        >,
      ),
      ForumThreadsTableData,
      PrefetchHooks Function()
    >;
typedef $$ForumCommentsTableTableCreateCompanionBuilder =
    ForumCommentsTableCompanion Function({
      required String id,
      required int threadId,
      required String authorName,
      Value<String?> authorAvatar,
      required String content,
      required String createdAt,
      Value<int> upvotes,
      Value<int> downvotes,
      Value<bool> isInstructor,
      Value<bool> isPublic,
      Value<int> rowid,
    });
typedef $$ForumCommentsTableTableUpdateCompanionBuilder =
    ForumCommentsTableCompanion Function({
      Value<String> id,
      Value<int> threadId,
      Value<String> authorName,
      Value<String?> authorAvatar,
      Value<String> content,
      Value<String> createdAt,
      Value<int> upvotes,
      Value<int> downvotes,
      Value<bool> isInstructor,
      Value<bool> isPublic,
      Value<int> rowid,
    });

class $$ForumCommentsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ForumCommentsTableTable> {
  $$ForumCommentsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get threadId => $composableBuilder(
    column: $table.threadId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorAvatar => $composableBuilder(
    column: $table.authorAvatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get upvotes => $composableBuilder(
    column: $table.upvotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get downvotes => $composableBuilder(
    column: $table.downvotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isInstructor => $composableBuilder(
    column: $table.isInstructor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPublic => $composableBuilder(
    column: $table.isPublic,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ForumCommentsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ForumCommentsTableTable> {
  $$ForumCommentsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get threadId => $composableBuilder(
    column: $table.threadId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorAvatar => $composableBuilder(
    column: $table.authorAvatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get upvotes => $composableBuilder(
    column: $table.upvotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get downvotes => $composableBuilder(
    column: $table.downvotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isInstructor => $composableBuilder(
    column: $table.isInstructor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPublic => $composableBuilder(
    column: $table.isPublic,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ForumCommentsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ForumCommentsTableTable> {
  $$ForumCommentsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get threadId =>
      $composableBuilder(column: $table.threadId, builder: (column) => column);

  GeneratedColumn<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorAvatar => $composableBuilder(
    column: $table.authorAvatar,
    builder: (column) => column,
  );

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get upvotes =>
      $composableBuilder(column: $table.upvotes, builder: (column) => column);

  GeneratedColumn<int> get downvotes =>
      $composableBuilder(column: $table.downvotes, builder: (column) => column);

  GeneratedColumn<bool> get isInstructor => $composableBuilder(
    column: $table.isInstructor,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPublic =>
      $composableBuilder(column: $table.isPublic, builder: (column) => column);
}

class $$ForumCommentsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ForumCommentsTableTable,
          ForumCommentsTableData,
          $$ForumCommentsTableTableFilterComposer,
          $$ForumCommentsTableTableOrderingComposer,
          $$ForumCommentsTableTableAnnotationComposer,
          $$ForumCommentsTableTableCreateCompanionBuilder,
          $$ForumCommentsTableTableUpdateCompanionBuilder,
          (
            ForumCommentsTableData,
            BaseReferences<
              _$AppDatabase,
              $ForumCommentsTableTable,
              ForumCommentsTableData
            >,
          ),
          ForumCommentsTableData,
          PrefetchHooks Function()
        > {
  $$ForumCommentsTableTableTableManager(
    _$AppDatabase db,
    $ForumCommentsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ForumCommentsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ForumCommentsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ForumCommentsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> threadId = const Value.absent(),
                Value<String> authorName = const Value.absent(),
                Value<String?> authorAvatar = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<int> upvotes = const Value.absent(),
                Value<int> downvotes = const Value.absent(),
                Value<bool> isInstructor = const Value.absent(),
                Value<bool> isPublic = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ForumCommentsTableCompanion(
                id: id,
                threadId: threadId,
                authorName: authorName,
                authorAvatar: authorAvatar,
                content: content,
                createdAt: createdAt,
                upvotes: upvotes,
                downvotes: downvotes,
                isInstructor: isInstructor,
                isPublic: isPublic,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int threadId,
                required String authorName,
                Value<String?> authorAvatar = const Value.absent(),
                required String content,
                required String createdAt,
                Value<int> upvotes = const Value.absent(),
                Value<int> downvotes = const Value.absent(),
                Value<bool> isInstructor = const Value.absent(),
                Value<bool> isPublic = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ForumCommentsTableCompanion.insert(
                id: id,
                threadId: threadId,
                authorName: authorName,
                authorAvatar: authorAvatar,
                content: content,
                createdAt: createdAt,
                upvotes: upvotes,
                downvotes: downvotes,
                isInstructor: isInstructor,
                isPublic: isPublic,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ForumCommentsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ForumCommentsTableTable,
      ForumCommentsTableData,
      $$ForumCommentsTableTableFilterComposer,
      $$ForumCommentsTableTableOrderingComposer,
      $$ForumCommentsTableTableAnnotationComposer,
      $$ForumCommentsTableTableCreateCompanionBuilder,
      $$ForumCommentsTableTableUpdateCompanionBuilder,
      (
        ForumCommentsTableData,
        BaseReferences<
          _$AppDatabase,
          $ForumCommentsTableTable,
          ForumCommentsTableData
        >,
      ),
      ForumCommentsTableData,
      PrefetchHooks Function()
    >;
typedef $$UserProgressTableTableCreateCompanionBuilder =
    UserProgressTableCompanion Function({
      required String userId,
      required String lessonId,
      required String courseId,
      Value<int> percentComplete,
      required DateTime lastAccessedAt,
      Value<int> rowid,
    });
typedef $$UserProgressTableTableUpdateCompanionBuilder =
    UserProgressTableCompanion Function({
      Value<String> userId,
      Value<String> lessonId,
      Value<String> courseId,
      Value<int> percentComplete,
      Value<DateTime> lastAccessedAt,
      Value<int> rowid,
    });

class $$UserProgressTableTableFilterComposer
    extends Composer<_$AppDatabase, $UserProgressTableTable> {
  $$UserProgressTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get percentComplete => $composableBuilder(
    column: $table.percentComplete,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAccessedAt => $composableBuilder(
    column: $table.lastAccessedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserProgressTableTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProgressTableTable> {
  $$UserProgressTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get courseId => $composableBuilder(
    column: $table.courseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get percentComplete => $composableBuilder(
    column: $table.percentComplete,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAccessedAt => $composableBuilder(
    column: $table.lastAccessedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserProgressTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProgressTableTable> {
  $$UserProgressTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<String> get courseId =>
      $composableBuilder(column: $table.courseId, builder: (column) => column);

  GeneratedColumn<int> get percentComplete => $composableBuilder(
    column: $table.percentComplete,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAccessedAt => $composableBuilder(
    column: $table.lastAccessedAt,
    builder: (column) => column,
  );
}

class $$UserProgressTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserProgressTableTable,
          UserProgressTableData,
          $$UserProgressTableTableFilterComposer,
          $$UserProgressTableTableOrderingComposer,
          $$UserProgressTableTableAnnotationComposer,
          $$UserProgressTableTableCreateCompanionBuilder,
          $$UserProgressTableTableUpdateCompanionBuilder,
          (
            UserProgressTableData,
            BaseReferences<
              _$AppDatabase,
              $UserProgressTableTable,
              UserProgressTableData
            >,
          ),
          UserProgressTableData,
          PrefetchHooks Function()
        > {
  $$UserProgressTableTableTableManager(
    _$AppDatabase db,
    $UserProgressTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProgressTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProgressTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProgressTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> lessonId = const Value.absent(),
                Value<String> courseId = const Value.absent(),
                Value<int> percentComplete = const Value.absent(),
                Value<DateTime> lastAccessedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProgressTableCompanion(
                userId: userId,
                lessonId: lessonId,
                courseId: courseId,
                percentComplete: percentComplete,
                lastAccessedAt: lastAccessedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String lessonId,
                required String courseId,
                Value<int> percentComplete = const Value.absent(),
                required DateTime lastAccessedAt,
                Value<int> rowid = const Value.absent(),
              }) => UserProgressTableCompanion.insert(
                userId: userId,
                lessonId: lessonId,
                courseId: courseId,
                percentComplete: percentComplete,
                lastAccessedAt: lastAccessedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserProgressTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserProgressTableTable,
      UserProgressTableData,
      $$UserProgressTableTableFilterComposer,
      $$UserProgressTableTableOrderingComposer,
      $$UserProgressTableTableAnnotationComposer,
      $$UserProgressTableTableCreateCompanionBuilder,
      $$UserProgressTableTableUpdateCompanionBuilder,
      (
        UserProgressTableData,
        BaseReferences<
          _$AppDatabase,
          $UserProgressTableTable,
          UserProgressTableData
        >,
      ),
      UserProgressTableData,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableTableCreateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      Value<String> appearanceMode,
      Value<String> videoQuality,
      Value<bool> autoPlayNext,
      Value<String> textSize,
      Value<bool> highContrast,
      Value<String> appLanguage,
      Value<bool> rememberPlaybackSpeed,
      Value<double?> globalPlaybackSpeed,
      Value<String?> quizModeAttemptsJson,
    });
typedef $$AppSettingsTableTableUpdateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<int> id,
      Value<String> appearanceMode,
      Value<String> videoQuality,
      Value<bool> autoPlayNext,
      Value<String> textSize,
      Value<bool> highContrast,
      Value<String> appLanguage,
      Value<bool> rememberPlaybackSpeed,
      Value<double?> globalPlaybackSpeed,
      Value<String?> quizModeAttemptsJson,
    });

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appearanceMode => $composableBuilder(
    column: $table.appearanceMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoQuality => $composableBuilder(
    column: $table.videoQuality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoPlayNext => $composableBuilder(
    column: $table.autoPlayNext,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textSize => $composableBuilder(
    column: $table.textSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get highContrast => $composableBuilder(
    column: $table.highContrast,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appLanguage => $composableBuilder(
    column: $table.appLanguage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get rememberPlaybackSpeed => $composableBuilder(
    column: $table.rememberPlaybackSpeed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get globalPlaybackSpeed => $composableBuilder(
    column: $table.globalPlaybackSpeed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quizModeAttemptsJson => $composableBuilder(
    column: $table.quizModeAttemptsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appearanceMode => $composableBuilder(
    column: $table.appearanceMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoQuality => $composableBuilder(
    column: $table.videoQuality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoPlayNext => $composableBuilder(
    column: $table.autoPlayNext,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textSize => $composableBuilder(
    column: $table.textSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get highContrast => $composableBuilder(
    column: $table.highContrast,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appLanguage => $composableBuilder(
    column: $table.appLanguage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get rememberPlaybackSpeed => $composableBuilder(
    column: $table.rememberPlaybackSpeed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get globalPlaybackSpeed => $composableBuilder(
    column: $table.globalPlaybackSpeed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quizModeAttemptsJson => $composableBuilder(
    column: $table.quizModeAttemptsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get appearanceMode => $composableBuilder(
    column: $table.appearanceMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get videoQuality => $composableBuilder(
    column: $table.videoQuality,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoPlayNext => $composableBuilder(
    column: $table.autoPlayNext,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textSize =>
      $composableBuilder(column: $table.textSize, builder: (column) => column);

  GeneratedColumn<bool> get highContrast => $composableBuilder(
    column: $table.highContrast,
    builder: (column) => column,
  );

  GeneratedColumn<String> get appLanguage => $composableBuilder(
    column: $table.appLanguage,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get rememberPlaybackSpeed => $composableBuilder(
    column: $table.rememberPlaybackSpeed,
    builder: (column) => column,
  );

  GeneratedColumn<double> get globalPlaybackSpeed => $composableBuilder(
    column: $table.globalPlaybackSpeed,
    builder: (column) => column,
  );

  GeneratedColumn<String> get quizModeAttemptsJson => $composableBuilder(
    column: $table.quizModeAttemptsJson,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingsTableData,
          $$AppSettingsTableTableFilterComposer,
          $$AppSettingsTableTableOrderingComposer,
          $$AppSettingsTableTableAnnotationComposer,
          $$AppSettingsTableTableCreateCompanionBuilder,
          $$AppSettingsTableTableUpdateCompanionBuilder,
          (
            AppSettingsTableData,
            BaseReferences<
              _$AppDatabase,
              $AppSettingsTableTable,
              AppSettingsTableData
            >,
          ),
          AppSettingsTableData,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableTableManager(
    _$AppDatabase db,
    $AppSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> appearanceMode = const Value.absent(),
                Value<String> videoQuality = const Value.absent(),
                Value<bool> autoPlayNext = const Value.absent(),
                Value<String> textSize = const Value.absent(),
                Value<bool> highContrast = const Value.absent(),
                Value<String> appLanguage = const Value.absent(),
                Value<bool> rememberPlaybackSpeed = const Value.absent(),
                Value<double?> globalPlaybackSpeed = const Value.absent(),
                Value<String?> quizModeAttemptsJson = const Value.absent(),
              }) => AppSettingsTableCompanion(
                id: id,
                appearanceMode: appearanceMode,
                videoQuality: videoQuality,
                autoPlayNext: autoPlayNext,
                textSize: textSize,
                highContrast: highContrast,
                appLanguage: appLanguage,
                rememberPlaybackSpeed: rememberPlaybackSpeed,
                globalPlaybackSpeed: globalPlaybackSpeed,
                quizModeAttemptsJson: quizModeAttemptsJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> appearanceMode = const Value.absent(),
                Value<String> videoQuality = const Value.absent(),
                Value<bool> autoPlayNext = const Value.absent(),
                Value<String> textSize = const Value.absent(),
                Value<bool> highContrast = const Value.absent(),
                Value<String> appLanguage = const Value.absent(),
                Value<bool> rememberPlaybackSpeed = const Value.absent(),
                Value<double?> globalPlaybackSpeed = const Value.absent(),
                Value<String?> quizModeAttemptsJson = const Value.absent(),
              }) => AppSettingsTableCompanion.insert(
                id: id,
                appearanceMode: appearanceMode,
                videoQuality: videoQuality,
                autoPlayNext: autoPlayNext,
                textSize: textSize,
                highContrast: highContrast,
                appLanguage: appLanguage,
                rememberPlaybackSpeed: rememberPlaybackSpeed,
                globalPlaybackSpeed: globalPlaybackSpeed,
                quizModeAttemptsJson: quizModeAttemptsJson,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTableTable,
      AppSettingsTableData,
      $$AppSettingsTableTableFilterComposer,
      $$AppSettingsTableTableOrderingComposer,
      $$AppSettingsTableTableAnnotationComposer,
      $$AppSettingsTableTableCreateCompanionBuilder,
      $$AppSettingsTableTableUpdateCompanionBuilder,
      (
        AppSettingsTableData,
        BaseReferences<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingsTableData
        >,
      ),
      AppSettingsTableData,
      PrefetchHooks Function()
    >;
typedef $$UsersTableTableCreateCompanionBuilder =
    UsersTableCompanion Function({
      required String id,
      Value<String?> name,
      Value<String?> username,
      Value<String?> firstName,
      Value<String?> lastName,
      Value<String?> email,
      Value<String?> phone,
      Value<String?> avatar,
      Value<bool?> hasCustomAvatar,
      Value<DateTime?> joinedDate,
      Value<int> rowid,
    });
typedef $$UsersTableTableUpdateCompanionBuilder =
    UsersTableCompanion Function({
      Value<String> id,
      Value<String?> name,
      Value<String?> username,
      Value<String?> firstName,
      Value<String?> lastName,
      Value<String?> email,
      Value<String?> phone,
      Value<String?> avatar,
      Value<bool?> hasCustomAvatar,
      Value<DateTime?> joinedDate,
      Value<int> rowid,
    });

class $$UsersTableTableFilterComposer
    extends Composer<_$AppDatabase, $UsersTableTable> {
  $$UsersTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasCustomAvatar => $composableBuilder(
    column: $table.hasCustomAvatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get joinedDate => $composableBuilder(
    column: $table.joinedDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsersTableTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTableTable> {
  $$UsersTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstName => $composableBuilder(
    column: $table.firstName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastName => $composableBuilder(
    column: $table.lastName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasCustomAvatar => $composableBuilder(
    column: $table.hasCustomAvatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get joinedDate => $composableBuilder(
    column: $table.joinedDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTableTable> {
  $$UsersTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => column);

  GeneratedColumn<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get avatar =>
      $composableBuilder(column: $table.avatar, builder: (column) => column);

  GeneratedColumn<bool> get hasCustomAvatar => $composableBuilder(
    column: $table.hasCustomAvatar,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get joinedDate => $composableBuilder(
    column: $table.joinedDate,
    builder: (column) => column,
  );
}

class $$UsersTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTableTable,
          UsersTableData,
          $$UsersTableTableFilterComposer,
          $$UsersTableTableOrderingComposer,
          $$UsersTableTableAnnotationComposer,
          $$UsersTableTableCreateCompanionBuilder,
          $$UsersTableTableUpdateCompanionBuilder,
          (
            UsersTableData,
            BaseReferences<_$AppDatabase, $UsersTableTable, UsersTableData>,
          ),
          UsersTableData,
          PrefetchHooks Function()
        > {
  $$UsersTableTableTableManager(_$AppDatabase db, $UsersTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> username = const Value.absent(),
                Value<String?> firstName = const Value.absent(),
                Value<String?> lastName = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> avatar = const Value.absent(),
                Value<bool?> hasCustomAvatar = const Value.absent(),
                Value<DateTime?> joinedDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersTableCompanion(
                id: id,
                name: name,
                username: username,
                firstName: firstName,
                lastName: lastName,
                email: email,
                phone: phone,
                avatar: avatar,
                hasCustomAvatar: hasCustomAvatar,
                joinedDate: joinedDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> name = const Value.absent(),
                Value<String?> username = const Value.absent(),
                Value<String?> firstName = const Value.absent(),
                Value<String?> lastName = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> avatar = const Value.absent(),
                Value<bool?> hasCustomAvatar = const Value.absent(),
                Value<DateTime?> joinedDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersTableCompanion.insert(
                id: id,
                name: name,
                username: username,
                firstName: firstName,
                lastName: lastName,
                email: email,
                phone: phone,
                avatar: avatar,
                hasCustomAvatar: hasCustomAvatar,
                joinedDate: joinedDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsersTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTableTable,
      UsersTableData,
      $$UsersTableTableFilterComposer,
      $$UsersTableTableOrderingComposer,
      $$UsersTableTableAnnotationComposer,
      $$UsersTableTableCreateCompanionBuilder,
      $$UsersTableTableUpdateCompanionBuilder,
      (
        UsersTableData,
        BaseReferences<_$AppDatabase, $UsersTableTable, UsersTableData>,
      ),
      UsersTableData,
      PrefetchHooks Function()
    >;
typedef $$DashboardBannersTableTableCreateCompanionBuilder =
    DashboardBannersTableCompanion Function({
      required String id,
      required String imageUrl,
      Value<String?> title,
      Value<String?> link,
      Value<String?> description,
      Value<int?> bgColor,
      Value<int?> textColor,
      Value<String?> tag,
      Value<int> rowid,
    });
typedef $$DashboardBannersTableTableUpdateCompanionBuilder =
    DashboardBannersTableCompanion Function({
      Value<String> id,
      Value<String> imageUrl,
      Value<String?> title,
      Value<String?> link,
      Value<String?> description,
      Value<int?> bgColor,
      Value<int?> textColor,
      Value<String?> tag,
      Value<int> rowid,
    });

class $$DashboardBannersTableTableFilterComposer
    extends Composer<_$AppDatabase, $DashboardBannersTableTable> {
  $$DashboardBannersTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bgColor => $composableBuilder(
    column: $table.bgColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get textColor => $composableBuilder(
    column: $table.textColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DashboardBannersTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DashboardBannersTableTable> {
  $$DashboardBannersTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bgColor => $composableBuilder(
    column: $table.bgColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get textColor => $composableBuilder(
    column: $table.textColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DashboardBannersTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DashboardBannersTableTable> {
  $$DashboardBannersTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get link =>
      $composableBuilder(column: $table.link, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bgColor =>
      $composableBuilder(column: $table.bgColor, builder: (column) => column);

  GeneratedColumn<int> get textColor =>
      $composableBuilder(column: $table.textColor, builder: (column) => column);

  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);
}

class $$DashboardBannersTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DashboardBannersTableTable,
          DashboardBannersTableData,
          $$DashboardBannersTableTableFilterComposer,
          $$DashboardBannersTableTableOrderingComposer,
          $$DashboardBannersTableTableAnnotationComposer,
          $$DashboardBannersTableTableCreateCompanionBuilder,
          $$DashboardBannersTableTableUpdateCompanionBuilder,
          (
            DashboardBannersTableData,
            BaseReferences<
              _$AppDatabase,
              $DashboardBannersTableTable,
              DashboardBannersTableData
            >,
          ),
          DashboardBannersTableData,
          PrefetchHooks Function()
        > {
  $$DashboardBannersTableTableTableManager(
    _$AppDatabase db,
    $DashboardBannersTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DashboardBannersTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DashboardBannersTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DashboardBannersTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> imageUrl = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> link = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int?> bgColor = const Value.absent(),
                Value<int?> textColor = const Value.absent(),
                Value<String?> tag = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DashboardBannersTableCompanion(
                id: id,
                imageUrl: imageUrl,
                title: title,
                link: link,
                description: description,
                bgColor: bgColor,
                textColor: textColor,
                tag: tag,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String imageUrl,
                Value<String?> title = const Value.absent(),
                Value<String?> link = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<int?> bgColor = const Value.absent(),
                Value<int?> textColor = const Value.absent(),
                Value<String?> tag = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DashboardBannersTableCompanion.insert(
                id: id,
                imageUrl: imageUrl,
                title: title,
                link: link,
                description: description,
                bgColor: bgColor,
                textColor: textColor,
                tag: tag,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DashboardBannersTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DashboardBannersTableTable,
      DashboardBannersTableData,
      $$DashboardBannersTableTableFilterComposer,
      $$DashboardBannersTableTableOrderingComposer,
      $$DashboardBannersTableTableAnnotationComposer,
      $$DashboardBannersTableTableCreateCompanionBuilder,
      $$DashboardBannersTableTableUpdateCompanionBuilder,
      (
        DashboardBannersTableData,
        BaseReferences<
          _$AppDatabase,
          $DashboardBannersTableTable,
          DashboardBannersTableData
        >,
      ),
      DashboardBannersTableData,
      PrefetchHooks Function()
    >;
typedef $$WeeklyLeaderboardTableTableCreateCompanionBuilder =
    WeeklyLeaderboardTableCompanion Function({
      required String id,
      required String name,
      Value<String?> avatar,
      required double points,
      required int rank,
      Value<int> page,
      Value<int> rowid,
    });
typedef $$WeeklyLeaderboardTableTableUpdateCompanionBuilder =
    WeeklyLeaderboardTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> avatar,
      Value<double> points,
      Value<int> rank,
      Value<int> page,
      Value<int> rowid,
    });

class $$WeeklyLeaderboardTableTableFilterComposer
    extends Composer<_$AppDatabase, $WeeklyLeaderboardTableTable> {
  $$WeeklyLeaderboardTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeeklyLeaderboardTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WeeklyLeaderboardTableTable> {
  $$WeeklyLeaderboardTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeeklyLeaderboardTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeeklyLeaderboardTableTable> {
  $$WeeklyLeaderboardTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get avatar =>
      $composableBuilder(column: $table.avatar, builder: (column) => column);

  GeneratedColumn<double> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);
}

class $$WeeklyLeaderboardTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeeklyLeaderboardTableTable,
          WeeklyLeaderboardData,
          $$WeeklyLeaderboardTableTableFilterComposer,
          $$WeeklyLeaderboardTableTableOrderingComposer,
          $$WeeklyLeaderboardTableTableAnnotationComposer,
          $$WeeklyLeaderboardTableTableCreateCompanionBuilder,
          $$WeeklyLeaderboardTableTableUpdateCompanionBuilder,
          (
            WeeklyLeaderboardData,
            BaseReferences<
              _$AppDatabase,
              $WeeklyLeaderboardTableTable,
              WeeklyLeaderboardData
            >,
          ),
          WeeklyLeaderboardData,
          PrefetchHooks Function()
        > {
  $$WeeklyLeaderboardTableTableTableManager(
    _$AppDatabase db,
    $WeeklyLeaderboardTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeeklyLeaderboardTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$WeeklyLeaderboardTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WeeklyLeaderboardTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> avatar = const Value.absent(),
                Value<double> points = const Value.absent(),
                Value<int> rank = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeeklyLeaderboardTableCompanion(
                id: id,
                name: name,
                avatar: avatar,
                points: points,
                rank: rank,
                page: page,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> avatar = const Value.absent(),
                required double points,
                required int rank,
                Value<int> page = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeeklyLeaderboardTableCompanion.insert(
                id: id,
                name: name,
                avatar: avatar,
                points: points,
                rank: rank,
                page: page,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeeklyLeaderboardTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeeklyLeaderboardTableTable,
      WeeklyLeaderboardData,
      $$WeeklyLeaderboardTableTableFilterComposer,
      $$WeeklyLeaderboardTableTableOrderingComposer,
      $$WeeklyLeaderboardTableTableAnnotationComposer,
      $$WeeklyLeaderboardTableTableCreateCompanionBuilder,
      $$WeeklyLeaderboardTableTableUpdateCompanionBuilder,
      (
        WeeklyLeaderboardData,
        BaseReferences<
          _$AppDatabase,
          $WeeklyLeaderboardTableTable,
          WeeklyLeaderboardData
        >,
      ),
      WeeklyLeaderboardData,
      PrefetchHooks Function()
    >;
typedef $$MonthlyLeaderboardTableTableCreateCompanionBuilder =
    MonthlyLeaderboardTableCompanion Function({
      required String id,
      required String name,
      Value<String?> avatar,
      required double points,
      required int rank,
      Value<int> page,
      Value<int> rowid,
    });
typedef $$MonthlyLeaderboardTableTableUpdateCompanionBuilder =
    MonthlyLeaderboardTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> avatar,
      Value<double> points,
      Value<int> rank,
      Value<int> page,
      Value<int> rowid,
    });

class $$MonthlyLeaderboardTableTableFilterComposer
    extends Composer<_$AppDatabase, $MonthlyLeaderboardTableTable> {
  $$MonthlyLeaderboardTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MonthlyLeaderboardTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MonthlyLeaderboardTableTable> {
  $$MonthlyLeaderboardTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MonthlyLeaderboardTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MonthlyLeaderboardTableTable> {
  $$MonthlyLeaderboardTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get avatar =>
      $composableBuilder(column: $table.avatar, builder: (column) => column);

  GeneratedColumn<double> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);
}

class $$MonthlyLeaderboardTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MonthlyLeaderboardTableTable,
          MonthlyLeaderboardData,
          $$MonthlyLeaderboardTableTableFilterComposer,
          $$MonthlyLeaderboardTableTableOrderingComposer,
          $$MonthlyLeaderboardTableTableAnnotationComposer,
          $$MonthlyLeaderboardTableTableCreateCompanionBuilder,
          $$MonthlyLeaderboardTableTableUpdateCompanionBuilder,
          (
            MonthlyLeaderboardData,
            BaseReferences<
              _$AppDatabase,
              $MonthlyLeaderboardTableTable,
              MonthlyLeaderboardData
            >,
          ),
          MonthlyLeaderboardData,
          PrefetchHooks Function()
        > {
  $$MonthlyLeaderboardTableTableTableManager(
    _$AppDatabase db,
    $MonthlyLeaderboardTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthlyLeaderboardTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MonthlyLeaderboardTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MonthlyLeaderboardTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> avatar = const Value.absent(),
                Value<double> points = const Value.absent(),
                Value<int> rank = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MonthlyLeaderboardTableCompanion(
                id: id,
                name: name,
                avatar: avatar,
                points: points,
                rank: rank,
                page: page,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> avatar = const Value.absent(),
                required double points,
                required int rank,
                Value<int> page = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MonthlyLeaderboardTableCompanion.insert(
                id: id,
                name: name,
                avatar: avatar,
                points: points,
                rank: rank,
                page: page,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MonthlyLeaderboardTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MonthlyLeaderboardTableTable,
      MonthlyLeaderboardData,
      $$MonthlyLeaderboardTableTableFilterComposer,
      $$MonthlyLeaderboardTableTableOrderingComposer,
      $$MonthlyLeaderboardTableTableAnnotationComposer,
      $$MonthlyLeaderboardTableTableCreateCompanionBuilder,
      $$MonthlyLeaderboardTableTableUpdateCompanionBuilder,
      (
        MonthlyLeaderboardData,
        BaseReferences<
          _$AppDatabase,
          $MonthlyLeaderboardTableTable,
          MonthlyLeaderboardData
        >,
      ),
      MonthlyLeaderboardData,
      PrefetchHooks Function()
    >;
typedef $$AllTimeLeaderboardTableTableCreateCompanionBuilder =
    AllTimeLeaderboardTableCompanion Function({
      required String id,
      required String name,
      Value<String?> avatar,
      required double points,
      required int rank,
      Value<int> page,
      Value<int> rowid,
    });
typedef $$AllTimeLeaderboardTableTableUpdateCompanionBuilder =
    AllTimeLeaderboardTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> avatar,
      Value<double> points,
      Value<int> rank,
      Value<int> page,
      Value<int> rowid,
    });

class $$AllTimeLeaderboardTableTableFilterComposer
    extends Composer<_$AppDatabase, $AllTimeLeaderboardTableTable> {
  $$AllTimeLeaderboardTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AllTimeLeaderboardTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AllTimeLeaderboardTableTable> {
  $$AllTimeLeaderboardTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get points => $composableBuilder(
    column: $table.points,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rank => $composableBuilder(
    column: $table.rank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AllTimeLeaderboardTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AllTimeLeaderboardTableTable> {
  $$AllTimeLeaderboardTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get avatar =>
      $composableBuilder(column: $table.avatar, builder: (column) => column);

  GeneratedColumn<double> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<int> get rank =>
      $composableBuilder(column: $table.rank, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);
}

class $$AllTimeLeaderboardTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AllTimeLeaderboardTableTable,
          AllTimeLeaderboardData,
          $$AllTimeLeaderboardTableTableFilterComposer,
          $$AllTimeLeaderboardTableTableOrderingComposer,
          $$AllTimeLeaderboardTableTableAnnotationComposer,
          $$AllTimeLeaderboardTableTableCreateCompanionBuilder,
          $$AllTimeLeaderboardTableTableUpdateCompanionBuilder,
          (
            AllTimeLeaderboardData,
            BaseReferences<
              _$AppDatabase,
              $AllTimeLeaderboardTableTable,
              AllTimeLeaderboardData
            >,
          ),
          AllTimeLeaderboardData,
          PrefetchHooks Function()
        > {
  $$AllTimeLeaderboardTableTableTableManager(
    _$AppDatabase db,
    $AllTimeLeaderboardTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AllTimeLeaderboardTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$AllTimeLeaderboardTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AllTimeLeaderboardTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> avatar = const Value.absent(),
                Value<double> points = const Value.absent(),
                Value<int> rank = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AllTimeLeaderboardTableCompanion(
                id: id,
                name: name,
                avatar: avatar,
                points: points,
                rank: rank,
                page: page,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> avatar = const Value.absent(),
                required double points,
                required int rank,
                Value<int> page = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AllTimeLeaderboardTableCompanion.insert(
                id: id,
                name: name,
                avatar: avatar,
                points: points,
                rank: rank,
                page: page,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AllTimeLeaderboardTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AllTimeLeaderboardTableTable,
      AllTimeLeaderboardData,
      $$AllTimeLeaderboardTableTableFilterComposer,
      $$AllTimeLeaderboardTableTableOrderingComposer,
      $$AllTimeLeaderboardTableTableAnnotationComposer,
      $$AllTimeLeaderboardTableTableCreateCompanionBuilder,
      $$AllTimeLeaderboardTableTableUpdateCompanionBuilder,
      (
        AllTimeLeaderboardData,
        BaseReferences<
          _$AppDatabase,
          $AllTimeLeaderboardTableTable,
          AllTimeLeaderboardData
        >,
      ),
      AllTimeLeaderboardData,
      PrefetchHooks Function()
    >;
typedef $$DashboardContentsTableTableCreateCompanionBuilder =
    DashboardContentsTableCompanion Function({
      required String lessonId,
      required DashboardSectionType sectionType,
      required DashboardContentType lessonType,
      required String title,
      Value<String?> chapterId,
      Value<String?> chapterTitle,
      Value<String?> totalDuration,
      Value<String?> remainingDuration,
      Value<String?> coverImage,
      Value<double?> progress,
      required int displayOrder,
      Value<int> rowid,
    });
typedef $$DashboardContentsTableTableUpdateCompanionBuilder =
    DashboardContentsTableCompanion Function({
      Value<String> lessonId,
      Value<DashboardSectionType> sectionType,
      Value<DashboardContentType> lessonType,
      Value<String> title,
      Value<String?> chapterId,
      Value<String?> chapterTitle,
      Value<String?> totalDuration,
      Value<String?> remainingDuration,
      Value<String?> coverImage,
      Value<double?> progress,
      Value<int> displayOrder,
      Value<int> rowid,
    });

class $$DashboardContentsTableTableFilterComposer
    extends Composer<_$AppDatabase, $DashboardContentsTableTable> {
  $$DashboardContentsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    DashboardSectionType,
    DashboardSectionType,
    int
  >
  get sectionType => $composableBuilder(
    column: $table.sectionType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    DashboardContentType,
    DashboardContentType,
    int
  >
  get lessonType => $composableBuilder(
    column: $table.lessonType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get totalDuration => $composableBuilder(
    column: $table.totalDuration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remainingDuration => $composableBuilder(
    column: $table.remainingDuration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverImage => $composableBuilder(
    column: $table.coverImage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DashboardContentsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DashboardContentsTableTable> {
  $$DashboardContentsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sectionType => $composableBuilder(
    column: $table.sectionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lessonType => $composableBuilder(
    column: $table.lessonType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get totalDuration => $composableBuilder(
    column: $table.totalDuration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remainingDuration => $composableBuilder(
    column: $table.remainingDuration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverImage => $composableBuilder(
    column: $table.coverImage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DashboardContentsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DashboardContentsTableTable> {
  $$DashboardContentsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DashboardSectionType, int> get sectionType =>
      $composableBuilder(
        column: $table.sectionType,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DashboardContentType, int> get lessonType =>
      $composableBuilder(
        column: $table.lessonType,
        builder: (column) => column,
      );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get totalDuration => $composableBuilder(
    column: $table.totalDuration,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remainingDuration => $composableBuilder(
    column: $table.remainingDuration,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverImage => $composableBuilder(
    column: $table.coverImage,
    builder: (column) => column,
  );

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => column,
  );
}

class $$DashboardContentsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DashboardContentsTableTable,
          DashboardContentData,
          $$DashboardContentsTableTableFilterComposer,
          $$DashboardContentsTableTableOrderingComposer,
          $$DashboardContentsTableTableAnnotationComposer,
          $$DashboardContentsTableTableCreateCompanionBuilder,
          $$DashboardContentsTableTableUpdateCompanionBuilder,
          (
            DashboardContentData,
            BaseReferences<
              _$AppDatabase,
              $DashboardContentsTableTable,
              DashboardContentData
            >,
          ),
          DashboardContentData,
          PrefetchHooks Function()
        > {
  $$DashboardContentsTableTableTableManager(
    _$AppDatabase db,
    $DashboardContentsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DashboardContentsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DashboardContentsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DashboardContentsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> lessonId = const Value.absent(),
                Value<DashboardSectionType> sectionType = const Value.absent(),
                Value<DashboardContentType> lessonType = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> chapterId = const Value.absent(),
                Value<String?> chapterTitle = const Value.absent(),
                Value<String?> totalDuration = const Value.absent(),
                Value<String?> remainingDuration = const Value.absent(),
                Value<String?> coverImage = const Value.absent(),
                Value<double?> progress = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DashboardContentsTableCompanion(
                lessonId: lessonId,
                sectionType: sectionType,
                lessonType: lessonType,
                title: title,
                chapterId: chapterId,
                chapterTitle: chapterTitle,
                totalDuration: totalDuration,
                remainingDuration: remainingDuration,
                coverImage: coverImage,
                progress: progress,
                displayOrder: displayOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String lessonId,
                required DashboardSectionType sectionType,
                required DashboardContentType lessonType,
                required String title,
                Value<String?> chapterId = const Value.absent(),
                Value<String?> chapterTitle = const Value.absent(),
                Value<String?> totalDuration = const Value.absent(),
                Value<String?> remainingDuration = const Value.absent(),
                Value<String?> coverImage = const Value.absent(),
                Value<double?> progress = const Value.absent(),
                required int displayOrder,
                Value<int> rowid = const Value.absent(),
              }) => DashboardContentsTableCompanion.insert(
                lessonId: lessonId,
                sectionType: sectionType,
                lessonType: lessonType,
                title: title,
                chapterId: chapterId,
                chapterTitle: chapterTitle,
                totalDuration: totalDuration,
                remainingDuration: remainingDuration,
                coverImage: coverImage,
                progress: progress,
                displayOrder: displayOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DashboardContentsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DashboardContentsTableTable,
      DashboardContentData,
      $$DashboardContentsTableTableFilterComposer,
      $$DashboardContentsTableTableOrderingComposer,
      $$DashboardContentsTableTableAnnotationComposer,
      $$DashboardContentsTableTableCreateCompanionBuilder,
      $$DashboardContentsTableTableUpdateCompanionBuilder,
      (
        DashboardContentData,
        BaseReferences<
          _$AppDatabase,
          $DashboardContentsTableTable,
          DashboardContentData
        >,
      ),
      DashboardContentData,
      PrefetchHooks Function()
    >;
typedef $$DashboardProductsTableTableCreateCompanionBuilder =
    DashboardProductsTableCompanion Function({
      required int productId,
      required DashboardProductSectionType sectionType,
      required String title,
      required String slug,
      Value<String?> image,
      required String price,
      Value<String?> strikeThroughPrice,
      required String shortDescription,
      required String descriptionHtml,
      Value<bool> appleIapEnabled,
      Value<String?> appleProductId,
      Value<String?> appleFormattedPrice,
      required int displayOrder,
      Value<int> rowid,
    });
typedef $$DashboardProductsTableTableUpdateCompanionBuilder =
    DashboardProductsTableCompanion Function({
      Value<int> productId,
      Value<DashboardProductSectionType> sectionType,
      Value<String> title,
      Value<String> slug,
      Value<String?> image,
      Value<String> price,
      Value<String?> strikeThroughPrice,
      Value<String> shortDescription,
      Value<String> descriptionHtml,
      Value<bool> appleIapEnabled,
      Value<String?> appleProductId,
      Value<String?> appleFormattedPrice,
      Value<int> displayOrder,
      Value<int> rowid,
    });

class $$DashboardProductsTableTableFilterComposer
    extends Composer<_$AppDatabase, $DashboardProductsTableTable> {
  $$DashboardProductsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    DashboardProductSectionType,
    DashboardProductSectionType,
    int
  >
  get sectionType => $composableBuilder(
    column: $table.sectionType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get strikeThroughPrice => $composableBuilder(
    column: $table.strikeThroughPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortDescription => $composableBuilder(
    column: $table.shortDescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descriptionHtml => $composableBuilder(
    column: $table.descriptionHtml,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get appleIapEnabled => $composableBuilder(
    column: $table.appleIapEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appleProductId => $composableBuilder(
    column: $table.appleProductId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appleFormattedPrice => $composableBuilder(
    column: $table.appleFormattedPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DashboardProductsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DashboardProductsTableTable> {
  $$DashboardProductsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sectionType => $composableBuilder(
    column: $table.sectionType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get strikeThroughPrice => $composableBuilder(
    column: $table.strikeThroughPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortDescription => $composableBuilder(
    column: $table.shortDescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descriptionHtml => $composableBuilder(
    column: $table.descriptionHtml,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get appleIapEnabled => $composableBuilder(
    column: $table.appleIapEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appleProductId => $composableBuilder(
    column: $table.appleProductId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appleFormattedPrice => $composableBuilder(
    column: $table.appleFormattedPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DashboardProductsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DashboardProductsTableTable> {
  $$DashboardProductsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DashboardProductSectionType, int>
  get sectionType => $composableBuilder(
    column: $table.sectionType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);

  GeneratedColumn<String> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<String> get strikeThroughPrice => $composableBuilder(
    column: $table.strikeThroughPrice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shortDescription => $composableBuilder(
    column: $table.shortDescription,
    builder: (column) => column,
  );

  GeneratedColumn<String> get descriptionHtml => $composableBuilder(
    column: $table.descriptionHtml,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get appleIapEnabled => $composableBuilder(
    column: $table.appleIapEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get appleProductId => $composableBuilder(
    column: $table.appleProductId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get appleFormattedPrice => $composableBuilder(
    column: $table.appleFormattedPrice,
    builder: (column) => column,
  );

  GeneratedColumn<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => column,
  );
}

class $$DashboardProductsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DashboardProductsTableTable,
          DashboardProductData,
          $$DashboardProductsTableTableFilterComposer,
          $$DashboardProductsTableTableOrderingComposer,
          $$DashboardProductsTableTableAnnotationComposer,
          $$DashboardProductsTableTableCreateCompanionBuilder,
          $$DashboardProductsTableTableUpdateCompanionBuilder,
          (
            DashboardProductData,
            BaseReferences<
              _$AppDatabase,
              $DashboardProductsTableTable,
              DashboardProductData
            >,
          ),
          DashboardProductData,
          PrefetchHooks Function()
        > {
  $$DashboardProductsTableTableTableManager(
    _$AppDatabase db,
    $DashboardProductsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DashboardProductsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DashboardProductsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DashboardProductsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> productId = const Value.absent(),
                Value<DashboardProductSectionType> sectionType =
                    const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<String> price = const Value.absent(),
                Value<String?> strikeThroughPrice = const Value.absent(),
                Value<String> shortDescription = const Value.absent(),
                Value<String> descriptionHtml = const Value.absent(),
                Value<bool> appleIapEnabled = const Value.absent(),
                Value<String?> appleProductId = const Value.absent(),
                Value<String?> appleFormattedPrice = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DashboardProductsTableCompanion(
                productId: productId,
                sectionType: sectionType,
                title: title,
                slug: slug,
                image: image,
                price: price,
                strikeThroughPrice: strikeThroughPrice,
                shortDescription: shortDescription,
                descriptionHtml: descriptionHtml,
                appleIapEnabled: appleIapEnabled,
                appleProductId: appleProductId,
                appleFormattedPrice: appleFormattedPrice,
                displayOrder: displayOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int productId,
                required DashboardProductSectionType sectionType,
                required String title,
                required String slug,
                Value<String?> image = const Value.absent(),
                required String price,
                Value<String?> strikeThroughPrice = const Value.absent(),
                required String shortDescription,
                required String descriptionHtml,
                Value<bool> appleIapEnabled = const Value.absent(),
                Value<String?> appleProductId = const Value.absent(),
                Value<String?> appleFormattedPrice = const Value.absent(),
                required int displayOrder,
                Value<int> rowid = const Value.absent(),
              }) => DashboardProductsTableCompanion.insert(
                productId: productId,
                sectionType: sectionType,
                title: title,
                slug: slug,
                image: image,
                price: price,
                strikeThroughPrice: strikeThroughPrice,
                shortDescription: shortDescription,
                descriptionHtml: descriptionHtml,
                appleIapEnabled: appleIapEnabled,
                appleProductId: appleProductId,
                appleFormattedPrice: appleFormattedPrice,
                displayOrder: displayOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DashboardProductsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DashboardProductsTableTable,
      DashboardProductData,
      $$DashboardProductsTableTableFilterComposer,
      $$DashboardProductsTableTableOrderingComposer,
      $$DashboardProductsTableTableAnnotationComposer,
      $$DashboardProductsTableTableCreateCompanionBuilder,
      $$DashboardProductsTableTableUpdateCompanionBuilder,
      (
        DashboardProductData,
        BaseReferences<
          _$AppDatabase,
          $DashboardProductsTableTable,
          DashboardProductData
        >,
      ),
      DashboardProductData,
      PrefetchHooks Function()
    >;
typedef $$DownloadsTableTableCreateCompanionBuilder =
    DownloadsTableCompanion Function({
      required String id,
      required String title,
      required String course,
      required String chapter,
      Value<String?> filePath,
      required BigInt sizeInBytes,
      required String downloadedDate,
      required int typeIndex,
      required int statusIndex,
      Value<int> progress,
      Value<String?> thumbnailUrl,
      Value<String?> duration,
      Value<String?> fileType,
      Value<String?> contentUrl,
      Value<bool> isWatermarked,
      Value<String?> taskId,
      Value<int> rowid,
    });
typedef $$DownloadsTableTableUpdateCompanionBuilder =
    DownloadsTableCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> course,
      Value<String> chapter,
      Value<String?> filePath,
      Value<BigInt> sizeInBytes,
      Value<String> downloadedDate,
      Value<int> typeIndex,
      Value<int> statusIndex,
      Value<int> progress,
      Value<String?> thumbnailUrl,
      Value<String?> duration,
      Value<String?> fileType,
      Value<String?> contentUrl,
      Value<bool> isWatermarked,
      Value<String?> taskId,
      Value<int> rowid,
    });

class $$DownloadsTableTableFilterComposer
    extends Composer<_$AppDatabase, $DownloadsTableTable> {
  $$DownloadsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get course => $composableBuilder(
    column: $table.course,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<BigInt> get sizeInBytes => $composableBuilder(
    column: $table.sizeInBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get downloadedDate => $composableBuilder(
    column: $table.downloadedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get typeIndex => $composableBuilder(
    column: $table.typeIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get statusIndex => $composableBuilder(
    column: $table.statusIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get duration => $composableBuilder(
    column: $table.duration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileType => $composableBuilder(
    column: $table.fileType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentUrl => $composableBuilder(
    column: $table.contentUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isWatermarked => $composableBuilder(
    column: $table.isWatermarked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DownloadsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DownloadsTableTable> {
  $$DownloadsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get course => $composableBuilder(
    column: $table.course,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapter => $composableBuilder(
    column: $table.chapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<BigInt> get sizeInBytes => $composableBuilder(
    column: $table.sizeInBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get downloadedDate => $composableBuilder(
    column: $table.downloadedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get typeIndex => $composableBuilder(
    column: $table.typeIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get statusIndex => $composableBuilder(
    column: $table.statusIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get duration => $composableBuilder(
    column: $table.duration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileType => $composableBuilder(
    column: $table.fileType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentUrl => $composableBuilder(
    column: $table.contentUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isWatermarked => $composableBuilder(
    column: $table.isWatermarked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DownloadsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DownloadsTableTable> {
  $$DownloadsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get course =>
      $composableBuilder(column: $table.course, builder: (column) => column);

  GeneratedColumn<String> get chapter =>
      $composableBuilder(column: $table.chapter, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<BigInt> get sizeInBytes => $composableBuilder(
    column: $table.sizeInBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get downloadedDate => $composableBuilder(
    column: $table.downloadedDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get typeIndex =>
      $composableBuilder(column: $table.typeIndex, builder: (column) => column);

  GeneratedColumn<int> get statusIndex => $composableBuilder(
    column: $table.statusIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get duration =>
      $composableBuilder(column: $table.duration, builder: (column) => column);

  GeneratedColumn<String> get fileType =>
      $composableBuilder(column: $table.fileType, builder: (column) => column);

  GeneratedColumn<String> get contentUrl => $composableBuilder(
    column: $table.contentUrl,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isWatermarked => $composableBuilder(
    column: $table.isWatermarked,
    builder: (column) => column,
  );

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);
}

class $$DownloadsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DownloadsTableTable,
          DownloadsTableData,
          $$DownloadsTableTableFilterComposer,
          $$DownloadsTableTableOrderingComposer,
          $$DownloadsTableTableAnnotationComposer,
          $$DownloadsTableTableCreateCompanionBuilder,
          $$DownloadsTableTableUpdateCompanionBuilder,
          (
            DownloadsTableData,
            BaseReferences<
              _$AppDatabase,
              $DownloadsTableTable,
              DownloadsTableData
            >,
          ),
          DownloadsTableData,
          PrefetchHooks Function()
        > {
  $$DownloadsTableTableTableManager(
    _$AppDatabase db,
    $DownloadsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> course = const Value.absent(),
                Value<String> chapter = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<BigInt> sizeInBytes = const Value.absent(),
                Value<String> downloadedDate = const Value.absent(),
                Value<int> typeIndex = const Value.absent(),
                Value<int> statusIndex = const Value.absent(),
                Value<int> progress = const Value.absent(),
                Value<String?> thumbnailUrl = const Value.absent(),
                Value<String?> duration = const Value.absent(),
                Value<String?> fileType = const Value.absent(),
                Value<String?> contentUrl = const Value.absent(),
                Value<bool> isWatermarked = const Value.absent(),
                Value<String?> taskId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadsTableCompanion(
                id: id,
                title: title,
                course: course,
                chapter: chapter,
                filePath: filePath,
                sizeInBytes: sizeInBytes,
                downloadedDate: downloadedDate,
                typeIndex: typeIndex,
                statusIndex: statusIndex,
                progress: progress,
                thumbnailUrl: thumbnailUrl,
                duration: duration,
                fileType: fileType,
                contentUrl: contentUrl,
                isWatermarked: isWatermarked,
                taskId: taskId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String course,
                required String chapter,
                Value<String?> filePath = const Value.absent(),
                required BigInt sizeInBytes,
                required String downloadedDate,
                required int typeIndex,
                required int statusIndex,
                Value<int> progress = const Value.absent(),
                Value<String?> thumbnailUrl = const Value.absent(),
                Value<String?> duration = const Value.absent(),
                Value<String?> fileType = const Value.absent(),
                Value<String?> contentUrl = const Value.absent(),
                Value<bool> isWatermarked = const Value.absent(),
                Value<String?> taskId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadsTableCompanion.insert(
                id: id,
                title: title,
                course: course,
                chapter: chapter,
                filePath: filePath,
                sizeInBytes: sizeInBytes,
                downloadedDate: downloadedDate,
                typeIndex: typeIndex,
                statusIndex: statusIndex,
                progress: progress,
                thumbnailUrl: thumbnailUrl,
                duration: duration,
                fileType: fileType,
                contentUrl: contentUrl,
                isWatermarked: isWatermarked,
                taskId: taskId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DownloadsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DownloadsTableTable,
      DownloadsTableData,
      $$DownloadsTableTableFilterComposer,
      $$DownloadsTableTableOrderingComposer,
      $$DownloadsTableTableAnnotationComposer,
      $$DownloadsTableTableCreateCompanionBuilder,
      $$DownloadsTableTableUpdateCompanionBuilder,
      (
        DownloadsTableData,
        BaseReferences<_$AppDatabase, $DownloadsTableTable, DownloadsTableData>,
      ),
      DownloadsTableData,
      PrefetchHooks Function()
    >;
typedef $$DoubtsTableTableCreateCompanionBuilder =
    DoubtsTableCompanion Function({
      required String id,
      Value<int?> topicId,
      Value<String?> topicName,
      Value<String?> lessonId,
      required String title,
      required String content,
      required String studentName,
      Value<String?> studentAvatar,
      Value<int?> replyCount,
      required String status,
      required DateTime createdAt,
      Value<String?> createdHumanized,
      Value<String?> attachments,
      Value<String?> queryType,
      Value<int> rowid,
    });
typedef $$DoubtsTableTableUpdateCompanionBuilder =
    DoubtsTableCompanion Function({
      Value<String> id,
      Value<int?> topicId,
      Value<String?> topicName,
      Value<String?> lessonId,
      Value<String> title,
      Value<String> content,
      Value<String> studentName,
      Value<String?> studentAvatar,
      Value<int?> replyCount,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<String?> createdHumanized,
      Value<String?> attachments,
      Value<String?> queryType,
      Value<int> rowid,
    });

class $$DoubtsTableTableFilterComposer
    extends Composer<_$AppDatabase, $DoubtsTableTable> {
  $$DoubtsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topicName => $composableBuilder(
    column: $table.topicName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get studentName => $composableBuilder(
    column: $table.studentName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get studentAvatar => $composableBuilder(
    column: $table.studentAvatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get replyCount => $composableBuilder(
    column: $table.replyCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdHumanized => $composableBuilder(
    column: $table.createdHumanized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attachments => $composableBuilder(
    column: $table.attachments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get queryType => $composableBuilder(
    column: $table.queryType,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DoubtsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DoubtsTableTable> {
  $$DoubtsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get topicId => $composableBuilder(
    column: $table.topicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topicName => $composableBuilder(
    column: $table.topicName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get studentName => $composableBuilder(
    column: $table.studentName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get studentAvatar => $composableBuilder(
    column: $table.studentAvatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get replyCount => $composableBuilder(
    column: $table.replyCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdHumanized => $composableBuilder(
    column: $table.createdHumanized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attachments => $composableBuilder(
    column: $table.attachments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get queryType => $composableBuilder(
    column: $table.queryType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DoubtsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DoubtsTableTable> {
  $$DoubtsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get topicId =>
      $composableBuilder(column: $table.topicId, builder: (column) => column);

  GeneratedColumn<String> get topicName =>
      $composableBuilder(column: $table.topicName, builder: (column) => column);

  GeneratedColumn<String> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get studentName => $composableBuilder(
    column: $table.studentName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get studentAvatar => $composableBuilder(
    column: $table.studentAvatar,
    builder: (column) => column,
  );

  GeneratedColumn<int> get replyCount => $composableBuilder(
    column: $table.replyCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get createdHumanized => $composableBuilder(
    column: $table.createdHumanized,
    builder: (column) => column,
  );

  GeneratedColumn<String> get attachments => $composableBuilder(
    column: $table.attachments,
    builder: (column) => column,
  );

  GeneratedColumn<String> get queryType =>
      $composableBuilder(column: $table.queryType, builder: (column) => column);
}

class $$DoubtsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DoubtsTableTable,
          DoubtsTableData,
          $$DoubtsTableTableFilterComposer,
          $$DoubtsTableTableOrderingComposer,
          $$DoubtsTableTableAnnotationComposer,
          $$DoubtsTableTableCreateCompanionBuilder,
          $$DoubtsTableTableUpdateCompanionBuilder,
          (
            DoubtsTableData,
            BaseReferences<_$AppDatabase, $DoubtsTableTable, DoubtsTableData>,
          ),
          DoubtsTableData,
          PrefetchHooks Function()
        > {
  $$DoubtsTableTableTableManager(_$AppDatabase db, $DoubtsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DoubtsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DoubtsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DoubtsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> topicId = const Value.absent(),
                Value<String?> topicName = const Value.absent(),
                Value<String?> lessonId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> studentName = const Value.absent(),
                Value<String?> studentAvatar = const Value.absent(),
                Value<int?> replyCount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> createdHumanized = const Value.absent(),
                Value<String?> attachments = const Value.absent(),
                Value<String?> queryType = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DoubtsTableCompanion(
                id: id,
                topicId: topicId,
                topicName: topicName,
                lessonId: lessonId,
                title: title,
                content: content,
                studentName: studentName,
                studentAvatar: studentAvatar,
                replyCount: replyCount,
                status: status,
                createdAt: createdAt,
                createdHumanized: createdHumanized,
                attachments: attachments,
                queryType: queryType,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> topicId = const Value.absent(),
                Value<String?> topicName = const Value.absent(),
                Value<String?> lessonId = const Value.absent(),
                required String title,
                required String content,
                required String studentName,
                Value<String?> studentAvatar = const Value.absent(),
                Value<int?> replyCount = const Value.absent(),
                required String status,
                required DateTime createdAt,
                Value<String?> createdHumanized = const Value.absent(),
                Value<String?> attachments = const Value.absent(),
                Value<String?> queryType = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DoubtsTableCompanion.insert(
                id: id,
                topicId: topicId,
                topicName: topicName,
                lessonId: lessonId,
                title: title,
                content: content,
                studentName: studentName,
                studentAvatar: studentAvatar,
                replyCount: replyCount,
                status: status,
                createdAt: createdAt,
                createdHumanized: createdHumanized,
                attachments: attachments,
                queryType: queryType,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DoubtsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DoubtsTableTable,
      DoubtsTableData,
      $$DoubtsTableTableFilterComposer,
      $$DoubtsTableTableOrderingComposer,
      $$DoubtsTableTableAnnotationComposer,
      $$DoubtsTableTableCreateCompanionBuilder,
      $$DoubtsTableTableUpdateCompanionBuilder,
      (
        DoubtsTableData,
        BaseReferences<_$AppDatabase, $DoubtsTableTable, DoubtsTableData>,
      ),
      DoubtsTableData,
      PrefetchHooks Function()
    >;
typedef $$DoubtRepliesTableTableCreateCompanionBuilder =
    DoubtRepliesTableCompanion Function({
      required String id,
      required String doubtId,
      required String content,
      required String authorName,
      Value<String?> authorAvatar,
      Value<bool> isMentor,
      required DateTime createdAt,
      Value<String?> createdHumanized,
      Value<String?> attachments,
      Value<String?> source,
      Value<int> rowid,
    });
typedef $$DoubtRepliesTableTableUpdateCompanionBuilder =
    DoubtRepliesTableCompanion Function({
      Value<String> id,
      Value<String> doubtId,
      Value<String> content,
      Value<String> authorName,
      Value<String?> authorAvatar,
      Value<bool> isMentor,
      Value<DateTime> createdAt,
      Value<String?> createdHumanized,
      Value<String?> attachments,
      Value<String?> source,
      Value<int> rowid,
    });

class $$DoubtRepliesTableTableFilterComposer
    extends Composer<_$AppDatabase, $DoubtRepliesTableTable> {
  $$DoubtRepliesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get doubtId => $composableBuilder(
    column: $table.doubtId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorAvatar => $composableBuilder(
    column: $table.authorAvatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMentor => $composableBuilder(
    column: $table.isMentor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdHumanized => $composableBuilder(
    column: $table.createdHumanized,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attachments => $composableBuilder(
    column: $table.attachments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DoubtRepliesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DoubtRepliesTableTable> {
  $$DoubtRepliesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get doubtId => $composableBuilder(
    column: $table.doubtId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorAvatar => $composableBuilder(
    column: $table.authorAvatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMentor => $composableBuilder(
    column: $table.isMentor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdHumanized => $composableBuilder(
    column: $table.createdHumanized,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attachments => $composableBuilder(
    column: $table.attachments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DoubtRepliesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DoubtRepliesTableTable> {
  $$DoubtRepliesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get doubtId =>
      $composableBuilder(column: $table.doubtId, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get authorName => $composableBuilder(
    column: $table.authorName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get authorAvatar => $composableBuilder(
    column: $table.authorAvatar,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isMentor =>
      $composableBuilder(column: $table.isMentor, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get createdHumanized => $composableBuilder(
    column: $table.createdHumanized,
    builder: (column) => column,
  );

  GeneratedColumn<String> get attachments => $composableBuilder(
    column: $table.attachments,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$DoubtRepliesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DoubtRepliesTableTable,
          DoubtRepliesTableData,
          $$DoubtRepliesTableTableFilterComposer,
          $$DoubtRepliesTableTableOrderingComposer,
          $$DoubtRepliesTableTableAnnotationComposer,
          $$DoubtRepliesTableTableCreateCompanionBuilder,
          $$DoubtRepliesTableTableUpdateCompanionBuilder,
          (
            DoubtRepliesTableData,
            BaseReferences<
              _$AppDatabase,
              $DoubtRepliesTableTable,
              DoubtRepliesTableData
            >,
          ),
          DoubtRepliesTableData,
          PrefetchHooks Function()
        > {
  $$DoubtRepliesTableTableTableManager(
    _$AppDatabase db,
    $DoubtRepliesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DoubtRepliesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DoubtRepliesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DoubtRepliesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> doubtId = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> authorName = const Value.absent(),
                Value<String?> authorAvatar = const Value.absent(),
                Value<bool> isMentor = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> createdHumanized = const Value.absent(),
                Value<String?> attachments = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DoubtRepliesTableCompanion(
                id: id,
                doubtId: doubtId,
                content: content,
                authorName: authorName,
                authorAvatar: authorAvatar,
                isMentor: isMentor,
                createdAt: createdAt,
                createdHumanized: createdHumanized,
                attachments: attachments,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String doubtId,
                required String content,
                required String authorName,
                Value<String?> authorAvatar = const Value.absent(),
                Value<bool> isMentor = const Value.absent(),
                required DateTime createdAt,
                Value<String?> createdHumanized = const Value.absent(),
                Value<String?> attachments = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DoubtRepliesTableCompanion.insert(
                id: id,
                doubtId: doubtId,
                content: content,
                authorName: authorName,
                authorAvatar: authorAvatar,
                isMentor: isMentor,
                createdAt: createdAt,
                createdHumanized: createdHumanized,
                attachments: attachments,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DoubtRepliesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DoubtRepliesTableTable,
      DoubtRepliesTableData,
      $$DoubtRepliesTableTableFilterComposer,
      $$DoubtRepliesTableTableOrderingComposer,
      $$DoubtRepliesTableTableAnnotationComposer,
      $$DoubtRepliesTableTableCreateCompanionBuilder,
      $$DoubtRepliesTableTableUpdateCompanionBuilder,
      (
        DoubtRepliesTableData,
        BaseReferences<
          _$AppDatabase,
          $DoubtRepliesTableTable,
          DoubtRepliesTableData
        >,
      ),
      DoubtRepliesTableData,
      PrefetchHooks Function()
    >;
typedef $$DoubtTopicsTableTableCreateCompanionBuilder =
    DoubtTopicsTableCompanion Function({
      Value<int> id,
      required String title,
      Value<int?> parentId,
      Value<bool> hasChildren,
    });
typedef $$DoubtTopicsTableTableUpdateCompanionBuilder =
    DoubtTopicsTableCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<int?> parentId,
      Value<bool> hasChildren,
    });

class $$DoubtTopicsTableTableFilterComposer
    extends Composer<_$AppDatabase, $DoubtTopicsTableTable> {
  $$DoubtTopicsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasChildren => $composableBuilder(
    column: $table.hasChildren,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DoubtTopicsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DoubtTopicsTableTable> {
  $$DoubtTopicsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasChildren => $composableBuilder(
    column: $table.hasChildren,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DoubtTopicsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DoubtTopicsTableTable> {
  $$DoubtTopicsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<bool> get hasChildren => $composableBuilder(
    column: $table.hasChildren,
    builder: (column) => column,
  );
}

class $$DoubtTopicsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DoubtTopicsTableTable,
          DoubtTopicsTableData,
          $$DoubtTopicsTableTableFilterComposer,
          $$DoubtTopicsTableTableOrderingComposer,
          $$DoubtTopicsTableTableAnnotationComposer,
          $$DoubtTopicsTableTableCreateCompanionBuilder,
          $$DoubtTopicsTableTableUpdateCompanionBuilder,
          (
            DoubtTopicsTableData,
            BaseReferences<
              _$AppDatabase,
              $DoubtTopicsTableTable,
              DoubtTopicsTableData
            >,
          ),
          DoubtTopicsTableData,
          PrefetchHooks Function()
        > {
  $$DoubtTopicsTableTableTableManager(
    _$AppDatabase db,
    $DoubtTopicsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DoubtTopicsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DoubtTopicsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DoubtTopicsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int?> parentId = const Value.absent(),
                Value<bool> hasChildren = const Value.absent(),
              }) => DoubtTopicsTableCompanion(
                id: id,
                title: title,
                parentId: parentId,
                hasChildren: hasChildren,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                Value<int?> parentId = const Value.absent(),
                Value<bool> hasChildren = const Value.absent(),
              }) => DoubtTopicsTableCompanion.insert(
                id: id,
                title: title,
                parentId: parentId,
                hasChildren: hasChildren,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DoubtTopicsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DoubtTopicsTableTable,
      DoubtTopicsTableData,
      $$DoubtTopicsTableTableFilterComposer,
      $$DoubtTopicsTableTableOrderingComposer,
      $$DoubtTopicsTableTableAnnotationComposer,
      $$DoubtTopicsTableTableCreateCompanionBuilder,
      $$DoubtTopicsTableTableUpdateCompanionBuilder,
      (
        DoubtTopicsTableData,
        BaseReferences<
          _$AppDatabase,
          $DoubtTopicsTableTable,
          DoubtTopicsTableData
        >,
      ),
      DoubtTopicsTableData,
      PrefetchHooks Function()
    >;
typedef $$BookmarkFoldersTableTableCreateCompanionBuilder =
    BookmarkFoldersTableCompanion Function({
      Value<int> id,
      required String name,
      Value<int> bookmarksCount,
      Value<int?> userId,
    });
typedef $$BookmarkFoldersTableTableUpdateCompanionBuilder =
    BookmarkFoldersTableCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> bookmarksCount,
      Value<int?> userId,
    });

final class $$BookmarkFoldersTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $BookmarkFoldersTableTable,
          BookmarkFoldersTableData
        > {
  $$BookmarkFoldersTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $BookmarkItemsTableTable,
    List<BookmarkItemsTableData>
  >
  _bookmarkItemsTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.bookmarkItemsTable,
        aliasName: $_aliasNameGenerator(
          db.bookmarkFoldersTable.id,
          db.bookmarkItemsTable.folderId,
        ),
      );

  $$BookmarkItemsTableTableProcessedTableManager get bookmarkItemsTableRefs {
    final manager = $$BookmarkItemsTableTableTableManager(
      $_db,
      $_db.bookmarkItemsTable,
    ).filter((f) => f.folderId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _bookmarkItemsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BookmarkFoldersTableTableFilterComposer
    extends Composer<_$AppDatabase, $BookmarkFoldersTableTable> {
  $$BookmarkFoldersTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bookmarksCount => $composableBuilder(
    column: $table.bookmarksCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> bookmarkItemsTableRefs(
    Expression<bool> Function($$BookmarkItemsTableTableFilterComposer f) f,
  ) {
    final $$BookmarkItemsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookmarkItemsTable,
      getReferencedColumn: (t) => t.folderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarkItemsTableTableFilterComposer(
            $db: $db,
            $table: $db.bookmarkItemsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BookmarkFoldersTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BookmarkFoldersTableTable> {
  $$BookmarkFoldersTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bookmarksCount => $composableBuilder(
    column: $table.bookmarksCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookmarkFoldersTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookmarkFoldersTableTable> {
  $$BookmarkFoldersTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get bookmarksCount => $composableBuilder(
    column: $table.bookmarksCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  Expression<T> bookmarkItemsTableRefs<T extends Object>(
    Expression<T> Function($$BookmarkItemsTableTableAnnotationComposer a) f,
  ) {
    final $$BookmarkItemsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.bookmarkItemsTable,
          getReferencedColumn: (t) => t.folderId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BookmarkItemsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.bookmarkItemsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$BookmarkFoldersTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookmarkFoldersTableTable,
          BookmarkFoldersTableData,
          $$BookmarkFoldersTableTableFilterComposer,
          $$BookmarkFoldersTableTableOrderingComposer,
          $$BookmarkFoldersTableTableAnnotationComposer,
          $$BookmarkFoldersTableTableCreateCompanionBuilder,
          $$BookmarkFoldersTableTableUpdateCompanionBuilder,
          (BookmarkFoldersTableData, $$BookmarkFoldersTableTableReferences),
          BookmarkFoldersTableData,
          PrefetchHooks Function({bool bookmarkItemsTableRefs})
        > {
  $$BookmarkFoldersTableTableTableManager(
    _$AppDatabase db,
    $BookmarkFoldersTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarkFoldersTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarkFoldersTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BookmarkFoldersTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> bookmarksCount = const Value.absent(),
                Value<int?> userId = const Value.absent(),
              }) => BookmarkFoldersTableCompanion(
                id: id,
                name: name,
                bookmarksCount: bookmarksCount,
                userId: userId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int> bookmarksCount = const Value.absent(),
                Value<int?> userId = const Value.absent(),
              }) => BookmarkFoldersTableCompanion.insert(
                id: id,
                name: name,
                bookmarksCount: bookmarksCount,
                userId: userId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BookmarkFoldersTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookmarkItemsTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (bookmarkItemsTableRefs) db.bookmarkItemsTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (bookmarkItemsTableRefs)
                    await $_getPrefetchedData<
                      BookmarkFoldersTableData,
                      $BookmarkFoldersTableTable,
                      BookmarkItemsTableData
                    >(
                      currentTable: table,
                      referencedTable: $$BookmarkFoldersTableTableReferences
                          ._bookmarkItemsTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$BookmarkFoldersTableTableReferences(
                            db,
                            table,
                            p0,
                          ).bookmarkItemsTableRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.folderId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$BookmarkFoldersTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookmarkFoldersTableTable,
      BookmarkFoldersTableData,
      $$BookmarkFoldersTableTableFilterComposer,
      $$BookmarkFoldersTableTableOrderingComposer,
      $$BookmarkFoldersTableTableAnnotationComposer,
      $$BookmarkFoldersTableTableCreateCompanionBuilder,
      $$BookmarkFoldersTableTableUpdateCompanionBuilder,
      (BookmarkFoldersTableData, $$BookmarkFoldersTableTableReferences),
      BookmarkFoldersTableData,
      PrefetchHooks Function({bool bookmarkItemsTableRefs})
    >;
typedef $$BookmarkItemsTableTableCreateCompanionBuilder =
    BookmarkItemsTableCompanion Function({
      Value<int> id,
      Value<int?> folderId,
      Value<String?> folderName,
      required int lessonId,
      Value<String?> bookmarkType,
      Value<String?> title,
      Value<String?> chapterName,
      Value<String?> slug,
      Value<bool> isForumPost,
      Value<DateTime?> created,
      Value<int?> attemptId,
    });
typedef $$BookmarkItemsTableTableUpdateCompanionBuilder =
    BookmarkItemsTableCompanion Function({
      Value<int> id,
      Value<int?> folderId,
      Value<String?> folderName,
      Value<int> lessonId,
      Value<String?> bookmarkType,
      Value<String?> title,
      Value<String?> chapterName,
      Value<String?> slug,
      Value<bool> isForumPost,
      Value<DateTime?> created,
      Value<int?> attemptId,
    });

final class $$BookmarkItemsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $BookmarkItemsTableTable,
          BookmarkItemsTableData
        > {
  $$BookmarkItemsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BookmarkFoldersTableTable _folderIdTable(_$AppDatabase db) =>
      db.bookmarkFoldersTable.createAlias(
        $_aliasNameGenerator(
          db.bookmarkItemsTable.folderId,
          db.bookmarkFoldersTable.id,
        ),
      );

  $$BookmarkFoldersTableTableProcessedTableManager? get folderId {
    final $_column = $_itemColumn<int>('folder_id');
    if ($_column == null) return null;
    final manager = $$BookmarkFoldersTableTableTableManager(
      $_db,
      $_db.bookmarkFoldersTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_folderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BookmarkItemsTableTableFilterComposer
    extends Composer<_$AppDatabase, $BookmarkItemsTableTable> {
  $$BookmarkItemsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderName => $composableBuilder(
    column: $table.folderName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookmarkType => $composableBuilder(
    column: $table.bookmarkType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterName => $composableBuilder(
    column: $table.chapterName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isForumPost => $composableBuilder(
    column: $table.isForumPost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attemptId => $composableBuilder(
    column: $table.attemptId,
    builder: (column) => ColumnFilters(column),
  );

  $$BookmarkFoldersTableTableFilterComposer get folderId {
    final $$BookmarkFoldersTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.bookmarkFoldersTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarkFoldersTableTableFilterComposer(
            $db: $db,
            $table: $db.bookmarkFoldersTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarkItemsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $BookmarkItemsTableTable> {
  $$BookmarkItemsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderName => $composableBuilder(
    column: $table.folderName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookmarkType => $composableBuilder(
    column: $table.bookmarkType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterName => $composableBuilder(
    column: $table.chapterName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isForumPost => $composableBuilder(
    column: $table.isForumPost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attemptId => $composableBuilder(
    column: $table.attemptId,
    builder: (column) => ColumnOrderings(column),
  );

  $$BookmarkFoldersTableTableOrderingComposer get folderId {
    final $$BookmarkFoldersTableTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.folderId,
          referencedTable: $db.bookmarkFoldersTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BookmarkFoldersTableTableOrderingComposer(
                $db: $db,
                $table: $db.bookmarkFoldersTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$BookmarkItemsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookmarkItemsTableTable> {
  $$BookmarkItemsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get folderName => $composableBuilder(
    column: $table.folderName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<String> get bookmarkType => $composableBuilder(
    column: $table.bookmarkType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get chapterName => $composableBuilder(
    column: $table.chapterName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<bool> get isForumPost => $composableBuilder(
    column: $table.isForumPost,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get created =>
      $composableBuilder(column: $table.created, builder: (column) => column);

  GeneratedColumn<int> get attemptId =>
      $composableBuilder(column: $table.attemptId, builder: (column) => column);

  $$BookmarkFoldersTableTableAnnotationComposer get folderId {
    final $$BookmarkFoldersTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.folderId,
          referencedTable: $db.bookmarkFoldersTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BookmarkFoldersTableTableAnnotationComposer(
                $db: $db,
                $table: $db.bookmarkFoldersTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$BookmarkItemsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookmarkItemsTableTable,
          BookmarkItemsTableData,
          $$BookmarkItemsTableTableFilterComposer,
          $$BookmarkItemsTableTableOrderingComposer,
          $$BookmarkItemsTableTableAnnotationComposer,
          $$BookmarkItemsTableTableCreateCompanionBuilder,
          $$BookmarkItemsTableTableUpdateCompanionBuilder,
          (BookmarkItemsTableData, $$BookmarkItemsTableTableReferences),
          BookmarkItemsTableData,
          PrefetchHooks Function({bool folderId})
        > {
  $$BookmarkItemsTableTableTableManager(
    _$AppDatabase db,
    $BookmarkItemsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarkItemsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarkItemsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarkItemsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> folderId = const Value.absent(),
                Value<String?> folderName = const Value.absent(),
                Value<int> lessonId = const Value.absent(),
                Value<String?> bookmarkType = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> chapterName = const Value.absent(),
                Value<String?> slug = const Value.absent(),
                Value<bool> isForumPost = const Value.absent(),
                Value<DateTime?> created = const Value.absent(),
                Value<int?> attemptId = const Value.absent(),
              }) => BookmarkItemsTableCompanion(
                id: id,
                folderId: folderId,
                folderName: folderName,
                lessonId: lessonId,
                bookmarkType: bookmarkType,
                title: title,
                chapterName: chapterName,
                slug: slug,
                isForumPost: isForumPost,
                created: created,
                attemptId: attemptId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> folderId = const Value.absent(),
                Value<String?> folderName = const Value.absent(),
                required int lessonId,
                Value<String?> bookmarkType = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> chapterName = const Value.absent(),
                Value<String?> slug = const Value.absent(),
                Value<bool> isForumPost = const Value.absent(),
                Value<DateTime?> created = const Value.absent(),
                Value<int?> attemptId = const Value.absent(),
              }) => BookmarkItemsTableCompanion.insert(
                id: id,
                folderId: folderId,
                folderName: folderName,
                lessonId: lessonId,
                bookmarkType: bookmarkType,
                title: title,
                chapterName: chapterName,
                slug: slug,
                isForumPost: isForumPost,
                created: created,
                attemptId: attemptId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BookmarkItemsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({folderId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (folderId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.folderId,
                                referencedTable:
                                    $$BookmarkItemsTableTableReferences
                                        ._folderIdTable(db),
                                referencedColumn:
                                    $$BookmarkItemsTableTableReferences
                                        ._folderIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BookmarkItemsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookmarkItemsTableTable,
      BookmarkItemsTableData,
      $$BookmarkItemsTableTableFilterComposer,
      $$BookmarkItemsTableTableOrderingComposer,
      $$BookmarkItemsTableTableAnnotationComposer,
      $$BookmarkItemsTableTableCreateCompanionBuilder,
      $$BookmarkItemsTableTableUpdateCompanionBuilder,
      (BookmarkItemsTableData, $$BookmarkItemsTableTableReferences),
      BookmarkItemsTableData,
      PrefetchHooks Function({bool folderId})
    >;
typedef $$PostCategoriesTableTableCreateCompanionBuilder =
    PostCategoriesTableCompanion Function({
      Value<int> id,
      required String name,
      required int displayOrder,
      required String color,
      required String slug,
      required bool isStarred,
    });
typedef $$PostCategoriesTableTableUpdateCompanionBuilder =
    PostCategoriesTableCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> displayOrder,
      Value<String> color,
      Value<String> slug,
      Value<bool> isStarred,
    });

class $$PostCategoriesTableTableFilterComposer
    extends Composer<_$AppDatabase, $PostCategoriesTableTable> {
  $$PostCategoriesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isStarred => $composableBuilder(
    column: $table.isStarred,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PostCategoriesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PostCategoriesTableTable> {
  $$PostCategoriesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isStarred => $composableBuilder(
    column: $table.isStarred,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PostCategoriesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PostCategoriesTableTable> {
  $$PostCategoriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get displayOrder => $composableBuilder(
    column: $table.displayOrder,
    builder: (column) => column,
  );

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<bool> get isStarred =>
      $composableBuilder(column: $table.isStarred, builder: (column) => column);
}

class $$PostCategoriesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PostCategoriesTableTable,
          PostCategoryData,
          $$PostCategoriesTableTableFilterComposer,
          $$PostCategoriesTableTableOrderingComposer,
          $$PostCategoriesTableTableAnnotationComposer,
          $$PostCategoriesTableTableCreateCompanionBuilder,
          $$PostCategoriesTableTableUpdateCompanionBuilder,
          (
            PostCategoryData,
            BaseReferences<
              _$AppDatabase,
              $PostCategoriesTableTable,
              PostCategoryData
            >,
          ),
          PostCategoryData,
          PrefetchHooks Function()
        > {
  $$PostCategoriesTableTableTableManager(
    _$AppDatabase db,
    $PostCategoriesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PostCategoriesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PostCategoriesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PostCategoriesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> displayOrder = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<bool> isStarred = const Value.absent(),
              }) => PostCategoriesTableCompanion(
                id: id,
                name: name,
                displayOrder: displayOrder,
                color: color,
                slug: slug,
                isStarred: isStarred,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int displayOrder,
                required String color,
                required String slug,
                required bool isStarred,
              }) => PostCategoriesTableCompanion.insert(
                id: id,
                name: name,
                displayOrder: displayOrder,
                color: color,
                slug: slug,
                isStarred: isStarred,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PostCategoriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PostCategoriesTableTable,
      PostCategoryData,
      $$PostCategoriesTableTableFilterComposer,
      $$PostCategoriesTableTableOrderingComposer,
      $$PostCategoriesTableTableAnnotationComposer,
      $$PostCategoriesTableTableCreateCompanionBuilder,
      $$PostCategoriesTableTableUpdateCompanionBuilder,
      (
        PostCategoryData,
        BaseReferences<
          _$AppDatabase,
          $PostCategoriesTableTable,
          PostCategoryData
        >,
      ),
      PostCategoryData,
      PrefetchHooks Function()
    >;
typedef $$PostsTableTableCreateCompanionBuilder =
    PostsTableCompanion Function({
      Value<int> id,
      required String slug,
      required String title,
      Value<int?> categoryId,
      Value<String?> categoryName,
      required String shortLink,
      required String summary,
      required String contentHtml,
      Value<String?> coverImage,
      required String publishedDate,
      Value<String?> webUrl,
      required bool allowComments,
    });
typedef $$PostsTableTableUpdateCompanionBuilder =
    PostsTableCompanion Function({
      Value<int> id,
      Value<String> slug,
      Value<String> title,
      Value<int?> categoryId,
      Value<String?> categoryName,
      Value<String> shortLink,
      Value<String> summary,
      Value<String> contentHtml,
      Value<String?> coverImage,
      Value<String> publishedDate,
      Value<String?> webUrl,
      Value<bool> allowComments,
    });

class $$PostsTableTableFilterComposer
    extends Composer<_$AppDatabase, $PostsTableTable> {
  $$PostsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortLink => $composableBuilder(
    column: $table.shortLink,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHtml => $composableBuilder(
    column: $table.contentHtml,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverImage => $composableBuilder(
    column: $table.coverImage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publishedDate => $composableBuilder(
    column: $table.publishedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get webUrl => $composableBuilder(
    column: $table.webUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get allowComments => $composableBuilder(
    column: $table.allowComments,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PostsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PostsTableTable> {
  $$PostsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortLink => $composableBuilder(
    column: $table.shortLink,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHtml => $composableBuilder(
    column: $table.contentHtml,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverImage => $composableBuilder(
    column: $table.coverImage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publishedDate => $composableBuilder(
    column: $table.publishedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get webUrl => $composableBuilder(
    column: $table.webUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get allowComments => $composableBuilder(
    column: $table.allowComments,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PostsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PostsTableTable> {
  $$PostsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoryName => $composableBuilder(
    column: $table.categoryName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shortLink =>
      $composableBuilder(column: $table.shortLink, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get contentHtml => $composableBuilder(
    column: $table.contentHtml,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverImage => $composableBuilder(
    column: $table.coverImage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get publishedDate => $composableBuilder(
    column: $table.publishedDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get webUrl =>
      $composableBuilder(column: $table.webUrl, builder: (column) => column);

  GeneratedColumn<bool> get allowComments => $composableBuilder(
    column: $table.allowComments,
    builder: (column) => column,
  );
}

class $$PostsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PostsTableTable,
          PostData,
          $$PostsTableTableFilterComposer,
          $$PostsTableTableOrderingComposer,
          $$PostsTableTableAnnotationComposer,
          $$PostsTableTableCreateCompanionBuilder,
          $$PostsTableTableUpdateCompanionBuilder,
          (PostData, BaseReferences<_$AppDatabase, $PostsTableTable, PostData>),
          PostData,
          PrefetchHooks Function()
        > {
  $$PostsTableTableTableManager(_$AppDatabase db, $PostsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PostsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PostsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PostsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<String?> categoryName = const Value.absent(),
                Value<String> shortLink = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String> contentHtml = const Value.absent(),
                Value<String?> coverImage = const Value.absent(),
                Value<String> publishedDate = const Value.absent(),
                Value<String?> webUrl = const Value.absent(),
                Value<bool> allowComments = const Value.absent(),
              }) => PostsTableCompanion(
                id: id,
                slug: slug,
                title: title,
                categoryId: categoryId,
                categoryName: categoryName,
                shortLink: shortLink,
                summary: summary,
                contentHtml: contentHtml,
                coverImage: coverImage,
                publishedDate: publishedDate,
                webUrl: webUrl,
                allowComments: allowComments,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String slug,
                required String title,
                Value<int?> categoryId = const Value.absent(),
                Value<String?> categoryName = const Value.absent(),
                required String shortLink,
                required String summary,
                required String contentHtml,
                Value<String?> coverImage = const Value.absent(),
                required String publishedDate,
                Value<String?> webUrl = const Value.absent(),
                required bool allowComments,
              }) => PostsTableCompanion.insert(
                id: id,
                slug: slug,
                title: title,
                categoryId: categoryId,
                categoryName: categoryName,
                shortLink: shortLink,
                summary: summary,
                contentHtml: contentHtml,
                coverImage: coverImage,
                publishedDate: publishedDate,
                webUrl: webUrl,
                allowComments: allowComments,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PostsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PostsTableTable,
      PostData,
      $$PostsTableTableFilterComposer,
      $$PostsTableTableOrderingComposer,
      $$PostsTableTableAnnotationComposer,
      $$PostsTableTableCreateCompanionBuilder,
      $$PostsTableTableUpdateCompanionBuilder,
      (PostData, BaseReferences<_$AppDatabase, $PostsTableTable, PostData>),
      PostData,
      PrefetchHooks Function()
    >;
typedef $$SubjectAnalyticsTableTableCreateCompanionBuilder =
    SubjectAnalyticsTableCompanion Function({
      Value<int> id,
      required String name,
      required int totalQuestionCount,
      required int correctAnswerCount,
      required int incorrectAnswerCount,
      required int unansweredCount,
      required double correctPercentage,
      Value<int?> parentId,
      Value<bool> isLeaf,
    });
typedef $$SubjectAnalyticsTableTableUpdateCompanionBuilder =
    SubjectAnalyticsTableCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> totalQuestionCount,
      Value<int> correctAnswerCount,
      Value<int> incorrectAnswerCount,
      Value<int> unansweredCount,
      Value<double> correctPercentage,
      Value<int?> parentId,
      Value<bool> isLeaf,
    });

class $$SubjectAnalyticsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SubjectAnalyticsTableTable> {
  $$SubjectAnalyticsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalQuestionCount => $composableBuilder(
    column: $table.totalQuestionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctAnswerCount => $composableBuilder(
    column: $table.correctAnswerCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get incorrectAnswerCount => $composableBuilder(
    column: $table.incorrectAnswerCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unansweredCount => $composableBuilder(
    column: $table.unansweredCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get correctPercentage => $composableBuilder(
    column: $table.correctPercentage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLeaf => $composableBuilder(
    column: $table.isLeaf,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SubjectAnalyticsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SubjectAnalyticsTableTable> {
  $$SubjectAnalyticsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalQuestionCount => $composableBuilder(
    column: $table.totalQuestionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctAnswerCount => $composableBuilder(
    column: $table.correctAnswerCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get incorrectAnswerCount => $composableBuilder(
    column: $table.incorrectAnswerCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unansweredCount => $composableBuilder(
    column: $table.unansweredCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get correctPercentage => $composableBuilder(
    column: $table.correctPercentage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLeaf => $composableBuilder(
    column: $table.isLeaf,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SubjectAnalyticsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubjectAnalyticsTableTable> {
  $$SubjectAnalyticsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get totalQuestionCount => $composableBuilder(
    column: $table.totalQuestionCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctAnswerCount => $composableBuilder(
    column: $table.correctAnswerCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get incorrectAnswerCount => $composableBuilder(
    column: $table.incorrectAnswerCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unansweredCount => $composableBuilder(
    column: $table.unansweredCount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get correctPercentage => $composableBuilder(
    column: $table.correctPercentage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<bool> get isLeaf =>
      $composableBuilder(column: $table.isLeaf, builder: (column) => column);
}

class $$SubjectAnalyticsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubjectAnalyticsTableTable,
          SubjectAnalyticsData,
          $$SubjectAnalyticsTableTableFilterComposer,
          $$SubjectAnalyticsTableTableOrderingComposer,
          $$SubjectAnalyticsTableTableAnnotationComposer,
          $$SubjectAnalyticsTableTableCreateCompanionBuilder,
          $$SubjectAnalyticsTableTableUpdateCompanionBuilder,
          (
            SubjectAnalyticsData,
            BaseReferences<
              _$AppDatabase,
              $SubjectAnalyticsTableTable,
              SubjectAnalyticsData
            >,
          ),
          SubjectAnalyticsData,
          PrefetchHooks Function()
        > {
  $$SubjectAnalyticsTableTableTableManager(
    _$AppDatabase db,
    $SubjectAnalyticsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubjectAnalyticsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$SubjectAnalyticsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SubjectAnalyticsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> totalQuestionCount = const Value.absent(),
                Value<int> correctAnswerCount = const Value.absent(),
                Value<int> incorrectAnswerCount = const Value.absent(),
                Value<int> unansweredCount = const Value.absent(),
                Value<double> correctPercentage = const Value.absent(),
                Value<int?> parentId = const Value.absent(),
                Value<bool> isLeaf = const Value.absent(),
              }) => SubjectAnalyticsTableCompanion(
                id: id,
                name: name,
                totalQuestionCount: totalQuestionCount,
                correctAnswerCount: correctAnswerCount,
                incorrectAnswerCount: incorrectAnswerCount,
                unansweredCount: unansweredCount,
                correctPercentage: correctPercentage,
                parentId: parentId,
                isLeaf: isLeaf,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int totalQuestionCount,
                required int correctAnswerCount,
                required int incorrectAnswerCount,
                required int unansweredCount,
                required double correctPercentage,
                Value<int?> parentId = const Value.absent(),
                Value<bool> isLeaf = const Value.absent(),
              }) => SubjectAnalyticsTableCompanion.insert(
                id: id,
                name: name,
                totalQuestionCount: totalQuestionCount,
                correctAnswerCount: correctAnswerCount,
                incorrectAnswerCount: incorrectAnswerCount,
                unansweredCount: unansweredCount,
                correctPercentage: correctPercentage,
                parentId: parentId,
                isLeaf: isLeaf,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SubjectAnalyticsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubjectAnalyticsTableTable,
      SubjectAnalyticsData,
      $$SubjectAnalyticsTableTableFilterComposer,
      $$SubjectAnalyticsTableTableOrderingComposer,
      $$SubjectAnalyticsTableTableAnnotationComposer,
      $$SubjectAnalyticsTableTableCreateCompanionBuilder,
      $$SubjectAnalyticsTableTableUpdateCompanionBuilder,
      (
        SubjectAnalyticsData,
        BaseReferences<
          _$AppDatabase,
          $SubjectAnalyticsTableTable,
          SubjectAnalyticsData
        >,
      ),
      SubjectAnalyticsData,
      PrefetchHooks Function()
    >;
typedef $$OfflineExamDownloadsTableTableCreateCompanionBuilder =
    OfflineExamDownloadsTableCompanion Function({
      Value<int> id,
      required String contentId,
      required String examId,
      required String title,
      required String duration,
      required int questionCount,
      Value<String?> markPerQuestion,
      Value<bool?> enableExplicitSkipOption,
      required String questionsJson,
      required DateTime downloadedAt,
      Value<DateTime?> startedAt,
      Value<DateTime?> completedAt,
      Value<String> status,
      Value<int> elapsedSeconds,
      Value<DateTime?> syncedAt,
    });
typedef $$OfflineExamDownloadsTableTableUpdateCompanionBuilder =
    OfflineExamDownloadsTableCompanion Function({
      Value<int> id,
      Value<String> contentId,
      Value<String> examId,
      Value<String> title,
      Value<String> duration,
      Value<int> questionCount,
      Value<String?> markPerQuestion,
      Value<bool?> enableExplicitSkipOption,
      Value<String> questionsJson,
      Value<DateTime> downloadedAt,
      Value<DateTime?> startedAt,
      Value<DateTime?> completedAt,
      Value<String> status,
      Value<int> elapsedSeconds,
      Value<DateTime?> syncedAt,
    });

final class $$OfflineExamDownloadsTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $OfflineExamDownloadsTableTable,
          OfflineExamDownloadsTableData
        > {
  $$OfflineExamDownloadsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $OfflineExamAnswersTableTable,
    List<OfflineExamAnswersTableData>
  >
  _offlineExamAnswersTableRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.offlineExamAnswersTable,
        aliasName: $_aliasNameGenerator(
          db.offlineExamDownloadsTable.id,
          db.offlineExamAnswersTable.downloadId,
        ),
      );

  $$OfflineExamAnswersTableTableProcessedTableManager
  get offlineExamAnswersTableRefs {
    final manager = $$OfflineExamAnswersTableTableTableManager(
      $_db,
      $_db.offlineExamAnswersTable,
    ).filter((f) => f.downloadId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _offlineExamAnswersTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OfflineExamDownloadsTableTableFilterComposer
    extends Composer<_$AppDatabase, $OfflineExamDownloadsTableTable> {
  $$OfflineExamDownloadsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentId => $composableBuilder(
    column: $table.contentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get examId => $composableBuilder(
    column: $table.examId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get duration => $composableBuilder(
    column: $table.duration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get markPerQuestion => $composableBuilder(
    column: $table.markPerQuestion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enableExplicitSkipOption => $composableBuilder(
    column: $table.enableExplicitSkipOption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionsJson => $composableBuilder(
    column: $table.questionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedSeconds => $composableBuilder(
    column: $table.elapsedSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> offlineExamAnswersTableRefs(
    Expression<bool> Function($$OfflineExamAnswersTableTableFilterComposer f) f,
  ) {
    final $$OfflineExamAnswersTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.offlineExamAnswersTable,
          getReferencedColumn: (t) => t.downloadId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$OfflineExamAnswersTableTableFilterComposer(
                $db: $db,
                $table: $db.offlineExamAnswersTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$OfflineExamDownloadsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $OfflineExamDownloadsTableTable> {
  $$OfflineExamDownloadsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentId => $composableBuilder(
    column: $table.contentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get examId => $composableBuilder(
    column: $table.examId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get duration => $composableBuilder(
    column: $table.duration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get markPerQuestion => $composableBuilder(
    column: $table.markPerQuestion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enableExplicitSkipOption => $composableBuilder(
    column: $table.enableExplicitSkipOption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionsJson => $composableBuilder(
    column: $table.questionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedSeconds => $composableBuilder(
    column: $table.elapsedSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OfflineExamDownloadsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $OfflineExamDownloadsTableTable> {
  $$OfflineExamDownloadsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contentId =>
      $composableBuilder(column: $table.contentId, builder: (column) => column);

  GeneratedColumn<String> get examId =>
      $composableBuilder(column: $table.examId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get duration =>
      $composableBuilder(column: $table.duration, builder: (column) => column);

  GeneratedColumn<int> get questionCount => $composableBuilder(
    column: $table.questionCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get markPerQuestion => $composableBuilder(
    column: $table.markPerQuestion,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enableExplicitSkipOption => $composableBuilder(
    column: $table.enableExplicitSkipOption,
    builder: (column) => column,
  );

  GeneratedColumn<String> get questionsJson => $composableBuilder(
    column: $table.questionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get elapsedSeconds => $composableBuilder(
    column: $table.elapsedSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  Expression<T> offlineExamAnswersTableRefs<T extends Object>(
    Expression<T> Function($$OfflineExamAnswersTableTableAnnotationComposer a)
    f,
  ) {
    final $$OfflineExamAnswersTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.offlineExamAnswersTable,
          getReferencedColumn: (t) => t.downloadId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$OfflineExamAnswersTableTableAnnotationComposer(
                $db: $db,
                $table: $db.offlineExamAnswersTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$OfflineExamDownloadsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OfflineExamDownloadsTableTable,
          OfflineExamDownloadsTableData,
          $$OfflineExamDownloadsTableTableFilterComposer,
          $$OfflineExamDownloadsTableTableOrderingComposer,
          $$OfflineExamDownloadsTableTableAnnotationComposer,
          $$OfflineExamDownloadsTableTableCreateCompanionBuilder,
          $$OfflineExamDownloadsTableTableUpdateCompanionBuilder,
          (
            OfflineExamDownloadsTableData,
            $$OfflineExamDownloadsTableTableReferences,
          ),
          OfflineExamDownloadsTableData,
          PrefetchHooks Function({bool offlineExamAnswersTableRefs})
        > {
  $$OfflineExamDownloadsTableTableTableManager(
    _$AppDatabase db,
    $OfflineExamDownloadsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OfflineExamDownloadsTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$OfflineExamDownloadsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$OfflineExamDownloadsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> contentId = const Value.absent(),
                Value<String> examId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> duration = const Value.absent(),
                Value<int> questionCount = const Value.absent(),
                Value<String?> markPerQuestion = const Value.absent(),
                Value<bool?> enableExplicitSkipOption = const Value.absent(),
                Value<String> questionsJson = const Value.absent(),
                Value<DateTime> downloadedAt = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> elapsedSeconds = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
              }) => OfflineExamDownloadsTableCompanion(
                id: id,
                contentId: contentId,
                examId: examId,
                title: title,
                duration: duration,
                questionCount: questionCount,
                markPerQuestion: markPerQuestion,
                enableExplicitSkipOption: enableExplicitSkipOption,
                questionsJson: questionsJson,
                downloadedAt: downloadedAt,
                startedAt: startedAt,
                completedAt: completedAt,
                status: status,
                elapsedSeconds: elapsedSeconds,
                syncedAt: syncedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String contentId,
                required String examId,
                required String title,
                required String duration,
                required int questionCount,
                Value<String?> markPerQuestion = const Value.absent(),
                Value<bool?> enableExplicitSkipOption = const Value.absent(),
                required String questionsJson,
                required DateTime downloadedAt,
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> elapsedSeconds = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
              }) => OfflineExamDownloadsTableCompanion.insert(
                id: id,
                contentId: contentId,
                examId: examId,
                title: title,
                duration: duration,
                questionCount: questionCount,
                markPerQuestion: markPerQuestion,
                enableExplicitSkipOption: enableExplicitSkipOption,
                questionsJson: questionsJson,
                downloadedAt: downloadedAt,
                startedAt: startedAt,
                completedAt: completedAt,
                status: status,
                elapsedSeconds: elapsedSeconds,
                syncedAt: syncedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$OfflineExamDownloadsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({offlineExamAnswersTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (offlineExamAnswersTableRefs) db.offlineExamAnswersTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (offlineExamAnswersTableRefs)
                    await $_getPrefetchedData<
                      OfflineExamDownloadsTableData,
                      $OfflineExamDownloadsTableTable,
                      OfflineExamAnswersTableData
                    >(
                      currentTable: table,
                      referencedTable:
                          $$OfflineExamDownloadsTableTableReferences
                              ._offlineExamAnswersTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$OfflineExamDownloadsTableTableReferences(
                            db,
                            table,
                            p0,
                          ).offlineExamAnswersTableRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.downloadId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$OfflineExamDownloadsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OfflineExamDownloadsTableTable,
      OfflineExamDownloadsTableData,
      $$OfflineExamDownloadsTableTableFilterComposer,
      $$OfflineExamDownloadsTableTableOrderingComposer,
      $$OfflineExamDownloadsTableTableAnnotationComposer,
      $$OfflineExamDownloadsTableTableCreateCompanionBuilder,
      $$OfflineExamDownloadsTableTableUpdateCompanionBuilder,
      (
        OfflineExamDownloadsTableData,
        $$OfflineExamDownloadsTableTableReferences,
      ),
      OfflineExamDownloadsTableData,
      PrefetchHooks Function({bool offlineExamAnswersTableRefs})
    >;
typedef $$OfflineExamAnswersTableTableCreateCompanionBuilder =
    OfflineExamAnswersTableCompanion Function({
      Value<int> id,
      required int downloadId,
      required String questionId,
      Value<String?> selectedChoices,
      Value<String?> shortAnswer,
      Value<bool> review,
      Value<bool?> explicitlySkipped,
      required DateTime savedAt,
      Value<String?> unSyncedFiles,
    });
typedef $$OfflineExamAnswersTableTableUpdateCompanionBuilder =
    OfflineExamAnswersTableCompanion Function({
      Value<int> id,
      Value<int> downloadId,
      Value<String> questionId,
      Value<String?> selectedChoices,
      Value<String?> shortAnswer,
      Value<bool> review,
      Value<bool?> explicitlySkipped,
      Value<DateTime> savedAt,
      Value<String?> unSyncedFiles,
    });

final class $$OfflineExamAnswersTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $OfflineExamAnswersTableTable,
          OfflineExamAnswersTableData
        > {
  $$OfflineExamAnswersTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $OfflineExamDownloadsTableTable _downloadIdTable(_$AppDatabase db) =>
      db.offlineExamDownloadsTable.createAlias(
        $_aliasNameGenerator(
          db.offlineExamAnswersTable.downloadId,
          db.offlineExamDownloadsTable.id,
        ),
      );

  $$OfflineExamDownloadsTableTableProcessedTableManager get downloadId {
    final $_column = $_itemColumn<int>('download_id')!;

    final manager = $$OfflineExamDownloadsTableTableTableManager(
      $_db,
      $_db.offlineExamDownloadsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_downloadIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OfflineExamAnswersTableTableFilterComposer
    extends Composer<_$AppDatabase, $OfflineExamAnswersTableTable> {
  $$OfflineExamAnswersTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedChoices => $composableBuilder(
    column: $table.selectedChoices,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shortAnswer => $composableBuilder(
    column: $table.shortAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get review => $composableBuilder(
    column: $table.review,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get explicitlySkipped => $composableBuilder(
    column: $table.explicitlySkipped,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unSyncedFiles => $composableBuilder(
    column: $table.unSyncedFiles,
    builder: (column) => ColumnFilters(column),
  );

  $$OfflineExamDownloadsTableTableFilterComposer get downloadId {
    final $$OfflineExamDownloadsTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.downloadId,
          referencedTable: $db.offlineExamDownloadsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$OfflineExamDownloadsTableTableFilterComposer(
                $db: $db,
                $table: $db.offlineExamDownloadsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$OfflineExamAnswersTableTableOrderingComposer
    extends Composer<_$AppDatabase, $OfflineExamAnswersTableTable> {
  $$OfflineExamAnswersTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedChoices => $composableBuilder(
    column: $table.selectedChoices,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shortAnswer => $composableBuilder(
    column: $table.shortAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get review => $composableBuilder(
    column: $table.review,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get explicitlySkipped => $composableBuilder(
    column: $table.explicitlySkipped,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unSyncedFiles => $composableBuilder(
    column: $table.unSyncedFiles,
    builder: (column) => ColumnOrderings(column),
  );

  $$OfflineExamDownloadsTableTableOrderingComposer get downloadId {
    final $$OfflineExamDownloadsTableTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.downloadId,
          referencedTable: $db.offlineExamDownloadsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$OfflineExamDownloadsTableTableOrderingComposer(
                $db: $db,
                $table: $db.offlineExamDownloadsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$OfflineExamAnswersTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $OfflineExamAnswersTableTable> {
  $$OfflineExamAnswersTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get questionId => $composableBuilder(
    column: $table.questionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get selectedChoices => $composableBuilder(
    column: $table.selectedChoices,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shortAnswer => $composableBuilder(
    column: $table.shortAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get review =>
      $composableBuilder(column: $table.review, builder: (column) => column);

  GeneratedColumn<bool> get explicitlySkipped => $composableBuilder(
    column: $table.explicitlySkipped,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);

  GeneratedColumn<String> get unSyncedFiles => $composableBuilder(
    column: $table.unSyncedFiles,
    builder: (column) => column,
  );

  $$OfflineExamDownloadsTableTableAnnotationComposer get downloadId {
    final $$OfflineExamDownloadsTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.downloadId,
          referencedTable: $db.offlineExamDownloadsTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$OfflineExamDownloadsTableTableAnnotationComposer(
                $db: $db,
                $table: $db.offlineExamDownloadsTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$OfflineExamAnswersTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OfflineExamAnswersTableTable,
          OfflineExamAnswersTableData,
          $$OfflineExamAnswersTableTableFilterComposer,
          $$OfflineExamAnswersTableTableOrderingComposer,
          $$OfflineExamAnswersTableTableAnnotationComposer,
          $$OfflineExamAnswersTableTableCreateCompanionBuilder,
          $$OfflineExamAnswersTableTableUpdateCompanionBuilder,
          (
            OfflineExamAnswersTableData,
            $$OfflineExamAnswersTableTableReferences,
          ),
          OfflineExamAnswersTableData,
          PrefetchHooks Function({bool downloadId})
        > {
  $$OfflineExamAnswersTableTableTableManager(
    _$AppDatabase db,
    $OfflineExamAnswersTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OfflineExamAnswersTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$OfflineExamAnswersTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$OfflineExamAnswersTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> downloadId = const Value.absent(),
                Value<String> questionId = const Value.absent(),
                Value<String?> selectedChoices = const Value.absent(),
                Value<String?> shortAnswer = const Value.absent(),
                Value<bool> review = const Value.absent(),
                Value<bool?> explicitlySkipped = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<String?> unSyncedFiles = const Value.absent(),
              }) => OfflineExamAnswersTableCompanion(
                id: id,
                downloadId: downloadId,
                questionId: questionId,
                selectedChoices: selectedChoices,
                shortAnswer: shortAnswer,
                review: review,
                explicitlySkipped: explicitlySkipped,
                savedAt: savedAt,
                unSyncedFiles: unSyncedFiles,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int downloadId,
                required String questionId,
                Value<String?> selectedChoices = const Value.absent(),
                Value<String?> shortAnswer = const Value.absent(),
                Value<bool> review = const Value.absent(),
                Value<bool?> explicitlySkipped = const Value.absent(),
                required DateTime savedAt,
                Value<String?> unSyncedFiles = const Value.absent(),
              }) => OfflineExamAnswersTableCompanion.insert(
                id: id,
                downloadId: downloadId,
                questionId: questionId,
                selectedChoices: selectedChoices,
                shortAnswer: shortAnswer,
                review: review,
                explicitlySkipped: explicitlySkipped,
                savedAt: savedAt,
                unSyncedFiles: unSyncedFiles,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$OfflineExamAnswersTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({downloadId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (downloadId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.downloadId,
                                referencedTable:
                                    $$OfflineExamAnswersTableTableReferences
                                        ._downloadIdTable(db),
                                referencedColumn:
                                    $$OfflineExamAnswersTableTableReferences
                                        ._downloadIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$OfflineExamAnswersTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OfflineExamAnswersTableTable,
      OfflineExamAnswersTableData,
      $$OfflineExamAnswersTableTableFilterComposer,
      $$OfflineExamAnswersTableTableOrderingComposer,
      $$OfflineExamAnswersTableTableAnnotationComposer,
      $$OfflineExamAnswersTableTableCreateCompanionBuilder,
      $$OfflineExamAnswersTableTableUpdateCompanionBuilder,
      (OfflineExamAnswersTableData, $$OfflineExamAnswersTableTableReferences),
      OfflineExamAnswersTableData,
      PrefetchHooks Function({bool downloadId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CoursesTableTableTableManager get coursesTable =>
      $$CoursesTableTableTableManager(_db, _db.coursesTable);
  $$ChaptersTableTableTableManager get chaptersTable =>
      $$ChaptersTableTableTableManager(_db, _db.chaptersTable);
  $$LessonsTableTableTableManager get lessonsTable =>
      $$LessonsTableTableTableManager(_db, _db.lessonsTable);
  $$LiveClassesTableTableTableManager get liveClassesTable =>
      $$LiveClassesTableTableTableManager(_db, _db.liveClassesTable);
  $$ForumThreadsTableTableTableManager get forumThreadsTable =>
      $$ForumThreadsTableTableTableManager(_db, _db.forumThreadsTable);
  $$ForumCommentsTableTableTableManager get forumCommentsTable =>
      $$ForumCommentsTableTableTableManager(_db, _db.forumCommentsTable);
  $$UserProgressTableTableTableManager get userProgressTable =>
      $$UserProgressTableTableTableManager(_db, _db.userProgressTable);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
  $$UsersTableTableTableManager get usersTable =>
      $$UsersTableTableTableManager(_db, _db.usersTable);
  $$DashboardBannersTableTableTableManager get dashboardBannersTable =>
      $$DashboardBannersTableTableTableManager(_db, _db.dashboardBannersTable);
  $$WeeklyLeaderboardTableTableTableManager get weeklyLeaderboardTable =>
      $$WeeklyLeaderboardTableTableTableManager(
        _db,
        _db.weeklyLeaderboardTable,
      );
  $$MonthlyLeaderboardTableTableTableManager get monthlyLeaderboardTable =>
      $$MonthlyLeaderboardTableTableTableManager(
        _db,
        _db.monthlyLeaderboardTable,
      );
  $$AllTimeLeaderboardTableTableTableManager get allTimeLeaderboardTable =>
      $$AllTimeLeaderboardTableTableTableManager(
        _db,
        _db.allTimeLeaderboardTable,
      );
  $$DashboardContentsTableTableTableManager get dashboardContentsTable =>
      $$DashboardContentsTableTableTableManager(
        _db,
        _db.dashboardContentsTable,
      );
  $$DashboardProductsTableTableTableManager get dashboardProductsTable =>
      $$DashboardProductsTableTableTableManager(
        _db,
        _db.dashboardProductsTable,
      );
  $$DownloadsTableTableTableManager get downloadsTable =>
      $$DownloadsTableTableTableManager(_db, _db.downloadsTable);
  $$DoubtsTableTableTableManager get doubtsTable =>
      $$DoubtsTableTableTableManager(_db, _db.doubtsTable);
  $$DoubtRepliesTableTableTableManager get doubtRepliesTable =>
      $$DoubtRepliesTableTableTableManager(_db, _db.doubtRepliesTable);
  $$DoubtTopicsTableTableTableManager get doubtTopicsTable =>
      $$DoubtTopicsTableTableTableManager(_db, _db.doubtTopicsTable);
  $$BookmarkFoldersTableTableTableManager get bookmarkFoldersTable =>
      $$BookmarkFoldersTableTableTableManager(_db, _db.bookmarkFoldersTable);
  $$BookmarkItemsTableTableTableManager get bookmarkItemsTable =>
      $$BookmarkItemsTableTableTableManager(_db, _db.bookmarkItemsTable);
  $$PostCategoriesTableTableTableManager get postCategoriesTable =>
      $$PostCategoriesTableTableTableManager(_db, _db.postCategoriesTable);
  $$PostsTableTableTableManager get postsTable =>
      $$PostsTableTableTableManager(_db, _db.postsTable);
  $$SubjectAnalyticsTableTableTableManager get subjectAnalyticsTable =>
      $$SubjectAnalyticsTableTableTableManager(_db, _db.subjectAnalyticsTable);
  $$OfflineExamDownloadsTableTableTableManager get offlineExamDownloadsTable =>
      $$OfflineExamDownloadsTableTableTableManager(
        _db,
        _db.offlineExamDownloadsTable,
      );
  $$OfflineExamAnswersTableTableTableManager get offlineExamAnswersTable =>
      $$OfflineExamAnswersTableTableTableManager(
        _db,
        _db.offlineExamAnswersTable,
      );
}
