// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'drawings_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DrawingsState {

 DrawingsStatus get status; InstrumentId? get id; Timeframe get timeframe;/// Price decimals new drawings are made at.
 int get priceScale;/// The view of the engine's drawings, in paint order.
 List<Drawing> get drawings;/// Position outcomes on [timeframe], by drawing id.
 Map<String, PositionResult> get outcomes; List<DrawingStep> get undo; List<DrawingStep> get redo;/// Bumped when [drawings] changed other than by the chart's own edit
/// (load, undo, redo, a failed save), so the chart takes the list.
 int get revision;/// A load or save failed; the list is what the engine has.
 Failure? get failure;
/// Create a copy of DrawingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DrawingsStateCopyWith<DrawingsState> get copyWith => _$DrawingsStateCopyWithImpl<DrawingsState>(this as DrawingsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DrawingsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DrawingsState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.timeframe, _this.timeframe) || other.timeframe == _this.timeframe)&&(identical(other.priceScale, _this.priceScale) || other.priceScale == _this.priceScale)&&const DeepCollectionEquality().equals(other.drawings, _this.drawings)&&const DeepCollectionEquality().equals(other.outcomes, _this.outcomes)&&const DeepCollectionEquality().equals(other.undo, _this.undo)&&const DeepCollectionEquality().equals(other.redo, _this.redo)&&(identical(other.revision, _this.revision) || other.revision == _this.revision)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as DrawingsState;
  return Object.hash(runtimeType,_this.status,_this.id,_this.timeframe,_this.priceScale,const DeepCollectionEquality().hash(_this.drawings),const DeepCollectionEquality().hash(_this.outcomes),const DeepCollectionEquality().hash(_this.undo),const DeepCollectionEquality().hash(_this.redo),_this.revision,_this.failure);
}

@override
String toString() {
  final _this = this as DrawingsState;
  return 'DrawingsState(status: ${_this.status}, id: ${_this.id}, timeframe: ${_this.timeframe}, priceScale: ${_this.priceScale}, drawings: ${_this.drawings}, outcomes: ${_this.outcomes}, undo: ${_this.undo}, redo: ${_this.redo}, revision: ${_this.revision}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $DrawingsStateCopyWith<$Res>  {
  factory $DrawingsStateCopyWith(DrawingsState value, $Res Function(DrawingsState) _then) = _$DrawingsStateCopyWithImpl;
@useResult
$Res call({
 DrawingsStatus status, InstrumentId? id, Timeframe timeframe, int priceScale, List<Drawing> drawings, Map<String, PositionResult> outcomes, List<DrawingStep> undo, List<DrawingStep> redo, int revision, Failure? failure
});




}
/// @nodoc
class _$DrawingsStateCopyWithImpl<$Res>
    implements $DrawingsStateCopyWith<$Res> {
  _$DrawingsStateCopyWithImpl(this._self, this._then);

  final DrawingsState _self;
  final $Res Function(DrawingsState) _then;

/// Create a copy of DrawingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? id = freezed,Object? timeframe = null,Object? priceScale = null,Object? drawings = null,Object? outcomes = null,Object? undo = null,Object? redo = null,Object? revision = null,Object? failure = freezed,}) {
  return _then(DrawingsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DrawingsStatus,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as InstrumentId?,timeframe: null == timeframe ? _self.timeframe : timeframe // ignore: cast_nullable_to_non_nullable
as Timeframe,priceScale: null == priceScale ? _self.priceScale : priceScale // ignore: cast_nullable_to_non_nullable
as int,drawings: null == drawings ? _self.drawings : drawings // ignore: cast_nullable_to_non_nullable
as List<Drawing>,outcomes: null == outcomes ? _self.outcomes : outcomes // ignore: cast_nullable_to_non_nullable
as Map<String, PositionResult>,undo: null == undo ? _self.undo : undo // ignore: cast_nullable_to_non_nullable
as List<DrawingStep>,redo: null == redo ? _self.redo : redo // ignore: cast_nullable_to_non_nullable
as List<DrawingStep>,revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [DrawingsState].
extension DrawingsStatePatterns on DrawingsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DrawingsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DrawingsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DrawingsState value)  $default,){
final _that = this;
switch (_that) {
case _DrawingsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DrawingsState value)?  $default,){
final _that = this;
switch (_that) {
case _DrawingsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DrawingsStatus status,  InstrumentId? id,  Timeframe timeframe,  int priceScale,  List<Drawing> drawings,  Map<String, PositionResult> outcomes,  List<DrawingStep> undo,  List<DrawingStep> redo,  int revision,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DrawingsState() when $default != null:
return $default(_that.status,_that.id,_that.timeframe,_that.priceScale,_that.drawings,_that.outcomes,_that.undo,_that.redo,_that.revision,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DrawingsStatus status,  InstrumentId? id,  Timeframe timeframe,  int priceScale,  List<Drawing> drawings,  Map<String, PositionResult> outcomes,  List<DrawingStep> undo,  List<DrawingStep> redo,  int revision,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _DrawingsState():
return $default(_that.status,_that.id,_that.timeframe,_that.priceScale,_that.drawings,_that.outcomes,_that.undo,_that.redo,_that.revision,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DrawingsStatus status,  InstrumentId? id,  Timeframe timeframe,  int priceScale,  List<Drawing> drawings,  Map<String, PositionResult> outcomes,  List<DrawingStep> undo,  List<DrawingStep> redo,  int revision,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _DrawingsState() when $default != null:
return $default(_that.status,_that.id,_that.timeframe,_that.priceScale,_that.drawings,_that.outcomes,_that.undo,_that.redo,_that.revision,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _DrawingsState extends DrawingsState {
  const _DrawingsState({this.status = DrawingsStatus.initial, this.id, this.timeframe = Timeframe.fallback, this.priceScale = 0,  List<Drawing> drawings = const <Drawing>[],  Map<String, PositionResult> outcomes = const <String, PositionResult>{},  List<DrawingStep> undo = const <DrawingStep>[],  List<DrawingStep> redo = const <DrawingStep>[], this.revision = 0, this.failure}): _drawings = drawings,_outcomes = outcomes,_undo = undo,_redo = redo,super._();
  

@override@JsonKey() final  DrawingsStatus status;
@override final  InstrumentId? id;
@override@JsonKey() final  Timeframe timeframe;
/// Price decimals new drawings are made at.
@override@JsonKey() final  int priceScale;
/// The view of the engine's drawings, in paint order.
 final  List<Drawing> _drawings;
/// The view of the engine's drawings, in paint order.
@override@JsonKey() List<Drawing> get drawings {
  if (_drawings is EqualUnmodifiableListView) return _drawings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_drawings);
}

/// Position outcomes on [timeframe], by drawing id.
 final  Map<String, PositionResult> _outcomes;
/// Position outcomes on [timeframe], by drawing id.
@override@JsonKey() Map<String, PositionResult> get outcomes {
  if (_outcomes is EqualUnmodifiableMapView) return _outcomes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_outcomes);
}

 final  List<DrawingStep> _undo;
@override@JsonKey() List<DrawingStep> get undo {
  if (_undo is EqualUnmodifiableListView) return _undo;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_undo);
}

 final  List<DrawingStep> _redo;
@override@JsonKey() List<DrawingStep> get redo {
  if (_redo is EqualUnmodifiableListView) return _redo;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_redo);
}

/// Bumped when [drawings] changed other than by the chart's own edit
/// (load, undo, redo, a failed save), so the chart takes the list.
@override@JsonKey() final  int revision;
/// A load or save failed; the list is what the engine has.
@override final  Failure? failure;

/// Create a copy of DrawingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DrawingsStateCopyWith<_DrawingsState> get copyWith => __$DrawingsStateCopyWithImpl<_DrawingsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DrawingsState&&(identical(other.status, status) || other.status == status)&&(identical(other.id, id) || other.id == id)&&(identical(other.timeframe, timeframe) || other.timeframe == timeframe)&&(identical(other.priceScale, priceScale) || other.priceScale == priceScale)&&const DeepCollectionEquality().equals(other.drawings, _drawings)&&const DeepCollectionEquality().equals(other.outcomes, _outcomes)&&const DeepCollectionEquality().equals(other.undo, _undo)&&const DeepCollectionEquality().equals(other.redo, _redo)&&(identical(other.revision, revision) || other.revision == revision)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,id,timeframe,priceScale,const DeepCollectionEquality().hash(_drawings),const DeepCollectionEquality().hash(_outcomes),const DeepCollectionEquality().hash(_undo),const DeepCollectionEquality().hash(_redo),revision,failure);
}

@override
String toString() {
    return 'DrawingsState(status: $status, id: $id, timeframe: $timeframe, priceScale: $priceScale, drawings: $drawings, outcomes: $outcomes, undo: $undo, redo: $redo, revision: $revision, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$DrawingsStateCopyWith<$Res> implements $DrawingsStateCopyWith<$Res> {
  factory _$DrawingsStateCopyWith(_DrawingsState value, $Res Function(_DrawingsState) _then) = __$DrawingsStateCopyWithImpl;
@override @useResult
$Res call({
 DrawingsStatus status, InstrumentId? id, Timeframe timeframe, int priceScale, List<Drawing> drawings, Map<String, PositionResult> outcomes, List<DrawingStep> undo, List<DrawingStep> redo, int revision, Failure? failure
});




}
/// @nodoc
class __$DrawingsStateCopyWithImpl<$Res>
    implements _$DrawingsStateCopyWith<$Res> {
  __$DrawingsStateCopyWithImpl(this._self, this._then);

  final _DrawingsState _self;
  final $Res Function(_DrawingsState) _then;

/// Create a copy of DrawingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? id = freezed,Object? timeframe = null,Object? priceScale = null,Object? drawings = null,Object? outcomes = null,Object? undo = null,Object? redo = null,Object? revision = null,Object? failure = freezed,}) {
  return _then(_DrawingsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DrawingsStatus,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as InstrumentId?,timeframe: null == timeframe ? _self.timeframe : timeframe // ignore: cast_nullable_to_non_nullable
as Timeframe,priceScale: null == priceScale ? _self.priceScale : priceScale // ignore: cast_nullable_to_non_nullable
as int,drawings: null == drawings ? _self._drawings : drawings // ignore: cast_nullable_to_non_nullable
as List<Drawing>,outcomes: null == outcomes ? _self._outcomes : outcomes // ignore: cast_nullable_to_non_nullable
as Map<String, PositionResult>,undo: null == undo ? _self._undo : undo // ignore: cast_nullable_to_non_nullable
as List<DrawingStep>,redo: null == redo ? _self._redo : redo // ignore: cast_nullable_to_non_nullable
as List<DrawingStep>,revision: null == revision ? _self.revision : revision // ignore: cast_nullable_to_non_nullable
as int,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
