// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chart_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChartState {

 ChartStatus get status; InstrumentId? get id; Timeframe get timeframe; Instrument? get instrument;/// The view of the engine's candles, ascending by open time.
 List<Candle> get candles;/// Bumped when [candles] were replaced as a whole (new chart, backfill
/// reset), so the renderer resets instead of merging.
 int get seriesId; bool get atHistoryStart; bool get loadingOlder;/// Bumped when an older page failed, so the renderer may ask again.
 int get olderFailures; LiveStatus get live;/// The exchange failed and the cache is shown.
 String? get warning;/// The pair's module is off: cache only, no live stream.
 String? get moduleOff; Failure? get failure;
/// Create a copy of ChartState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChartStateCopyWith<ChartState> get copyWith => _$ChartStateCopyWithImpl<ChartState>(this as ChartState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChartState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChartState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.timeframe, _this.timeframe) || other.timeframe == _this.timeframe)&&(identical(other.instrument, _this.instrument) || other.instrument == _this.instrument)&&const DeepCollectionEquality().equals(other.candles, _this.candles)&&(identical(other.seriesId, _this.seriesId) || other.seriesId == _this.seriesId)&&(identical(other.atHistoryStart, _this.atHistoryStart) || other.atHistoryStart == _this.atHistoryStart)&&(identical(other.loadingOlder, _this.loadingOlder) || other.loadingOlder == _this.loadingOlder)&&(identical(other.olderFailures, _this.olderFailures) || other.olderFailures == _this.olderFailures)&&(identical(other.live, _this.live) || other.live == _this.live)&&(identical(other.warning, _this.warning) || other.warning == _this.warning)&&(identical(other.moduleOff, _this.moduleOff) || other.moduleOff == _this.moduleOff)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as ChartState;
  return Object.hash(runtimeType,_this.status,_this.id,_this.timeframe,_this.instrument,const DeepCollectionEquality().hash(_this.candles),_this.seriesId,_this.atHistoryStart,_this.loadingOlder,_this.olderFailures,_this.live,_this.warning,_this.moduleOff,_this.failure);
}

@override
String toString() {
  final _this = this as ChartState;
  return 'ChartState(status: ${_this.status}, id: ${_this.id}, timeframe: ${_this.timeframe}, instrument: ${_this.instrument}, candles: ${_this.candles}, seriesId: ${_this.seriesId}, atHistoryStart: ${_this.atHistoryStart}, loadingOlder: ${_this.loadingOlder}, olderFailures: ${_this.olderFailures}, live: ${_this.live}, warning: ${_this.warning}, moduleOff: ${_this.moduleOff}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $ChartStateCopyWith<$Res>  {
  factory $ChartStateCopyWith(ChartState value, $Res Function(ChartState) _then) = _$ChartStateCopyWithImpl;
@useResult
$Res call({
 ChartStatus status, InstrumentId? id, Timeframe timeframe, Instrument? instrument, List<Candle> candles, int seriesId, bool atHistoryStart, bool loadingOlder, int olderFailures, LiveStatus live, String? warning, String? moduleOff, Failure? failure
});




}
/// @nodoc
class _$ChartStateCopyWithImpl<$Res>
    implements $ChartStateCopyWith<$Res> {
  _$ChartStateCopyWithImpl(this._self, this._then);

  final ChartState _self;
  final $Res Function(ChartState) _then;

/// Create a copy of ChartState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? id = freezed,Object? timeframe = null,Object? instrument = freezed,Object? candles = null,Object? seriesId = null,Object? atHistoryStart = null,Object? loadingOlder = null,Object? olderFailures = null,Object? live = null,Object? warning = freezed,Object? moduleOff = freezed,Object? failure = freezed,}) {
  return _then(ChartState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ChartStatus,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as InstrumentId?,timeframe: null == timeframe ? _self.timeframe : timeframe // ignore: cast_nullable_to_non_nullable
as Timeframe,instrument: freezed == instrument ? _self.instrument : instrument // ignore: cast_nullable_to_non_nullable
as Instrument?,candles: null == candles ? _self.candles : candles // ignore: cast_nullable_to_non_nullable
as List<Candle>,seriesId: null == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as int,atHistoryStart: null == atHistoryStart ? _self.atHistoryStart : atHistoryStart // ignore: cast_nullable_to_non_nullable
as bool,loadingOlder: null == loadingOlder ? _self.loadingOlder : loadingOlder // ignore: cast_nullable_to_non_nullable
as bool,olderFailures: null == olderFailures ? _self.olderFailures : olderFailures // ignore: cast_nullable_to_non_nullable
as int,live: null == live ? _self.live : live // ignore: cast_nullable_to_non_nullable
as LiveStatus,warning: freezed == warning ? _self.warning : warning // ignore: cast_nullable_to_non_nullable
as String?,moduleOff: freezed == moduleOff ? _self.moduleOff : moduleOff // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChartState].
extension ChartStatePatterns on ChartState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChartState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChartState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChartState value)  $default,){
final _that = this;
switch (_that) {
case _ChartState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChartState value)?  $default,){
final _that = this;
switch (_that) {
case _ChartState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ChartStatus status,  InstrumentId? id,  Timeframe timeframe,  Instrument? instrument,  List<Candle> candles,  int seriesId,  bool atHistoryStart,  bool loadingOlder,  int olderFailures,  LiveStatus live,  String? warning,  String? moduleOff,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChartState() when $default != null:
return $default(_that.status,_that.id,_that.timeframe,_that.instrument,_that.candles,_that.seriesId,_that.atHistoryStart,_that.loadingOlder,_that.olderFailures,_that.live,_that.warning,_that.moduleOff,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ChartStatus status,  InstrumentId? id,  Timeframe timeframe,  Instrument? instrument,  List<Candle> candles,  int seriesId,  bool atHistoryStart,  bool loadingOlder,  int olderFailures,  LiveStatus live,  String? warning,  String? moduleOff,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _ChartState():
return $default(_that.status,_that.id,_that.timeframe,_that.instrument,_that.candles,_that.seriesId,_that.atHistoryStart,_that.loadingOlder,_that.olderFailures,_that.live,_that.warning,_that.moduleOff,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ChartStatus status,  InstrumentId? id,  Timeframe timeframe,  Instrument? instrument,  List<Candle> candles,  int seriesId,  bool atHistoryStart,  bool loadingOlder,  int olderFailures,  LiveStatus live,  String? warning,  String? moduleOff,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ChartState() when $default != null:
return $default(_that.status,_that.id,_that.timeframe,_that.instrument,_that.candles,_that.seriesId,_that.atHistoryStart,_that.loadingOlder,_that.olderFailures,_that.live,_that.warning,_that.moduleOff,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ChartState implements ChartState {
  const _ChartState({this.status = ChartStatus.initial, this.id, this.timeframe = Timeframe.fallback, this.instrument,  List<Candle> candles = const <Candle>[], this.seriesId = 0, this.atHistoryStart = false, this.loadingOlder = false, this.olderFailures = 0, this.live = LiveStatus.off, this.warning, this.moduleOff, this.failure}): _candles = candles;
  

@override@JsonKey() final  ChartStatus status;
@override final  InstrumentId? id;
@override@JsonKey() final  Timeframe timeframe;
@override final  Instrument? instrument;
/// The view of the engine's candles, ascending by open time.
 final  List<Candle> _candles;
/// The view of the engine's candles, ascending by open time.
@override@JsonKey() List<Candle> get candles {
  if (_candles is EqualUnmodifiableListView) return _candles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_candles);
}

/// Bumped when [candles] were replaced as a whole (new chart, backfill
/// reset), so the renderer resets instead of merging.
@override@JsonKey() final  int seriesId;
@override@JsonKey() final  bool atHistoryStart;
@override@JsonKey() final  bool loadingOlder;
/// Bumped when an older page failed, so the renderer may ask again.
@override@JsonKey() final  int olderFailures;
@override@JsonKey() final  LiveStatus live;
/// The exchange failed and the cache is shown.
@override final  String? warning;
/// The pair's module is off: cache only, no live stream.
@override final  String? moduleOff;
@override final  Failure? failure;

/// Create a copy of ChartState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChartStateCopyWith<_ChartState> get copyWith => __$ChartStateCopyWithImpl<_ChartState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChartState&&(identical(other.status, status) || other.status == status)&&(identical(other.id, id) || other.id == id)&&(identical(other.timeframe, timeframe) || other.timeframe == timeframe)&&(identical(other.instrument, instrument) || other.instrument == instrument)&&const DeepCollectionEquality().equals(other.candles, _candles)&&(identical(other.seriesId, seriesId) || other.seriesId == seriesId)&&(identical(other.atHistoryStart, atHistoryStart) || other.atHistoryStart == atHistoryStart)&&(identical(other.loadingOlder, loadingOlder) || other.loadingOlder == loadingOlder)&&(identical(other.olderFailures, olderFailures) || other.olderFailures == olderFailures)&&(identical(other.live, live) || other.live == live)&&(identical(other.warning, warning) || other.warning == warning)&&(identical(other.moduleOff, moduleOff) || other.moduleOff == moduleOff)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,id,timeframe,instrument,const DeepCollectionEquality().hash(_candles),seriesId,atHistoryStart,loadingOlder,olderFailures,live,warning,moduleOff,failure);
}

@override
String toString() {
    return 'ChartState(status: $status, id: $id, timeframe: $timeframe, instrument: $instrument, candles: $candles, seriesId: $seriesId, atHistoryStart: $atHistoryStart, loadingOlder: $loadingOlder, olderFailures: $olderFailures, live: $live, warning: $warning, moduleOff: $moduleOff, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ChartStateCopyWith<$Res> implements $ChartStateCopyWith<$Res> {
  factory _$ChartStateCopyWith(_ChartState value, $Res Function(_ChartState) _then) = __$ChartStateCopyWithImpl;
@override @useResult
$Res call({
 ChartStatus status, InstrumentId? id, Timeframe timeframe, Instrument? instrument, List<Candle> candles, int seriesId, bool atHistoryStart, bool loadingOlder, int olderFailures, LiveStatus live, String? warning, String? moduleOff, Failure? failure
});




}
/// @nodoc
class __$ChartStateCopyWithImpl<$Res>
    implements _$ChartStateCopyWith<$Res> {
  __$ChartStateCopyWithImpl(this._self, this._then);

  final _ChartState _self;
  final $Res Function(_ChartState) _then;

/// Create a copy of ChartState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? id = freezed,Object? timeframe = null,Object? instrument = freezed,Object? candles = null,Object? seriesId = null,Object? atHistoryStart = null,Object? loadingOlder = null,Object? olderFailures = null,Object? live = null,Object? warning = freezed,Object? moduleOff = freezed,Object? failure = freezed,}) {
  return _then(_ChartState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ChartStatus,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as InstrumentId?,timeframe: null == timeframe ? _self.timeframe : timeframe // ignore: cast_nullable_to_non_nullable
as Timeframe,instrument: freezed == instrument ? _self.instrument : instrument // ignore: cast_nullable_to_non_nullable
as Instrument?,candles: null == candles ? _self._candles : candles // ignore: cast_nullable_to_non_nullable
as List<Candle>,seriesId: null == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as int,atHistoryStart: null == atHistoryStart ? _self.atHistoryStart : atHistoryStart // ignore: cast_nullable_to_non_nullable
as bool,loadingOlder: null == loadingOlder ? _self.loadingOlder : loadingOlder // ignore: cast_nullable_to_non_nullable
as bool,olderFailures: null == olderFailures ? _self.olderFailures : olderFailures // ignore: cast_nullable_to_non_nullable
as int,live: null == live ? _self.live : live // ignore: cast_nullable_to_non_nullable
as LiveStatus,warning: freezed == warning ? _self.warning : warning // ignore: cast_nullable_to_non_nullable
as String?,moduleOff: freezed == moduleOff ? _self.moduleOff : moduleOff // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}


}

// dart format on
