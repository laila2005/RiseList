// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'parsed_task_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ParsedTaskDraft {

 String? get id; String get title; String get notes; String get category; int get priority; int get order; List<String> get subtasks; bool get isDone;/// Legacy: an ISO-8601 instant the model calculated itself, e.g.
/// "2026-06-28T17:00:00".
///
/// Kept so the app keeps working against a backend that has not been
/// redeployed yet. [rawWhen] supersedes it — models are measurably bad at
/// date arithmetic, and a wrong date arrives perfectly well-formed.
 String? get scheduledStart;/// The time expression **verbatim as the user said it** — "بكرة الصبح",
/// "الأسبوع الجاي", "next week". Resolved on-device by
/// [resolveArabicWhen], never by the model.
 String? get rawWhen;/// "start", "deadline" or "none". Absent on a legacy backend.
 String? get whenKind; int? get estimatedMinutes;
/// Create a copy of ParsedTaskDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParsedTaskDraftCopyWith<ParsedTaskDraft> get copyWith => _$ParsedTaskDraftCopyWithImpl<ParsedTaskDraft>(this as ParsedTaskDraft, _$identity);

  /// Serializes this ParsedTaskDraft to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParsedTaskDraft&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.category, category) || other.category == category)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.order, order) || other.order == order)&&const DeepCollectionEquality().equals(other.subtasks, subtasks)&&(identical(other.isDone, isDone) || other.isDone == isDone)&&(identical(other.scheduledStart, scheduledStart) || other.scheduledStart == scheduledStart)&&(identical(other.rawWhen, rawWhen) || other.rawWhen == rawWhen)&&(identical(other.whenKind, whenKind) || other.whenKind == whenKind)&&(identical(other.estimatedMinutes, estimatedMinutes) || other.estimatedMinutes == estimatedMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,notes,category,priority,order,const DeepCollectionEquality().hash(subtasks),isDone,scheduledStart,rawWhen,whenKind,estimatedMinutes);

@override
String toString() {
  return 'ParsedTaskDraft(id: $id, title: $title, notes: $notes, category: $category, priority: $priority, order: $order, subtasks: $subtasks, isDone: $isDone, scheduledStart: $scheduledStart, rawWhen: $rawWhen, whenKind: $whenKind, estimatedMinutes: $estimatedMinutes)';
}


}

/// @nodoc
abstract mixin class $ParsedTaskDraftCopyWith<$Res>  {
  factory $ParsedTaskDraftCopyWith(ParsedTaskDraft value, $Res Function(ParsedTaskDraft) _then) = _$ParsedTaskDraftCopyWithImpl;
@useResult
$Res call({
 String? id, String title, String notes, String category, int priority, int order, List<String> subtasks, bool isDone, String? scheduledStart, String? rawWhen, String? whenKind, int? estimatedMinutes
});




}
/// @nodoc
class _$ParsedTaskDraftCopyWithImpl<$Res>
    implements $ParsedTaskDraftCopyWith<$Res> {
  _$ParsedTaskDraftCopyWithImpl(this._self, this._then);

  final ParsedTaskDraft _self;
  final $Res Function(ParsedTaskDraft) _then;

/// Create a copy of ParsedTaskDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? title = null,Object? notes = null,Object? category = null,Object? priority = null,Object? order = null,Object? subtasks = null,Object? isDone = null,Object? scheduledStart = freezed,Object? rawWhen = freezed,Object? whenKind = freezed,Object? estimatedMinutes = freezed,}) {
  return _then(_self.copyWith(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as int,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,subtasks: null == subtasks ? _self.subtasks : subtasks // ignore: cast_nullable_to_non_nullable
as List<String>,isDone: null == isDone ? _self.isDone : isDone // ignore: cast_nullable_to_non_nullable
as bool,scheduledStart: freezed == scheduledStart ? _self.scheduledStart : scheduledStart // ignore: cast_nullable_to_non_nullable
as String?,rawWhen: freezed == rawWhen ? _self.rawWhen : rawWhen // ignore: cast_nullable_to_non_nullable
as String?,whenKind: freezed == whenKind ? _self.whenKind : whenKind // ignore: cast_nullable_to_non_nullable
as String?,estimatedMinutes: freezed == estimatedMinutes ? _self.estimatedMinutes : estimatedMinutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ParsedTaskDraft].
extension ParsedTaskDraftPatterns on ParsedTaskDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParsedTaskDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParsedTaskDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParsedTaskDraft value)  $default,){
final _that = this;
switch (_that) {
case _ParsedTaskDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParsedTaskDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ParsedTaskDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String title,  String notes,  String category,  int priority,  int order,  List<String> subtasks,  bool isDone,  String? scheduledStart,  String? rawWhen,  String? whenKind,  int? estimatedMinutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParsedTaskDraft() when $default != null:
return $default(_that.id,_that.title,_that.notes,_that.category,_that.priority,_that.order,_that.subtasks,_that.isDone,_that.scheduledStart,_that.rawWhen,_that.whenKind,_that.estimatedMinutes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String title,  String notes,  String category,  int priority,  int order,  List<String> subtasks,  bool isDone,  String? scheduledStart,  String? rawWhen,  String? whenKind,  int? estimatedMinutes)  $default,) {final _that = this;
switch (_that) {
case _ParsedTaskDraft():
return $default(_that.id,_that.title,_that.notes,_that.category,_that.priority,_that.order,_that.subtasks,_that.isDone,_that.scheduledStart,_that.rawWhen,_that.whenKind,_that.estimatedMinutes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String title,  String notes,  String category,  int priority,  int order,  List<String> subtasks,  bool isDone,  String? scheduledStart,  String? rawWhen,  String? whenKind,  int? estimatedMinutes)?  $default,) {final _that = this;
switch (_that) {
case _ParsedTaskDraft() when $default != null:
return $default(_that.id,_that.title,_that.notes,_that.category,_that.priority,_that.order,_that.subtasks,_that.isDone,_that.scheduledStart,_that.rawWhen,_that.whenKind,_that.estimatedMinutes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ParsedTaskDraft extends ParsedTaskDraft {
  const _ParsedTaskDraft({this.id, required this.title, this.notes = '', this.category = 'Personal', this.priority = 2, this.order = 0, final  List<String> subtasks = const [], this.isDone = false, this.scheduledStart, this.rawWhen, this.whenKind, this.estimatedMinutes}): _subtasks = subtasks,super._();
  factory _ParsedTaskDraft.fromJson(Map<String, dynamic> json) => _$ParsedTaskDraftFromJson(json);

@override final  String? id;
@override final  String title;
@override@JsonKey() final  String notes;
@override@JsonKey() final  String category;
@override@JsonKey() final  int priority;
@override@JsonKey() final  int order;
 final  List<String> _subtasks;
@override@JsonKey() List<String> get subtasks {
  if (_subtasks is EqualUnmodifiableListView) return _subtasks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_subtasks);
}

@override@JsonKey() final  bool isDone;
/// Legacy: an ISO-8601 instant the model calculated itself, e.g.
/// "2026-06-28T17:00:00".
///
/// Kept so the app keeps working against a backend that has not been
/// redeployed yet. [rawWhen] supersedes it — models are measurably bad at
/// date arithmetic, and a wrong date arrives perfectly well-formed.
@override final  String? scheduledStart;
/// The time expression **verbatim as the user said it** — "بكرة الصبح",
/// "الأسبوع الجاي", "next week". Resolved on-device by
/// [resolveArabicWhen], never by the model.
@override final  String? rawWhen;
/// "start", "deadline" or "none". Absent on a legacy backend.
@override final  String? whenKind;
@override final  int? estimatedMinutes;

/// Create a copy of ParsedTaskDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParsedTaskDraftCopyWith<_ParsedTaskDraft> get copyWith => __$ParsedTaskDraftCopyWithImpl<_ParsedTaskDraft>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ParsedTaskDraftToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParsedTaskDraft&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.category, category) || other.category == category)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.order, order) || other.order == order)&&const DeepCollectionEquality().equals(other._subtasks, _subtasks)&&(identical(other.isDone, isDone) || other.isDone == isDone)&&(identical(other.scheduledStart, scheduledStart) || other.scheduledStart == scheduledStart)&&(identical(other.rawWhen, rawWhen) || other.rawWhen == rawWhen)&&(identical(other.whenKind, whenKind) || other.whenKind == whenKind)&&(identical(other.estimatedMinutes, estimatedMinutes) || other.estimatedMinutes == estimatedMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,notes,category,priority,order,const DeepCollectionEquality().hash(_subtasks),isDone,scheduledStart,rawWhen,whenKind,estimatedMinutes);

@override
String toString() {
  return 'ParsedTaskDraft(id: $id, title: $title, notes: $notes, category: $category, priority: $priority, order: $order, subtasks: $subtasks, isDone: $isDone, scheduledStart: $scheduledStart, rawWhen: $rawWhen, whenKind: $whenKind, estimatedMinutes: $estimatedMinutes)';
}


}

/// @nodoc
abstract mixin class _$ParsedTaskDraftCopyWith<$Res> implements $ParsedTaskDraftCopyWith<$Res> {
  factory _$ParsedTaskDraftCopyWith(_ParsedTaskDraft value, $Res Function(_ParsedTaskDraft) _then) = __$ParsedTaskDraftCopyWithImpl;
@override @useResult
$Res call({
 String? id, String title, String notes, String category, int priority, int order, List<String> subtasks, bool isDone, String? scheduledStart, String? rawWhen, String? whenKind, int? estimatedMinutes
});




}
/// @nodoc
class __$ParsedTaskDraftCopyWithImpl<$Res>
    implements _$ParsedTaskDraftCopyWith<$Res> {
  __$ParsedTaskDraftCopyWithImpl(this._self, this._then);

  final _ParsedTaskDraft _self;
  final $Res Function(_ParsedTaskDraft) _then;

/// Create a copy of ParsedTaskDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? title = null,Object? notes = null,Object? category = null,Object? priority = null,Object? order = null,Object? subtasks = null,Object? isDone = null,Object? scheduledStart = freezed,Object? rawWhen = freezed,Object? whenKind = freezed,Object? estimatedMinutes = freezed,}) {
  return _then(_ParsedTaskDraft(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as int,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,subtasks: null == subtasks ? _self._subtasks : subtasks // ignore: cast_nullable_to_non_nullable
as List<String>,isDone: null == isDone ? _self.isDone : isDone // ignore: cast_nullable_to_non_nullable
as bool,scheduledStart: freezed == scheduledStart ? _self.scheduledStart : scheduledStart // ignore: cast_nullable_to_non_nullable
as String?,rawWhen: freezed == rawWhen ? _self.rawWhen : rawWhen // ignore: cast_nullable_to_non_nullable
as String?,whenKind: freezed == whenKind ? _self.whenKind : whenKind // ignore: cast_nullable_to_non_nullable
as String?,estimatedMinutes: freezed == estimatedMinutes ? _self.estimatedMinutes : estimatedMinutes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
