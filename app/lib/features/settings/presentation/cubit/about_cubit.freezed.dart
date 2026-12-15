// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'about_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AboutState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AboutState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AboutState()';
}


}

/// @nodoc
class $AboutStateCopyWith<$Res>  {
$AboutStateCopyWith(AboutState _, $Res Function(AboutState) __);
}


/// Adds pattern-matching-related methods to [AboutState].
extension AboutStatePatterns on AboutState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AboutInitial value)?  initial,TResult Function( AboutLoading value)?  loading,TResult Function( AboutReady value)?  ready,TResult Function( AboutFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AboutInitial() when initial != null:
return initial(_that);case AboutLoading() when loading != null:
return loading(_that);case AboutReady() when ready != null:
return ready(_that);case AboutFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AboutInitial value)  initial,required TResult Function( AboutLoading value)  loading,required TResult Function( AboutReady value)  ready,required TResult Function( AboutFailure value)  failure,}){
final _that = this;
switch (_that) {
case AboutInitial():
return initial(_that);case AboutLoading():
return loading(_that);case AboutReady():
return ready(_that);case AboutFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AboutInitial value)?  initial,TResult? Function( AboutLoading value)?  loading,TResult? Function( AboutReady value)?  ready,TResult? Function( AboutFailure value)?  failure,}){
final _that = this;
switch (_that) {
case AboutInitial() when initial != null:
return initial(_that);case AboutLoading() when loading != null:
return loading(_that);case AboutReady() when ready != null:
return ready(_that);case AboutFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( AppInfo info)?  ready,TResult Function( String message)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AboutInitial() when initial != null:
return initial();case AboutLoading() when loading != null:
return loading();case AboutReady() when ready != null:
return ready(_that.info);case AboutFailure() when failure != null:
return failure(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( AppInfo info)  ready,required TResult Function( String message)  failure,}) {final _that = this;
switch (_that) {
case AboutInitial():
return initial();case AboutLoading():
return loading();case AboutReady():
return ready(_that.info);case AboutFailure():
return failure(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( AppInfo info)?  ready,TResult? Function( String message)?  failure,}) {final _that = this;
switch (_that) {
case AboutInitial() when initial != null:
return initial();case AboutLoading() when loading != null:
return loading();case AboutReady() when ready != null:
return ready(_that.info);case AboutFailure() when failure != null:
return failure(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class AboutInitial implements AboutState {
  const AboutInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AboutInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AboutState.initial()';
}


}




/// @nodoc


class AboutLoading implements AboutState {
  const AboutLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AboutLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AboutState.loading()';
}


}




/// @nodoc


class AboutReady implements AboutState {
  const AboutReady(this.info);
  

 final  AppInfo info;

/// Create a copy of AboutState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AboutReadyCopyWith<AboutReady> get copyWith => _$AboutReadyCopyWithImpl<AboutReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AboutReady&&(identical(other.info, info) || other.info == info));
}


@override
int get hashCode {
    return Object.hash(runtimeType,info);
}

@override
String toString() {
    return 'AboutState.ready(info: $info)';
}


}

/// @nodoc
abstract mixin class $AboutReadyCopyWith<$Res> implements $AboutStateCopyWith<$Res> {
  factory $AboutReadyCopyWith(AboutReady value, $Res Function(AboutReady) _then) = _$AboutReadyCopyWithImpl;
@useResult
$Res call({
 AppInfo info
});




}
/// @nodoc
class _$AboutReadyCopyWithImpl<$Res>
    implements $AboutReadyCopyWith<$Res> {
  _$AboutReadyCopyWithImpl(this._self, this._then);

  final AboutReady _self;
  final $Res Function(AboutReady) _then;

/// Create a copy of AboutState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? info = null,}) {
  return _then(AboutReady(
null == info ? _self.info : info // ignore: cast_nullable_to_non_nullable
as AppInfo,
  ));
}


}

/// @nodoc


class AboutFailure implements AboutState {
  const AboutFailure(this.message);
  

 final  String message;

/// Create a copy of AboutState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AboutFailureCopyWith<AboutFailure> get copyWith => _$AboutFailureCopyWithImpl<AboutFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AboutFailure&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'AboutState.failure(message: $message)';
}


}

/// @nodoc
abstract mixin class $AboutFailureCopyWith<$Res> implements $AboutStateCopyWith<$Res> {
  factory $AboutFailureCopyWith(AboutFailure value, $Res Function(AboutFailure) _then) = _$AboutFailureCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$AboutFailureCopyWithImpl<$Res>
    implements $AboutFailureCopyWith<$Res> {
  _$AboutFailureCopyWithImpl(this._self, this._then);

  final AboutFailure _self;
  final $Res Function(AboutFailure) _then;

/// Create a copy of AboutState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(AboutFailure(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
