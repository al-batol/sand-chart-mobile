// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'indicators_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$IndicatorsState {

 IndicatorsStatus get status; IndicatorCatalog get catalog;/// The chart's indicators, in order.
 List<ChartIndicator> get items;/// The last computed result per instance id.
 Map<String, IndicatorResult> get results;/// Bumped whenever the indicators change, so the chart computes again.
 int get revision;/// Why loading or computing failed.
 Failure? get failure;
/// Create a copy of IndicatorsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IndicatorsStateCopyWith<IndicatorsState> get copyWith => _$IndicatorsStateCopyWithImpl<IndicatorsState>(this as IndicatorsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IndicatorsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IndicatorsState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.catalog, _this.catalog) || other.catalog == _this.catalog)&&const DeepCollectionEquality().equals(other.items, _this.items)&&const DeepCollectionEquality().equals(other.results, _this.results)&&(identical(other.revision, _this.revision) || other.revision == _this.revision)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as IndicatorsState;
  return Object.hash(runtimeType,_this.status,_this.catalog,const DeepCollectionEquality().hash(_this.items),const DeepCollectionEquality().hash(_this.results),_this.revision,_this.failure);
}

@override
String toString() {
  final _this = this as IndicatorsState;
  return 'IndicatorsState(status: ${_this.status}, catalog: ${_this.catalog}, items: ${_this.items}, results: ${_this.results}, revision: ${_this.revision}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $IndicatorsStateCopyWith<$Res>  {
  factory $IndicatorsStateCopyWith(IndicatorsState value, $Res Function(IndicatorsState) _then) = _$IndicatorsStateCopyWithImpl;
@useResult
$Res call({
 IndicatorsStatus status, IndicatorCatalog catalog, List<ChartIndicator> items, Map<String, IndicatorResult> results, int revision, Failure? failure
});




}
/// @nodoc
class _$IndicatorsStateCopyWithImpl<$Res>
    implements $IndicatorsStateCopyWith<$Res> {
  _$IndicatorsStateCopyWithImpl(this._self, this._then);

  final IndicatorsState _self;
  final $Res Function(IndicatorsState) _then;

/// Create a copy of IndicatorsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? catalog = null,Object? items = null,Object? results = null,Object? revision = null,Object? failure = freezed,}) {
  return _then(IndicatorsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as IndicatorsStatus,catalog: null == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as IndicatorCatalog,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ChartIndicator>,results: null == results ? _self.results : results // ignore: cast_nullable_to_non_nullable
as Map<String, IndicatorResult>,revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [IndicatorsState].
extension IndicatorsStatePatterns on IndicatorsState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IndicatorsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IndicatorsState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IndicatorsState value)  $default,){
final _that = this;
switch (_that) {
case _IndicatorsState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IndicatorsState value)?  $default,){
final _that = this;
switch (_that) {
case _IndicatorsState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( IndicatorsStatus status,  IndicatorCatalog catalog,  List<ChartIndicator> items,  Map<String, IndicatorResult> results,  int revision,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IndicatorsState() when $default != null:
return $default(_that.status,_that.catalog,_that.items,_that.results,_that.revision,_that.failure);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( IndicatorsStatus status,  IndicatorCatalog catalog,  List<ChartIndicator> items,  Map<String, IndicatorResult> results,  int revision,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _IndicatorsState():
return $default(_that.status,_that.catalog,_that.items,_that.results,_that.revision,_that.failure);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( IndicatorsStatus status,  IndicatorCatalog catalog,  List<ChartIndicator> items,  Map<String, IndicatorResult> results,  int revision,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _IndicatorsState() when $default != null:
return $default(_that.status,_that.catalog,_that.items,_that.results,_that.revision,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _IndicatorsState extends IndicatorsState {
  const _IndicatorsState({this.status = IndicatorsStatus.initial, this.catalog = const IndicatorCatalog(indicators: []),  List<ChartIndicator> items = const <ChartIndicator>[],  Map<String, IndicatorResult> results = const <String, IndicatorResult>{}, this.revision = 0, this.failure}): _items = items,_results = results,super._();
  

@override@JsonKey() final  IndicatorsStatus status;
@override@JsonKey() final  IndicatorCatalog catalog;
/// The chart's indicators, in order.
 final  List<ChartIndicator> _items;
/// The chart's indicators, in order.
@override@JsonKey() List<ChartIndicator> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// The last computed result per instance id.
 final  Map<String, IndicatorResult> _results;
/// The last computed result per instance id.
@override@JsonKey() Map<String, IndicatorResult> get results {
  if (_results is EqualUnmodifiableMapView) return _results;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_results);
}

/// Bumped whenever the indicators change, so the chart computes again.
@override@JsonKey() final  int revision;
/// Why loading or computing failed.
@override final  Failure? failure;

/// Create a copy of IndicatorsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IndicatorsStateCopyWith<_IndicatorsState> get copyWith => __$IndicatorsStateCopyWithImpl<_IndicatorsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IndicatorsState&&(identical(other.status, status) || other.status == status)&&(identical(other.catalog, catalog) || other.catalog == catalog)&&const DeepCollectionEquality().equals(other.items, _items)&&const DeepCollectionEquality().equals(other.results, _results)&&(identical(other.revision, revision) || other.revision == revision)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,catalog,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_results),revision,failure);
}

@override
String toString() {
    return 'IndicatorsState(status: $status, catalog: $catalog, items: $items, results: $results, revision: $revision, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$IndicatorsStateCopyWith<$Res> implements $IndicatorsStateCopyWith<$Res> {
  factory _$IndicatorsStateCopyWith(_IndicatorsState value, $Res Function(_IndicatorsState) _then) = __$IndicatorsStateCopyWithImpl;
@override @useResult
$Res call({
 IndicatorsStatus status, IndicatorCatalog catalog, List<ChartIndicator> items, Map<String, IndicatorResult> results, int revision, Failure? failure
});




}
/// @nodoc
class __$IndicatorsStateCopyWithImpl<$Res>
    implements _$IndicatorsStateCopyWith<$Res> {
  __$IndicatorsStateCopyWithImpl(this._self, this._then);

  final _IndicatorsState _self;
  final $Res Function(_IndicatorsState) _then;

/// Create a copy of IndicatorsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? catalog = null,Object? items = null,Object? results = null,Object? revision = null,Object? failure = freezed,}) {
  return _then(_IndicatorsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as IndicatorsStatus,catalog: null == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as IndicatorCatalog,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ChartIndicator>,results: null == results ? _self._results : results // ignore: cast_nullable_to_non_nullable
as Map<String, IndicatorResult>,revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
