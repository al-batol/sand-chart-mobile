// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'alerts_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AlertsState {

 AlertsStatus get status; List<PriceAlert> get alerts;/// The engine's message when [status] is failure.
 String? get error;/// The last alert that fired, until [AlertsCubit.firedHandled].
 PriceAlert? get fired;/// A tapped notification, until [AlertsCubit.tapHandled].
 AlertTap? get tap;
/// Create a copy of AlertsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlertsStateCopyWith<AlertsState> get copyWith => _$AlertsStateCopyWithImpl<AlertsState>(this as AlertsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AlertsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AlertsState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.alerts, _this.alerts)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.fired, _this.fired) || other.fired == _this.fired)&&(identical(other.tap, _this.tap) || other.tap == _this.tap));
}


@override
int get hashCode {
  final _this = this as AlertsState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.alerts),_this.error,_this.fired,_this.tap);
}

@override
String toString() {
  final _this = this as AlertsState;
  return 'AlertsState(status: ${_this.status}, alerts: ${_this.alerts}, error: ${_this.error}, fired: ${_this.fired}, tap: ${_this.tap})';
}


}

/// @nodoc
abstract mixin class $AlertsStateCopyWith<$Res>  {
  factory $AlertsStateCopyWith(AlertsState value, $Res Function(AlertsState) _then) = _$AlertsStateCopyWithImpl;
@useResult
$Res call({
 AlertsStatus status, List<PriceAlert> alerts, String? error, PriceAlert? fired, AlertTap? tap
});




}
/// @nodoc
class _$AlertsStateCopyWithImpl<$Res>
    implements $AlertsStateCopyWith<$Res> {
  _$AlertsStateCopyWithImpl(this._self, this._then);

  final AlertsState _self;
  final $Res Function(AlertsState) _then;

/// Create a copy of AlertsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? alerts = null,Object? error = freezed,Object? fired = freezed,Object? tap = freezed,}) {
  return _then(AlertsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AlertsStatus,alerts: null == alerts ? _self.alerts : alerts // ignore: cast_nullable_to_non_nullable
as List<PriceAlert>,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,fired: freezed == fired ? _self.fired : fired // ignore: cast_nullable_to_non_nullable
as PriceAlert?,tap: freezed == tap ? _self.tap : tap // ignore: cast_nullable_to_non_nullable
as AlertTap?,
  ));
}

}


/// Adds pattern-matching-related methods to [AlertsState].
extension AlertsStatePatterns on AlertsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AlertsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AlertsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AlertsState value)  $default,){
final _that = this;
switch (_that) {
case _AlertsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AlertsState value)?  $default,){
final _that = this;
switch (_that) {
case _AlertsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AlertsStatus status,  List<PriceAlert> alerts,  String? error,  PriceAlert? fired,  AlertTap? tap)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AlertsState() when $default != null:
return $default(_that.status,_that.alerts,_that.error,_that.fired,_that.tap);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AlertsStatus status,  List<PriceAlert> alerts,  String? error,  PriceAlert? fired,  AlertTap? tap)  $default,) {final _that = this;
switch (_that) {
case _AlertsState():
return $default(_that.status,_that.alerts,_that.error,_that.fired,_that.tap);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AlertsStatus status,  List<PriceAlert> alerts,  String? error,  PriceAlert? fired,  AlertTap? tap)?  $default,) {final _that = this;
switch (_that) {
case _AlertsState() when $default != null:
return $default(_that.status,_that.alerts,_that.error,_that.fired,_that.tap);case _:
  return null;

}
}

}

/// @nodoc


class _AlertsState extends AlertsState {
  const _AlertsState({this.status = AlertsStatus.initial,  List<PriceAlert> alerts = const <PriceAlert>[], this.error, this.fired, this.tap}): _alerts = alerts,super._();
  

@override@JsonKey() final  AlertsStatus status;
 final  List<PriceAlert> _alerts;
@override@JsonKey() List<PriceAlert> get alerts {
  if (_alerts is EqualUnmodifiableListView) return _alerts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_alerts);
}

/// The engine's message when [status] is failure.
@override final  String? error;
/// The last alert that fired, until [AlertsCubit.firedHandled].
@override final  PriceAlert? fired;
/// A tapped notification, until [AlertsCubit.tapHandled].
@override final  AlertTap? tap;

/// Create a copy of AlertsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlertsStateCopyWith<_AlertsState> get copyWith => __$AlertsStateCopyWithImpl<_AlertsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AlertsState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.alerts, _alerts)&&(identical(other.error, error) || other.error == error)&&(identical(other.fired, fired) || other.fired == fired)&&(identical(other.tap, tap) || other.tap == tap));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_alerts),error,fired,tap);
}

@override
String toString() {
    return 'AlertsState(status: $status, alerts: $alerts, error: $error, fired: $fired, tap: $tap)';
}


}

/// @nodoc
abstract mixin class _$AlertsStateCopyWith<$Res> implements $AlertsStateCopyWith<$Res> {
  factory _$AlertsStateCopyWith(_AlertsState value, $Res Function(_AlertsState) _then) = __$AlertsStateCopyWithImpl;
@override @useResult
$Res call({
 AlertsStatus status, List<PriceAlert> alerts, String? error, PriceAlert? fired, AlertTap? tap
});




}
/// @nodoc
class __$AlertsStateCopyWithImpl<$Res>
    implements _$AlertsStateCopyWith<$Res> {
  __$AlertsStateCopyWithImpl(this._self, this._then);

  final _AlertsState _self;
  final $Res Function(_AlertsState) _then;

/// Create a copy of AlertsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? alerts = null,Object? error = freezed,Object? fired = freezed,Object? tap = freezed,}) {
  return _then(_AlertsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AlertsStatus,alerts: null == alerts ? _self._alerts : alerts // ignore: cast_nullable_to_non_nullable
as List<PriceAlert>,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,fired: freezed == fired ? _self.fired : fired // ignore: cast_nullable_to_non_nullable
as PriceAlert?,tap: freezed == tap ? _self.tap : tap // ignore: cast_nullable_to_non_nullable
as AlertTap?,
  ));
}


}

// dart format on
