// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'watchlist_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WatchlistState {

 WatchlistStatus get status; List<WatchlistItem> get items; Map<InstrumentId, Quote> get quotes;/// Why loading the list failed (status failure).
 Failure? get failure;/// Why the last add, remove or move failed; the list is unchanged.
 Failure? get editFailure;/// Why the last quote refresh failed; older quotes stay shown.
 Failure? get quotesFailure;
/// Create a copy of WatchlistState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WatchlistStateCopyWith<WatchlistState> get copyWith => _$WatchlistStateCopyWithImpl<WatchlistState>(this as WatchlistState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WatchlistState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WatchlistState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.items, _this.items)&&const DeepCollectionEquality().equals(other.quotes, _this.quotes)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.editFailure, _this.editFailure) || other.editFailure == _this.editFailure)&&(identical(other.quotesFailure, _this.quotesFailure) || other.quotesFailure == _this.quotesFailure));
}


@override
int get hashCode {
  final _this = this as WatchlistState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.items),const DeepCollectionEquality().hash(_this.quotes),_this.failure,_this.editFailure,_this.quotesFailure);
}

@override
String toString() {
  final _this = this as WatchlistState;
  return 'WatchlistState(status: ${_this.status}, items: ${_this.items}, quotes: ${_this.quotes}, failure: ${_this.failure}, editFailure: ${_this.editFailure}, quotesFailure: ${_this.quotesFailure})';
}


}

/// @nodoc
abstract mixin class $WatchlistStateCopyWith<$Res>  {
  factory $WatchlistStateCopyWith(WatchlistState value, $Res Function(WatchlistState) _then) = _$WatchlistStateCopyWithImpl;
@useResult
$Res call({
 WatchlistStatus status, List<WatchlistItem> items, Map<InstrumentId, Quote> quotes, Failure? failure, Failure? editFailure, Failure? quotesFailure
});




}
/// @nodoc
class _$WatchlistStateCopyWithImpl<$Res>
    implements $WatchlistStateCopyWith<$Res> {
  _$WatchlistStateCopyWithImpl(this._self, this._then);

  final WatchlistState _self;
  final $Res Function(WatchlistState) _then;

/// Create a copy of WatchlistState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? items = null,Object? quotes = null,Object? failure = freezed,Object? editFailure = freezed,Object? quotesFailure = freezed,}) {
  return _then(WatchlistState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WatchlistStatus,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<WatchlistItem>,quotes: null == quotes ? _self.quotes : quotes // ignore: cast_nullable_to_non_nullable
as Map<InstrumentId, Quote>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,editFailure: freezed == editFailure ? _self.editFailure : editFailure // ignore: cast_nullable_to_non_nullable
as Failure?,quotesFailure: freezed == quotesFailure ? _self.quotesFailure : quotesFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [WatchlistState].
extension WatchlistStatePatterns on WatchlistState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WatchlistState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WatchlistState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WatchlistState value)  $default,){
final _that = this;
switch (_that) {
case _WatchlistState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WatchlistState value)?  $default,){
final _that = this;
switch (_that) {
case _WatchlistState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( WatchlistStatus status,  List<WatchlistItem> items,  Map<InstrumentId, Quote> quotes,  Failure? failure,  Failure? editFailure,  Failure? quotesFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WatchlistState() when $default != null:
return $default(_that.status,_that.items,_that.quotes,_that.failure,_that.editFailure,_that.quotesFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( WatchlistStatus status,  List<WatchlistItem> items,  Map<InstrumentId, Quote> quotes,  Failure? failure,  Failure? editFailure,  Failure? quotesFailure)  $default,) {final _that = this;
switch (_that) {
case _WatchlistState():
return $default(_that.status,_that.items,_that.quotes,_that.failure,_that.editFailure,_that.quotesFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( WatchlistStatus status,  List<WatchlistItem> items,  Map<InstrumentId, Quote> quotes,  Failure? failure,  Failure? editFailure,  Failure? quotesFailure)?  $default,) {final _that = this;
switch (_that) {
case _WatchlistState() when $default != null:
return $default(_that.status,_that.items,_that.quotes,_that.failure,_that.editFailure,_that.quotesFailure);case _:
  return null;

}
}

}

/// @nodoc


class _WatchlistState extends WatchlistState {
  const _WatchlistState({this.status = WatchlistStatus.initial,  List<WatchlistItem> items = const <WatchlistItem>[],  Map<InstrumentId, Quote> quotes = const <InstrumentId, Quote>{}, this.failure, this.editFailure, this.quotesFailure}): _items = items,_quotes = quotes,super._();
  

@override@JsonKey() final  WatchlistStatus status;
 final  List<WatchlistItem> _items;
@override@JsonKey() List<WatchlistItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  Map<InstrumentId, Quote> _quotes;
@override@JsonKey() Map<InstrumentId, Quote> get quotes {
  if (_quotes is EqualUnmodifiableMapView) return _quotes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_quotes);
}

/// Why loading the list failed (status failure).
@override final  Failure? failure;
/// Why the last add, remove or move failed; the list is unchanged.
@override final  Failure? editFailure;
/// Why the last quote refresh failed; older quotes stay shown.
@override final  Failure? quotesFailure;

/// Create a copy of WatchlistState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WatchlistStateCopyWith<_WatchlistState> get copyWith => __$WatchlistStateCopyWithImpl<_WatchlistState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WatchlistState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.items, _items)&&const DeepCollectionEquality().equals(other.quotes, _quotes)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.editFailure, editFailure) || other.editFailure == editFailure)&&(identical(other.quotesFailure, quotesFailure) || other.quotesFailure == quotesFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_quotes),failure,editFailure,quotesFailure);
}

@override
String toString() {
    return 'WatchlistState(status: $status, items: $items, quotes: $quotes, failure: $failure, editFailure: $editFailure, quotesFailure: $quotesFailure)';
}


}

/// @nodoc
abstract mixin class _$WatchlistStateCopyWith<$Res> implements $WatchlistStateCopyWith<$Res> {
  factory _$WatchlistStateCopyWith(_WatchlistState value, $Res Function(_WatchlistState) _then) = __$WatchlistStateCopyWithImpl;
@override @useResult
$Res call({
 WatchlistStatus status, List<WatchlistItem> items, Map<InstrumentId, Quote> quotes, Failure? failure, Failure? editFailure, Failure? quotesFailure
});




}
/// @nodoc
class __$WatchlistStateCopyWithImpl<$Res>
    implements _$WatchlistStateCopyWith<$Res> {
  __$WatchlistStateCopyWithImpl(this._self, this._then);

  final _WatchlistState _self;
  final $Res Function(_WatchlistState) _then;

/// Create a copy of WatchlistState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? items = null,Object? quotes = null,Object? failure = freezed,Object? editFailure = freezed,Object? quotesFailure = freezed,}) {
  return _then(_WatchlistState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as WatchlistStatus,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<WatchlistItem>,quotes: null == quotes ? _self._quotes : quotes // ignore: cast_nullable_to_non_nullable
as Map<InstrumentId, Quote>,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,editFailure: freezed == editFailure ? _self.editFailure : editFailure // ignore: cast_nullable_to_non_nullable
as Failure?,quotesFailure: freezed == quotesFailure ? _self.quotesFailure : quotesFailure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
