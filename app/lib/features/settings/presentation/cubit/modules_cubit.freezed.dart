// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'modules_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ModulesState {

 ModulesStatus get status; List<EngineModule> get modules;/// Id of the module being switched or cleared.
 String? get busy; Failure? get failure; ModulesNotice? get notice;
/// Create a copy of ModulesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModulesStateCopyWith<ModulesState> get copyWith => _$ModulesStateCopyWithImpl<ModulesState>(this as ModulesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ModulesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModulesState&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.modules, _this.modules)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.notice, _this.notice) || other.notice == _this.notice));
}


@override
int get hashCode {
  final _this = this as ModulesState;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.modules),_this.busy,_this.failure,_this.notice);
}

@override
String toString() {
  final _this = this as ModulesState;
  return 'ModulesState(status: ${_this.status}, modules: ${_this.modules}, busy: ${_this.busy}, failure: ${_this.failure}, notice: ${_this.notice})';
}


}

/// @nodoc
abstract mixin class $ModulesStateCopyWith<$Res>  {
  factory $ModulesStateCopyWith(ModulesState value, $Res Function(ModulesState) _then) = _$ModulesStateCopyWithImpl;
@useResult
$Res call({
 ModulesStatus status, List<EngineModule> modules, String? busy, Failure? failure, ModulesNotice? notice
});




}
/// @nodoc
class _$ModulesStateCopyWithImpl<$Res>
    implements $ModulesStateCopyWith<$Res> {
  _$ModulesStateCopyWithImpl(this._self, this._then);

  final ModulesState _self;
  final $Res Function(ModulesState) _then;

/// Create a copy of ModulesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? modules = null,Object? busy = freezed,Object? failure = freezed,Object? notice = freezed,}) {
  return _then(ModulesState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ModulesStatus,modules: null == modules ? _self.modules : modules // ignore: cast_nullable_to_non_nullable
as List<EngineModule>,busy: freezed == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as ModulesNotice?,
  ));
}

}


/// Adds pattern-matching-related methods to [ModulesState].
extension ModulesStatePatterns on ModulesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModulesState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModulesState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModulesState value)  $default,){
final _that = this;
switch (_that) {
case _ModulesState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModulesState value)?  $default,){
final _that = this;
switch (_that) {
case _ModulesState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ModulesStatus status,  List<EngineModule> modules,  String? busy,  Failure? failure,  ModulesNotice? notice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModulesState() when $default != null:
return $default(_that.status,_that.modules,_that.busy,_that.failure,_that.notice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ModulesStatus status,  List<EngineModule> modules,  String? busy,  Failure? failure,  ModulesNotice? notice)  $default,) {final _that = this;
switch (_that) {
case _ModulesState():
return $default(_that.status,_that.modules,_that.busy,_that.failure,_that.notice);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ModulesStatus status,  List<EngineModule> modules,  String? busy,  Failure? failure,  ModulesNotice? notice)?  $default,) {final _that = this;
switch (_that) {
case _ModulesState() when $default != null:
return $default(_that.status,_that.modules,_that.busy,_that.failure,_that.notice);case _:
  return null;

}
}

}

/// @nodoc


class _ModulesState implements ModulesState {
  const _ModulesState({this.status = ModulesStatus.initial,  List<EngineModule> modules = const <EngineModule>[], this.busy, this.failure, this.notice}): _modules = modules;
  

@override@JsonKey() final  ModulesStatus status;
 final  List<EngineModule> _modules;
@override@JsonKey() List<EngineModule> get modules {
  if (_modules is EqualUnmodifiableListView) return _modules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_modules);
}

/// Id of the module being switched or cleared.
@override final  String? busy;
@override final  Failure? failure;
@override final  ModulesNotice? notice;

/// Create a copy of ModulesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModulesStateCopyWith<_ModulesState> get copyWith => __$ModulesStateCopyWithImpl<_ModulesState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModulesState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.modules, _modules)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.notice, notice) || other.notice == notice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_modules),busy,failure,notice);
}

@override
String toString() {
    return 'ModulesState(status: $status, modules: $modules, busy: $busy, failure: $failure, notice: $notice)';
}


}

/// @nodoc
abstract mixin class _$ModulesStateCopyWith<$Res> implements $ModulesStateCopyWith<$Res> {
  factory _$ModulesStateCopyWith(_ModulesState value, $Res Function(_ModulesState) _then) = __$ModulesStateCopyWithImpl;
@override @useResult
$Res call({
 ModulesStatus status, List<EngineModule> modules, String? busy, Failure? failure, ModulesNotice? notice
});




}
/// @nodoc
class __$ModulesStateCopyWithImpl<$Res>
    implements _$ModulesStateCopyWith<$Res> {
  __$ModulesStateCopyWithImpl(this._self, this._then);

  final _ModulesState _self;
  final $Res Function(_ModulesState) _then;

/// Create a copy of ModulesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? modules = null,Object? busy = freezed,Object? failure = freezed,Object? notice = freezed,}) {
  return _then(_ModulesState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ModulesStatus,modules: null == modules ? _self._modules : modules // ignore: cast_nullable_to_non_nullable
as List<EngineModule>,busy: freezed == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as String?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as ModulesNotice?,
  ));
}


}

// dart format on
