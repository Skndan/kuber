// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'userBudget.schema.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetUserBudgetCollection on Isar {
  IsarCollection<UserBudget> get userBudgets => this.collection();
}

const UserBudgetSchema = CollectionSchema(
  name: r'UserBudget',
  id: -7767763169777524067,
  properties: {
    r'createdAt': PropertySchema(
      id: 0,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'endDate': PropertySchema(
      id: 1,
      name: r'endDate',
      type: IsarType.dateTime,
    ),
    r'isSynced': PropertySchema(
      id: 2,
      name: r'isSynced',
      type: IsarType.bool,
    ),
    r'planned': PropertySchema(
      id: 3,
      name: r'planned',
      type: IsarType.double,
    ),
    r'spent': PropertySchema(
      id: 4,
      name: r'spent',
      type: IsarType.double,
    ),
    r'startDate': PropertySchema(
      id: 5,
      name: r'startDate',
      type: IsarType.dateTime,
    ),
    r'updatedAt': PropertySchema(
      id: 6,
      name: r'updatedAt',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _userBudgetEstimateSize,
  serialize: _userBudgetSerialize,
  deserialize: _userBudgetDeserialize,
  deserializeProp: _userBudgetDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {
    r'user': LinkSchema(
      id: -6473188453857366722,
      name: r'user',
      target: r'User',
      single: true,
    ),
    r'budget': LinkSchema(
      id: -7381263779951656648,
      name: r'budget',
      target: r'Budget',
      single: true,
    ),
    r'categoryBudgets': LinkSchema(
      id: -2293478078035393482,
      name: r'categoryBudgets',
      target: r'CategoryBudget',
      single: false,
      linkName: r'userBudget',
    )
  },
  embeddedSchemas: {},
  getId: _userBudgetGetId,
  getLinks: _userBudgetGetLinks,
  attach: _userBudgetAttach,
  version: '3.1.0+1',
);

int _userBudgetEstimateSize(
  UserBudget object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _userBudgetSerialize(
  UserBudget object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.createdAt);
  writer.writeDateTime(offsets[1], object.endDate);
  writer.writeBool(offsets[2], object.isSynced);
  writer.writeDouble(offsets[3], object.planned);
  writer.writeDouble(offsets[4], object.spent);
  writer.writeDateTime(offsets[5], object.startDate);
  writer.writeDateTime(offsets[6], object.updatedAt);
}

UserBudget _userBudgetDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = UserBudget();
  object.createdAt = reader.readDateTime(offsets[0]);
  object.endDate = reader.readDateTime(offsets[1]);
  object.id = id;
  object.isSynced = reader.readBool(offsets[2]);
  object.planned = reader.readDouble(offsets[3]);
  object.spent = reader.readDouble(offsets[4]);
  object.startDate = reader.readDateTime(offsets[5]);
  object.updatedAt = reader.readDateTimeOrNull(offsets[6]);
  return object;
}

P _userBudgetDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (reader.readDouble(offset)) as P;
    case 4:
      return (reader.readDouble(offset)) as P;
    case 5:
      return (reader.readDateTime(offset)) as P;
    case 6:
      return (reader.readDateTimeOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _userBudgetGetId(UserBudget object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _userBudgetGetLinks(UserBudget object) {
  return [object.user, object.budget, object.categoryBudgets];
}

void _userBudgetAttach(IsarCollection<dynamic> col, Id id, UserBudget object) {
  object.id = id;
  object.user.attach(col, col.isar.collection<User>(), r'user', id);
  object.budget.attach(col, col.isar.collection<Budget>(), r'budget', id);
  object.categoryBudgets.attach(
      col, col.isar.collection<CategoryBudget>(), r'categoryBudgets', id);
}

extension UserBudgetQueryWhereSort
    on QueryBuilder<UserBudget, UserBudget, QWhere> {
  QueryBuilder<UserBudget, UserBudget, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension UserBudgetQueryWhere
    on QueryBuilder<UserBudget, UserBudget, QWhereClause> {
  QueryBuilder<UserBudget, UserBudget, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<UserBudget, UserBudget, QAfterWhereClause> idGreaterThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterWhereClause> idLessThan(Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterWhereClause> idBetween(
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
}

extension UserBudgetQueryFilter
    on QueryBuilder<UserBudget, UserBudget, QFilterCondition> {
  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> createdAtEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition>
      createdAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> createdAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> createdAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> endDateEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'endDate',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition>
      endDateGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'endDate',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> endDateLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'endDate',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> endDateBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'endDate',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> idBetween(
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

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> isSyncedEqualTo(
      bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isSynced',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> plannedEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'planned',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition>
      plannedGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'planned',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> plannedLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'planned',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> plannedBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'planned',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> spentEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'spent',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> spentGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'spent',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> spentLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'spent',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> spentBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'spent',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> startDateEqualTo(
      DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'startDate',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition>
      startDateGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'startDate',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> startDateLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'startDate',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> startDateBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'startDate',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition>
      updatedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'updatedAt',
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition>
      updatedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'updatedAt',
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> updatedAtEqualTo(
      DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition>
      updatedAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> updatedAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> updatedAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension UserBudgetQueryObject
    on QueryBuilder<UserBudget, UserBudget, QFilterCondition> {}

extension UserBudgetQueryLinks
    on QueryBuilder<UserBudget, UserBudget, QFilterCondition> {
  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> user(
      FilterQuery<User> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'user');
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> userIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'user', 0, true, 0, true);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> budget(
      FilterQuery<Budget> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'budget');
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> budgetIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'budget', 0, true, 0, true);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition> categoryBudgets(
      FilterQuery<CategoryBudget> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'categoryBudgets');
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition>
      categoryBudgetsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'categoryBudgets', length, true, length, true);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition>
      categoryBudgetsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'categoryBudgets', 0, true, 0, true);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition>
      categoryBudgetsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'categoryBudgets', 0, false, 999999, true);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition>
      categoryBudgetsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'categoryBudgets', 0, true, length, include);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition>
      categoryBudgetsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(
          r'categoryBudgets', length, include, 999999, true);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterFilterCondition>
      categoryBudgetsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(
          r'categoryBudgets', lower, includeLower, upper, includeUpper);
    });
  }
}

extension UserBudgetQuerySortBy
    on QueryBuilder<UserBudget, UserBudget, QSortBy> {
  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> sortByEndDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endDate', Sort.asc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> sortByEndDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endDate', Sort.desc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> sortByIsSynced() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSynced', Sort.asc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> sortByIsSyncedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSynced', Sort.desc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> sortByPlanned() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'planned', Sort.asc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> sortByPlannedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'planned', Sort.desc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> sortBySpent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'spent', Sort.asc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> sortBySpentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'spent', Sort.desc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> sortByStartDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startDate', Sort.asc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> sortByStartDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startDate', Sort.desc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension UserBudgetQuerySortThenBy
    on QueryBuilder<UserBudget, UserBudget, QSortThenBy> {
  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> thenByEndDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endDate', Sort.asc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> thenByEndDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endDate', Sort.desc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> thenByIsSynced() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSynced', Sort.asc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> thenByIsSyncedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSynced', Sort.desc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> thenByPlanned() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'planned', Sort.asc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> thenByPlannedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'planned', Sort.desc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> thenBySpent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'spent', Sort.asc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> thenBySpentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'spent', Sort.desc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> thenByStartDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startDate', Sort.asc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> thenByStartDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startDate', Sort.desc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<UserBudget, UserBudget, QAfterSortBy> thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension UserBudgetQueryWhereDistinct
    on QueryBuilder<UserBudget, UserBudget, QDistinct> {
  QueryBuilder<UserBudget, UserBudget, QDistinct> distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<UserBudget, UserBudget, QDistinct> distinctByEndDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'endDate');
    });
  }

  QueryBuilder<UserBudget, UserBudget, QDistinct> distinctByIsSynced() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isSynced');
    });
  }

  QueryBuilder<UserBudget, UserBudget, QDistinct> distinctByPlanned() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'planned');
    });
  }

  QueryBuilder<UserBudget, UserBudget, QDistinct> distinctBySpent() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'spent');
    });
  }

  QueryBuilder<UserBudget, UserBudget, QDistinct> distinctByStartDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'startDate');
    });
  }

  QueryBuilder<UserBudget, UserBudget, QDistinct> distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }
}

extension UserBudgetQueryProperty
    on QueryBuilder<UserBudget, UserBudget, QQueryProperty> {
  QueryBuilder<UserBudget, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<UserBudget, DateTime, QQueryOperations> createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<UserBudget, DateTime, QQueryOperations> endDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'endDate');
    });
  }

  QueryBuilder<UserBudget, bool, QQueryOperations> isSyncedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isSynced');
    });
  }

  QueryBuilder<UserBudget, double, QQueryOperations> plannedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'planned');
    });
  }

  QueryBuilder<UserBudget, double, QQueryOperations> spentProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'spent');
    });
  }

  QueryBuilder<UserBudget, DateTime, QQueryOperations> startDateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'startDate');
    });
  }

  QueryBuilder<UserBudget, DateTime?, QQueryOperations> updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }
}
