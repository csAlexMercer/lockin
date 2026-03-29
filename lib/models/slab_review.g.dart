// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slab_review.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetSlabReviewCollection on Isar {
  IsarCollection<SlabReview> get slabReviews => this.collection();
}

const SlabReviewSchema = CollectionSchema(
  name: r'SlabReview',
  id: -2402239129315323556,
  properties: {
    r'comment': PropertySchema(
      id: 0,
      name: r'comment',
      type: IsarType.string,
    ),
    r'dateDay': PropertySchema(
      id: 1,
      name: r'dateDay',
      type: IsarType.dateTime,
    ),
    r'dateDayString': PropertySchema(
      id: 2,
      name: r'dateDayString',
      type: IsarType.string,
    ),
    r'productivityScore': PropertySchema(
      id: 3,
      name: r'productivityScore',
      type: IsarType.long,
    ),
    r'slabEndTime': PropertySchema(
      id: 4,
      name: r'slabEndTime',
      type: IsarType.dateTime,
    ),
    r'slabNumber': PropertySchema(
      id: 5,
      name: r'slabNumber',
      type: IsarType.long,
    ),
    r'slabStartTime': PropertySchema(
      id: 6,
      name: r'slabStartTime',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _slabReviewEstimateSize,
  serialize: _slabReviewSerialize,
  deserialize: _slabReviewDeserialize,
  deserializeProp: _slabReviewDeserializeProp,
  idName: r'id',
  indexes: {
    r'slabStartTime': IndexSchema(
      id: -4738008477030345800,
      name: r'slabStartTime',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'slabStartTime',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'dateDay': IndexSchema(
      id: 1661349167316959891,
      name: r'dateDay',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'dateDay',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _slabReviewGetId,
  getLinks: _slabReviewGetLinks,
  attach: _slabReviewAttach,
  version: '3.1.0+1',
);

int _slabReviewEstimateSize(
  SlabReview object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.comment.length * 3;
  bytesCount += 3 + object.dateDayString.length * 3;
  return bytesCount;
}

void _slabReviewSerialize(
  SlabReview object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.comment);
  writer.writeDateTime(offsets[1], object.dateDay);
  writer.writeString(offsets[2], object.dateDayString);
  writer.writeLong(offsets[3], object.productivityScore);
  writer.writeDateTime(offsets[4], object.slabEndTime);
  writer.writeLong(offsets[5], object.slabNumber);
  writer.writeDateTime(offsets[6], object.slabStartTime);
}

SlabReview _slabReviewDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SlabReview();
  object.comment = reader.readString(offsets[0]);
  object.dateDay = reader.readDateTime(offsets[1]);
  object.id = id;
  object.productivityScore = reader.readLong(offsets[3]);
  object.slabEndTime = reader.readDateTime(offsets[4]);
  object.slabNumber = reader.readLong(offsets[5]);
  object.slabStartTime = reader.readDateTime(offsets[6]);
  return object;
}

P _slabReviewDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    case 4:
      return (reader.readDateTime(offset)) as P;
    case 5:
      return (reader.readLong(offset)) as P;
    case 6:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _slabReviewGetId(SlabReview object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _slabReviewGetLinks(SlabReview object) {
  return [];
}

void _slabReviewAttach(IsarCollection<dynamic> col, Id id, SlabReview object) {
  object.id = id;
}

extension SlabReviewQueryWhereSort
    on QueryBuilder<SlabReview, SlabReview, QWhere> {
  QueryBuilder<SlabReview, SlabReview, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterWhere> anySlabStartTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'slabStartTime'),
      );
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterWhere> anyDateDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'dateDay'),
      );
    });
  }
}

extension SlabReviewQueryWhere
    on QueryBuilder<SlabReview, SlabReview, QWhereClause> {
  QueryBuilder<SlabReview, SlabReview, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterWhereClause> slabStartTimeEqualTo(
      DateTime slabStartTime) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'slabStartTime',
        value: [slabStartTime],
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterWhereClause>
      slabStartTimeNotEqualTo(DateTime slabStartTime) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'slabStartTime',
              lower: [],
              upper: [slabStartTime],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'slabStartTime',
              lower: [slabStartTime],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'slabStartTime',
              lower: [slabStartTime],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'slabStartTime',
              lower: [],
              upper: [slabStartTime],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterWhereClause>
      slabStartTimeGreaterThan(
    DateTime slabStartTime, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'slabStartTime',
        lower: [slabStartTime],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterWhereClause> slabStartTimeLessThan(
    DateTime slabStartTime, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'slabStartTime',
        lower: [],
        upper: [slabStartTime],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterWhereClause> slabStartTimeBetween(
    DateTime lowerSlabStartTime,
    DateTime upperSlabStartTime, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'slabStartTime',
        lower: [lowerSlabStartTime],
        includeLower: includeLower,
        upper: [upperSlabStartTime],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterWhereClause> dateDayEqualTo(
      DateTime dateDay) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'dateDay',
        value: [dateDay],
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterWhereClause> dateDayNotEqualTo(
      DateTime dateDay) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dateDay',
              lower: [],
              upper: [dateDay],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dateDay',
              lower: [dateDay],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dateDay',
              lower: [dateDay],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'dateDay',
              lower: [],
              upper: [dateDay],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterWhereClause> dateDayGreaterThan(
    DateTime dateDay, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'dateDay',
        lower: [dateDay],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterWhereClause> dateDayLessThan(
    DateTime dateDay, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'dateDay',
        lower: [],
        upper: [dateDay],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterWhereClause> dateDayBetween(
    DateTime lowerDateDay,
    DateTime upperDateDay, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'dateDay',
        lower: [lowerDateDay],
        includeLower: includeLower,
        upper: [upperDateDay],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension SlabReviewQueryFilter
    on QueryBuilder<SlabReview, SlabReview, QFilterCondition> {
  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition> commentEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'comment',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      commentGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'comment',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition> commentLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'comment',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition> commentBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'comment',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition> commentStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'comment',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition> commentEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'comment',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition> commentContains(
      String value,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'comment',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition> commentMatches(
      String pattern,
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'comment',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition> commentIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'comment',
        value: '',
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      commentIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'comment',
        value: '',
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition> dateDayEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dateDay',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      dateDayGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'dateDay',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition> dateDayLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'dateDay',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition> dateDayBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'dateDay',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      dateDayStringEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dateDayString',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      dateDayStringGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'dateDayString',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      dateDayStringLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'dateDayString',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      dateDayStringBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'dateDayString',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      dateDayStringStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'dateDayString',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      dateDayStringEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'dateDayString',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      dateDayStringContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'dateDayString',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      dateDayStringMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'dateDayString',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      dateDayStringIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'dateDayString',
        value: '',
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      dateDayStringIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'dateDayString',
        value: '',
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      productivityScoreEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'productivityScore',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      productivityScoreGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'productivityScore',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      productivityScoreLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'productivityScore',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      productivityScoreBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'productivityScore',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      slabEndTimeEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'slabEndTime',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      slabEndTimeGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'slabEndTime',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      slabEndTimeLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'slabEndTime',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      slabEndTimeBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'slabEndTime',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition> slabNumberEqualTo(
      int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'slabNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      slabNumberGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'slabNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      slabNumberLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'slabNumber',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition> slabNumberBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'slabNumber',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      slabStartTimeEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'slabStartTime',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      slabStartTimeGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'slabStartTime',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      slabStartTimeLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'slabStartTime',
        value: value,
      ));
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterFilterCondition>
      slabStartTimeBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'slabStartTime',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension SlabReviewQueryObject
    on QueryBuilder<SlabReview, SlabReview, QFilterCondition> {}

extension SlabReviewQueryLinks
    on QueryBuilder<SlabReview, SlabReview, QFilterCondition> {}

extension SlabReviewQuerySortBy
    on QueryBuilder<SlabReview, SlabReview, QSortBy> {
  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> sortByComment() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comment', Sort.asc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> sortByCommentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comment', Sort.desc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> sortByDateDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateDay', Sort.asc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> sortByDateDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateDay', Sort.desc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> sortByDateDayString() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateDayString', Sort.asc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> sortByDateDayStringDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateDayString', Sort.desc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> sortByProductivityScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productivityScore', Sort.asc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy>
      sortByProductivityScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productivityScore', Sort.desc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> sortBySlabEndTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'slabEndTime', Sort.asc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> sortBySlabEndTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'slabEndTime', Sort.desc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> sortBySlabNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'slabNumber', Sort.asc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> sortBySlabNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'slabNumber', Sort.desc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> sortBySlabStartTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'slabStartTime', Sort.asc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> sortBySlabStartTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'slabStartTime', Sort.desc);
    });
  }
}

extension SlabReviewQuerySortThenBy
    on QueryBuilder<SlabReview, SlabReview, QSortThenBy> {
  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> thenByComment() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comment', Sort.asc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> thenByCommentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'comment', Sort.desc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> thenByDateDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateDay', Sort.asc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> thenByDateDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateDay', Sort.desc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> thenByDateDayString() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateDayString', Sort.asc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> thenByDateDayStringDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dateDayString', Sort.desc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> thenByProductivityScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productivityScore', Sort.asc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy>
      thenByProductivityScoreDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'productivityScore', Sort.desc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> thenBySlabEndTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'slabEndTime', Sort.asc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> thenBySlabEndTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'slabEndTime', Sort.desc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> thenBySlabNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'slabNumber', Sort.asc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> thenBySlabNumberDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'slabNumber', Sort.desc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> thenBySlabStartTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'slabStartTime', Sort.asc);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QAfterSortBy> thenBySlabStartTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'slabStartTime', Sort.desc);
    });
  }
}

extension SlabReviewQueryWhereDistinct
    on QueryBuilder<SlabReview, SlabReview, QDistinct> {
  QueryBuilder<SlabReview, SlabReview, QDistinct> distinctByComment(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'comment', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QDistinct> distinctByDateDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dateDay');
    });
  }

  QueryBuilder<SlabReview, SlabReview, QDistinct> distinctByDateDayString(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dateDayString',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SlabReview, SlabReview, QDistinct>
      distinctByProductivityScore() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'productivityScore');
    });
  }

  QueryBuilder<SlabReview, SlabReview, QDistinct> distinctBySlabEndTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'slabEndTime');
    });
  }

  QueryBuilder<SlabReview, SlabReview, QDistinct> distinctBySlabNumber() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'slabNumber');
    });
  }

  QueryBuilder<SlabReview, SlabReview, QDistinct> distinctBySlabStartTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'slabStartTime');
    });
  }
}

extension SlabReviewQueryProperty
    on QueryBuilder<SlabReview, SlabReview, QQueryProperty> {
  QueryBuilder<SlabReview, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<SlabReview, String, QQueryOperations> commentProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'comment');
    });
  }

  QueryBuilder<SlabReview, DateTime, QQueryOperations> dateDayProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dateDay');
    });
  }

  QueryBuilder<SlabReview, String, QQueryOperations> dateDayStringProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dateDayString');
    });
  }

  QueryBuilder<SlabReview, int, QQueryOperations> productivityScoreProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'productivityScore');
    });
  }

  QueryBuilder<SlabReview, DateTime, QQueryOperations> slabEndTimeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'slabEndTime');
    });
  }

  QueryBuilder<SlabReview, int, QQueryOperations> slabNumberProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'slabNumber');
    });
  }

  QueryBuilder<SlabReview, DateTime, QQueryOperations> slabStartTimeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'slabStartTime');
    });
  }
}
