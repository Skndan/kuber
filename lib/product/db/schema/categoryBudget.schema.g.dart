// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'categoryBudget.schema.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCategoryBudgetCollection on Isar {
  IsarCollection<CategoryBudget> get categoryBudgets => this.collection();
}

const CategoryBudgetSchema = CollectionSchema(
  name: r'CategoryBudget',
  id: 860774696163080496,
  properties: {
    r'createdAt': PropertySchema(
      id: 0,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'isSynced': PropertySchema(
      id: 1,
      name: r'isSynced',
      type: IsarType.bool,
    ),
    r'planned': PropertySchema(
      id: 2,
      name: r'planned',
      type: IsarType.double,
    ),
    r'spent': PropertySchema(
      id: 3,
      name: r'spent',
      type: IsarType.double,
    ),
    r'updatedAt': PropertySchema(
      id: 4,
      name: r'updatedAt',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _categoryBudgetEstimateSize,
  serialize: _categoryBudgetSerialize,
  deserialize: _categoryBudgetDeserialize,
  deserializeProp: _categoryBudgetDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {
    r'user': LinkSchema(
      id: -5265575367895676684,
      name: r'user',
      target: r'User',
      single: true,
    ),
    r'category': LinkSchema(
      id: 7932770756135606143,
      name: r'category',
      target: r'Category',
      single: true,
    ),
    r'userBudget': LinkSchema(
      id: -5603615340561035892,
      name: r'userBudget',
      target: r'UserBudget',
      single: true,
    )
  },
  embeddedSchemas: {},
  getId: _categoryBudgetGetId,
  getLinks: _categoryBudgetGetLinks,
  attach: _categoryBudgetAttach,
  version: '3.1.0+1',
);

int _categoryBudgetEstimateSize(
  CategoryBudget object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _categoryBudgetSerialize(
  CategoryBudget object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.createdAt);
  writer.writeBool(offsets[1], object.isSynced);
  writer.writeDouble(offsets[2], object.planned);
  writer.writeDouble(offsets[3], object.spent);
  writer.writeDateTime(offsets[4], object.updatedAt);
}

CategoryBudget _categoryBudgetDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CategoryBudget();
  object.createdAt = reader.readDateTime(offsets[0]);
  object.id = id;
  object.isSynced = reader.readBool(offsets[1]);
  object.planned = reader.readDouble(offsets[2]);
  object.spent = reader.readDouble(offsets[3]);
  object.updatedAt = reader.readDateTimeOrNull(offsets[4]);
  return object;
}

P _categoryBudgetDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readBool(offset)) as P;
    case 2:
      return (reader.readDouble(offset)) as P;
    case 3:
      return (reader.readDouble(offset)) as P;
    case 4:
      return (reader.readDateTimeOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _categoryBudgetGetId(CategoryBudget object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _categoryBudgetGetLinks(CategoryBudget object) {
  return [object.user, object.category, object.userBudget];
}

void _categoryBudgetAttach(
    IsarCollection<dynamic> col, Id id, CategoryBudget object) {
  object.id = id;
  object.user.attach(col, col.isar.collection<User>(), r'user', id);
  object.category.attach(col, col.isar.collection<Category>(), r'category', id);
  object.userBudget
      .attach(col, col.isar.collection<UserBudget>(), r'userBudget', id);
}

extension CategoryBudgetQueryWhereSort
    on QueryBuilder<CategoryBudget, CategoryBudget, QWhere> {
  QueryBuilder<CategoryBudget, CategoryBudget, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CategoryBudgetQueryWhere
    on QueryBuilder<CategoryBudget, CategoryBudget, QWhereClause> {
  QueryBuilder<CategoryBudget, CategoryBudget, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterWhereClause> idNotEqualTo(
      Id id) {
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

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterWhereClause> idBetween(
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

extension CategoryBudgetQueryFilter
    on QueryBuilder<CategoryBudget, CategoryBudget, QFilterCondition> {
  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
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

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      createdAtLessThan(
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

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      createdAtBetween(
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

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      idGreaterThan(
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

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      idLessThan(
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

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition> idBetween(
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

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      isSyncedEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isSynced',
        value: value,
      ));
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      plannedEqualTo(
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

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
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

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      plannedLessThan(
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

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      plannedBetween(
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

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      spentEqualTo(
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

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      spentGreaterThan(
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

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      spentLessThan(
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

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      spentBetween(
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

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      updatedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'updatedAt',
      ));
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      updatedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'updatedAt',
      ));
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      updatedAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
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

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      updatedAtLessThan(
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

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      updatedAtBetween(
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

extension CategoryBudgetQueryObject
    on QueryBuilder<CategoryBudget, CategoryBudget, QFilterCondition> {}

extension CategoryBudgetQueryLinks
    on QueryBuilder<CategoryBudget, CategoryBudget, QFilterCondition> {
  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition> user(
      FilterQuery<User> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'user');
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      userIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'user', 0, true, 0, true);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition> category(
      FilterQuery<Category> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'category');
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      categoryIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'category', 0, true, 0, true);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      userBudget(FilterQuery<UserBudget> q) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'userBudget');
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterFilterCondition>
      userBudgetIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'userBudget', 0, true, 0, true);
    });
  }
}

extension CategoryBudgetQuerySortBy
    on QueryBuilder<CategoryBudget, CategoryBudget, QSortBy> {
  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy> sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy>
      sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy> sortByIsSynced() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSynced', Sort.asc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy>
      sortByIsSyncedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSynced', Sort.desc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy> sortByPlanned() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'planned', Sort.asc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy>
      sortByPlannedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'planned', Sort.desc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy> sortBySpent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'spent', Sort.asc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy> sortBySpentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'spent', Sort.desc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy> sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy>
      sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension CategoryBudgetQuerySortThenBy
    on QueryBuilder<CategoryBudget, CategoryBudget, QSortThenBy> {
  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy> thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy>
      thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy> thenByIsSynced() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSynced', Sort.asc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy>
      thenByIsSyncedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSynced', Sort.desc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy> thenByPlanned() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'planned', Sort.asc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy>
      thenByPlannedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'planned', Sort.desc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy> thenBySpent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'spent', Sort.asc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy> thenBySpentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'spent', Sort.desc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy> thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QAfterSortBy>
      thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension CategoryBudgetQueryWhereDistinct
    on QueryBuilder<CategoryBudget, CategoryBudget, QDistinct> {
  QueryBuilder<CategoryBudget, CategoryBudget, QDistinct>
      distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QDistinct> distinctByIsSynced() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isSynced');
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QDistinct> distinctByPlanned() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'planned');
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QDistinct> distinctBySpent() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'spent');
    });
  }

  QueryBuilder<CategoryBudget, CategoryBudget, QDistinct>
      distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }
}

extension CategoryBudgetQueryProperty
    on QueryBuilder<CategoryBudget, CategoryBudget, QQueryProperty> {
  QueryBuilder<CategoryBudget, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<CategoryBudget, DateTime, QQueryOperations> createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<CategoryBudget, bool, QQueryOperations> isSyncedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isSynced');
    });
  }

  QueryBuilder<CategoryBudget, double, QQueryOperations> plannedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'planned');
    });
  }

  QueryBuilder<CategoryBudget, double, QQueryOperations> spentProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'spent');
    });
  }

  QueryBuilder<CategoryBudget, DateTime?, QQueryOperations>
      updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }
}
