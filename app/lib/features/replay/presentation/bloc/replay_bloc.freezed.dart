// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'replay_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReplayState {

 ReplayStatus get status; InstrumentId? get id;/// The chart's timeframe: the picker's, then the session's view.
 Timeframe get timeframe; Instrument? get instrument;/// Picker: the pair's bars. Session: every revealed bar of [timeframe].
 List<Candle> get bars;/// Bumped when [bars] were replaced as a whole, so the chart resets.
 int get seriesId; bool get atHistoryStart; bool get loadingOlder;/// The session as the engine last reported it; `null` while picking.
 ReplaySnapshot? get session;/// Every trade so far, closed ones first, the open one last.
 List<ReplayTrade> get trades; bool get playing; int get speed;/// A step or command is running.
 bool get busy;/// The session changed since it was opened, saved or shared.
 bool get unsaved;/// The last refusal or error, shown once; bumped [noticeId] each time.
 Failure? get failure;/// Orders the session cancelled by itself at the last step or command.
 List<ReplayCancelled> get newlyCancelled; int get noticeId;/// A file to share, set by an export until handled.
 ReplayFileData? get export;
/// Create a copy of ReplayState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReplayStateCopyWith<ReplayState> get copyWith => _$ReplayStateCopyWithImpl<ReplayState>(this as ReplayState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReplayState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReplayState&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.timeframe, _this.timeframe) || other.timeframe == _this.timeframe)&&(identical(other.instrument, _this.instrument) || other.instrument == _this.instrument)&&const DeepCollectionEquality().equals(other.bars, _this.bars)&&(identical(other.seriesId, _this.seriesId) || other.seriesId == _this.seriesId)&&(identical(other.atHistoryStart, _this.atHistoryStart) || other.atHistoryStart == _this.atHistoryStart)&&(identical(other.loadingOlder, _this.loadingOlder) || other.loadingOlder == _this.loadingOlder)&&(identical(other.session, _this.session) || other.session == _this.session)&&const DeepCollectionEquality().equals(other.trades, _this.trades)&&(identical(other.playing, _this.playing) || other.playing == _this.playing)&&(identical(other.speed, _this.speed) || other.speed == _this.speed)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.unsaved, _this.unsaved) || other.unsaved == _this.unsaved)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&const DeepCollectionEquality().equals(other.newlyCancelled, _this.newlyCancelled)&&(identical(other.noticeId, _this.noticeId) || other.noticeId == _this.noticeId)&&(identical(other.export, _this.export) || other.export == _this.export));
}


@override
int get hashCode {
  final _this = this as ReplayState;
  return Object.hash(runtimeType,_this.status,_this.id,_this.timeframe,_this.instrument,const DeepCollectionEquality().hash(_this.bars),_this.seriesId,_this.atHistoryStart,_this.loadingOlder,_this.session,const DeepCollectionEquality().hash(_this.trades),_this.playing,_this.speed,_this.busy,_this.unsaved,_this.failure,const DeepCollectionEquality().hash(_this.newlyCancelled),_this.noticeId,_this.export);
}

@override
String toString() {
  final _this = this as ReplayState;
  return 'ReplayState(status: ${_this.status}, id: ${_this.id}, timeframe: ${_this.timeframe}, instrument: ${_this.instrument}, bars: ${_this.bars}, seriesId: ${_this.seriesId}, atHistoryStart: ${_this.atHistoryStart}, loadingOlder: ${_this.loadingOlder}, session: ${_this.session}, trades: ${_this.trades}, playing: ${_this.playing}, speed: ${_this.speed}, busy: ${_this.busy}, unsaved: ${_this.unsaved}, failure: ${_this.failure}, newlyCancelled: ${_this.newlyCancelled}, noticeId: ${_this.noticeId}, export: ${_this.export})';
}


}

/// @nodoc
abstract mixin class $ReplayStateCopyWith<$Res>  {
  factory $ReplayStateCopyWith(ReplayState value, $Res Function(ReplayState) _then) = _$ReplayStateCopyWithImpl;
@useResult
$Res call({
 ReplayStatus status, InstrumentId? id, Timeframe timeframe, Instrument? instrument, List<Candle> bars, int seriesId, bool atHistoryStart, bool loadingOlder, ReplaySnapshot? session, List<ReplayTrade> trades, bool playing, int speed, bool busy, bool unsaved, Failure? failure, List<ReplayCancelled> newlyCancelled, int noticeId, ReplayFileData? export
});




}
/// @nodoc
class _$ReplayStateCopyWithImpl<$Res>
    implements $ReplayStateCopyWith<$Res> {
  _$ReplayStateCopyWithImpl(this._self, this._then);

  final ReplayState _self;
  final $Res Function(ReplayState) _then;

/// Create a copy of ReplayState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? id = freezed,Object? timeframe = null,Object? instrument = freezed,Object? bars = null,Object? seriesId = null,Object? atHistoryStart = null,Object? loadingOlder = null,Object? session = freezed,Object? trades = null,Object? playing = null,Object? speed = null,Object? busy = null,Object? unsaved = null,Object? failure = freezed,Object? newlyCancelled = null,Object? noticeId = null,Object? export = freezed,}) {
  return _then(ReplayState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReplayStatus,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as InstrumentId?,timeframe: null == timeframe ? _self.timeframe : timeframe // ignore: cast_nullable_to_non_nullable
as Timeframe,instrument: freezed == instrument ? _self.instrument : instrument // ignore: cast_nullable_to_non_nullable
as Instrument?,bars: null == bars ? _self.bars : bars // ignore: cast_nullable_to_non_nullable
as List<Candle>,seriesId: null == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as int,atHistoryStart: null == atHistoryStart ? _self.atHistoryStart : atHistoryStart // ignore: cast_nullable_to_non_nullable
as bool,loadingOlder: null == loadingOlder ? _self.loadingOlder : loadingOlder // ignore: cast_nullable_to_non_nullable
as bool,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as ReplaySnapshot?,trades: null == trades ? _self.trades : trades // ignore: cast_nullable_to_non_nullable
as List<ReplayTrade>,playing: null == playing ? _self.playing : playing // ignore: cast_nullable_to_non_nullable
as bool,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as int,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,unsaved: null == unsaved ? _self.unsaved : unsaved // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,newlyCancelled: null == newlyCancelled ? _self.newlyCancelled : newlyCancelled // ignore: cast_nullable_to_non_nullable
as List<ReplayCancelled>,noticeId: null == noticeId ? _self.noticeId : noticeId // ignore: cast_nullable_to_non_nullable
as int,export: freezed == export ? _self.export : export // ignore: cast_nullable_to_non_nullable
as ReplayFileData?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReplayState].
extension ReplayStatePatterns on ReplayState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReplayState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReplayState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReplayState value)  $default,){
final _that = this;
switch (_that) {
case _ReplayState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReplayState value)?  $default,){
final _that = this;
switch (_that) {
case _ReplayState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ReplayStatus status,  InstrumentId? id,  Timeframe timeframe,  Instrument? instrument,  List<Candle> bars,  int seriesId,  bool atHistoryStart,  bool loadingOlder,  ReplaySnapshot? session,  List<ReplayTrade> trades,  bool playing,  int speed,  bool busy,  bool unsaved,  Failure? failure,  List<ReplayCancelled> newlyCancelled,  int noticeId,  ReplayFileData? export)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReplayState() when $default != null:
return $default(_that.status,_that.id,_that.timeframe,_that.instrument,_that.bars,_that.seriesId,_that.atHistoryStart,_that.loadingOlder,_that.session,_that.trades,_that.playing,_that.speed,_that.busy,_that.unsaved,_that.failure,_that.newlyCancelled,_that.noticeId,_that.export);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ReplayStatus status,  InstrumentId? id,  Timeframe timeframe,  Instrument? instrument,  List<Candle> bars,  int seriesId,  bool atHistoryStart,  bool loadingOlder,  ReplaySnapshot? session,  List<ReplayTrade> trades,  bool playing,  int speed,  bool busy,  bool unsaved,  Failure? failure,  List<ReplayCancelled> newlyCancelled,  int noticeId,  ReplayFileData? export)  $default,) {final _that = this;
switch (_that) {
case _ReplayState():
return $default(_that.status,_that.id,_that.timeframe,_that.instrument,_that.bars,_that.seriesId,_that.atHistoryStart,_that.loadingOlder,_that.session,_that.trades,_that.playing,_that.speed,_that.busy,_that.unsaved,_that.failure,_that.newlyCancelled,_that.noticeId,_that.export);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ReplayStatus status,  InstrumentId? id,  Timeframe timeframe,  Instrument? instrument,  List<Candle> bars,  int seriesId,  bool atHistoryStart,  bool loadingOlder,  ReplaySnapshot? session,  List<ReplayTrade> trades,  bool playing,  int speed,  bool busy,  bool unsaved,  Failure? failure,  List<ReplayCancelled> newlyCancelled,  int noticeId,  ReplayFileData? export)?  $default,) {final _that = this;
switch (_that) {
case _ReplayState() when $default != null:
return $default(_that.status,_that.id,_that.timeframe,_that.instrument,_that.bars,_that.seriesId,_that.atHistoryStart,_that.loadingOlder,_that.session,_that.trades,_that.playing,_that.speed,_that.busy,_that.unsaved,_that.failure,_that.newlyCancelled,_that.noticeId,_that.export);case _:
  return null;

}
}

}

/// @nodoc


class _ReplayState extends ReplayState {
  const _ReplayState({this.status = ReplayStatus.initial, this.id, this.timeframe = Timeframe.fallback, this.instrument,  List<Candle> bars = const <Candle>[], this.seriesId = 0, this.atHistoryStart = false, this.loadingOlder = false, this.session,  List<ReplayTrade> trades = const <ReplayTrade>[], this.playing = false, this.speed = 1, this.busy = false, this.unsaved = false, this.failure,  List<ReplayCancelled> newlyCancelled = const <ReplayCancelled>[], this.noticeId = 0, this.export}): _bars = bars,_trades = trades,_newlyCancelled = newlyCancelled,super._();
  

@override@JsonKey() final  ReplayStatus status;
@override final  InstrumentId? id;
/// The chart's timeframe: the picker's, then the session's view.
@override@JsonKey() final  Timeframe timeframe;
@override final  Instrument? instrument;
/// Picker: the pair's bars. Session: every revealed bar of [timeframe].
 final  List<Candle> _bars;
/// Picker: the pair's bars. Session: every revealed bar of [timeframe].
@override@JsonKey() List<Candle> get bars {
  if (_bars is EqualUnmodifiableListView) return _bars;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bars);
}

/// Bumped when [bars] were replaced as a whole, so the chart resets.
@override@JsonKey() final  int seriesId;
@override@JsonKey() final  bool atHistoryStart;
@override@JsonKey() final  bool loadingOlder;
/// The session as the engine last reported it; `null` while picking.
@override final  ReplaySnapshot? session;
/// Every trade so far, closed ones first, the open one last.
 final  List<ReplayTrade> _trades;
/// Every trade so far, closed ones first, the open one last.
@override@JsonKey() List<ReplayTrade> get trades {
  if (_trades is EqualUnmodifiableListView) return _trades;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_trades);
}

@override@JsonKey() final  bool playing;
@override@JsonKey() final  int speed;
/// A step or command is running.
@override@JsonKey() final  bool busy;
/// The session changed since it was opened, saved or shared.
@override@JsonKey() final  bool unsaved;
/// The last refusal or error, shown once; bumped [noticeId] each time.
@override final  Failure? failure;
/// Orders the session cancelled by itself at the last step or command.
 final  List<ReplayCancelled> _newlyCancelled;
/// Orders the session cancelled by itself at the last step or command.
@override@JsonKey() List<ReplayCancelled> get newlyCancelled {
  if (_newlyCancelled is EqualUnmodifiableListView) return _newlyCancelled;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_newlyCancelled);
}

@override@JsonKey() final  int noticeId;
/// A file to share, set by an export until handled.
@override final  ReplayFileData? export;

/// Create a copy of ReplayState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReplayStateCopyWith<_ReplayState> get copyWith => __$ReplayStateCopyWithImpl<_ReplayState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReplayState&&(identical(other.status, status) || other.status == status)&&(identical(other.id, id) || other.id == id)&&(identical(other.timeframe, timeframe) || other.timeframe == timeframe)&&(identical(other.instrument, instrument) || other.instrument == instrument)&&const DeepCollectionEquality().equals(other.bars, _bars)&&(identical(other.seriesId, seriesId) || other.seriesId == seriesId)&&(identical(other.atHistoryStart, atHistoryStart) || other.atHistoryStart == atHistoryStart)&&(identical(other.loadingOlder, loadingOlder) || other.loadingOlder == loadingOlder)&&(identical(other.session, session) || other.session == session)&&const DeepCollectionEquality().equals(other.trades, _trades)&&(identical(other.playing, playing) || other.playing == playing)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.unsaved, unsaved) || other.unsaved == unsaved)&&(identical(other.failure, failure) || other.failure == failure)&&const DeepCollectionEquality().equals(other.newlyCancelled, _newlyCancelled)&&(identical(other.noticeId, noticeId) || other.noticeId == noticeId)&&(identical(other.export, export) || other.export == export));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,id,timeframe,instrument,const DeepCollectionEquality().hash(_bars),seriesId,atHistoryStart,loadingOlder,session,const DeepCollectionEquality().hash(_trades),playing,speed,busy,unsaved,failure,const DeepCollectionEquality().hash(_newlyCancelled),noticeId,export);
}

@override
String toString() {
    return 'ReplayState(status: $status, id: $id, timeframe: $timeframe, instrument: $instrument, bars: $bars, seriesId: $seriesId, atHistoryStart: $atHistoryStart, loadingOlder: $loadingOlder, session: $session, trades: $trades, playing: $playing, speed: $speed, busy: $busy, unsaved: $unsaved, failure: $failure, newlyCancelled: $newlyCancelled, noticeId: $noticeId, export: $export)';
}


}

/// @nodoc
abstract mixin class _$ReplayStateCopyWith<$Res> implements $ReplayStateCopyWith<$Res> {
  factory _$ReplayStateCopyWith(_ReplayState value, $Res Function(_ReplayState) _then) = __$ReplayStateCopyWithImpl;
@override @useResult
$Res call({
 ReplayStatus status, InstrumentId? id, Timeframe timeframe, Instrument? instrument, List<Candle> bars, int seriesId, bool atHistoryStart, bool loadingOlder, ReplaySnapshot? session, List<ReplayTrade> trades, bool playing, int speed, bool busy, bool unsaved, Failure? failure, List<ReplayCancelled> newlyCancelled, int noticeId, ReplayFileData? export
});




}
/// @nodoc
class __$ReplayStateCopyWithImpl<$Res>
    implements _$ReplayStateCopyWith<$Res> {
  __$ReplayStateCopyWithImpl(this._self, this._then);

  final _ReplayState _self;
  final $Res Function(_ReplayState) _then;

/// Create a copy of ReplayState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? id = freezed,Object? timeframe = null,Object? instrument = freezed,Object? bars = null,Object? seriesId = null,Object? atHistoryStart = null,Object? loadingOlder = null,Object? session = freezed,Object? trades = null,Object? playing = null,Object? speed = null,Object? busy = null,Object? unsaved = null,Object? failure = freezed,Object? newlyCancelled = null,Object? noticeId = null,Object? export = freezed,}) {
  return _then(_ReplayState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReplayStatus,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as InstrumentId?,timeframe: null == timeframe ? _self.timeframe : timeframe // ignore: cast_nullable_to_non_nullable
as Timeframe,instrument: freezed == instrument ? _self.instrument : instrument // ignore: cast_nullable_to_non_nullable
as Instrument?,bars: null == bars ? _self._bars : bars // ignore: cast_nullable_to_non_nullable
as List<Candle>,seriesId: null == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as int,atHistoryStart: null == atHistoryStart ? _self.atHistoryStart : atHistoryStart // ignore: cast_nullable_to_non_nullable
as bool,loadingOlder: null == loadingOlder ? _self.loadingOlder : loadingOlder // ignore: cast_nullable_to_non_nullable
as bool,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as ReplaySnapshot?,trades: null == trades ? _self._trades : trades // ignore: cast_nullable_to_non_nullable
as List<ReplayTrade>,playing: null == playing ? _self.playing : playing // ignore: cast_nullable_to_non_nullable
as bool,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as int,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,unsaved: null == unsaved ? _self.unsaved : unsaved // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,newlyCancelled: null == newlyCancelled ? _self._newlyCancelled : newlyCancelled // ignore: cast_nullable_to_non_nullable
as List<ReplayCancelled>,noticeId: null == noticeId ? _self.noticeId : noticeId // ignore: cast_nullable_to_non_nullable
as int,export: freezed == export ? _self.export : export // ignore: cast_nullable_to_non_nullable
as ReplayFileData?,
  ));
}


}

// dart format on
