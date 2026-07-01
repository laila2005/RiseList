// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Task {

@JsonKey(includeFromJson: false, includeToJson: false) String get id; String get title; String get notes; String get category;/// 1 = high, 2 = medium, 3 = low.
 int get priority;/// Suggested execution order within the day.
 int get order; RecurrenceRule? get recurrence; List<Subtask> get subtasks;@NullableTimestampConverter() DateTime? get scheduledStart; int? get estimatedMinutes;@NullableTimestampConverter() DateTime? get dueDate; TaskStatus get status; CreatedVia get createdVia; String? get rawTranscriptRef;@TimestampConverter() DateTime get createdAt;@NullableTimestampConverter() DateTime? get completedAt;
/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskCopyWith<Task> get copyWith => _$TaskCopyWithImpl<Task>(this as Task, _$identity);

  /// Serializes this Task to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Task&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.category, category) || other.category == category)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.order, order) || other.order == order)&&(identical(other.recurrence, recurrence) || other.recurrence == recurrence)&&const DeepCollectionEquality().equals(other.subtasks, subtasks)&&(identical(other.scheduledStart, scheduledStart) || other.scheduledStart == scheduledStart)&&(identical(other.estimatedMinutes, estimatedMinutes) || other.estimatedMinutes == estimatedMinutes)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdVia, createdVia) || other.createdVia == createdVia)&&(identical(other.rawTranscriptRef, rawTranscriptRef) || other.rawTranscriptRef == rawTranscriptRef)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,notes,category,priority,order,recurrence,const DeepCollectionEquality().hash(subtasks),scheduledStart,estimatedMinutes,dueDate,status,createdVia,rawTranscriptRef,createdAt,completedAt);

@override
String toString() {
  return 'Task(id: $id, title: $title, notes: $notes, category: $category, priority: $priority, order: $order, recurrence: $recurrence, subtasks: $subtasks, scheduledStart: $scheduledStart, estimatedMinutes: $estimatedMinutes, dueDate: $dueDate, status: $status, createdVia: $createdVia, rawTranscriptRef: $rawTranscriptRef, createdAt: $createdAt, completedAt: $completedAt)';
}


}

/// @nodoc
abstract mixin class $TaskCopyWith<$Res>  {
  factory $TaskCopyWith(Task value, $Res Function(Task) _then) = _$TaskCopyWithImpl;
@useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String title, String notes, String category, int priority, int order, RecurrenceRule? recurrence, List<Subtask> subtasks,@NullableTimestampConverter() DateTime? scheduledStart, int? estimatedMinutes,@NullableTimestampConverter() DateTime? dueDate, TaskStatus status, CreatedVia createdVia, String? rawTranscriptRef,@TimestampConverter() DateTime createdAt,@NullableTimestampConverter() DateTime? completedAt
});


$RecurrenceRuleCopyWith<$Res>? get recurrence;

}
/// @nodoc
class _$TaskCopyWithImpl<$Res>
    implements $TaskCopyWith<$Res> {
  _$TaskCopyWithImpl(this._self, this._then);

  final Task _self;
  final $Res Function(Task) _then;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? notes = null,Object? category = null,Object? priority = null,Object? order = null,Object? recurrence = freezed,Object? subtasks = null,Object? scheduledStart = freezed,Object? estimatedMinutes = freezed,Object? dueDate = freezed,Object? status = null,Object? createdVia = null,Object? rawTranscriptRef = freezed,Object? createdAt = null,Object? completedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as int,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,recurrence: freezed == recurrence ? _self.recurrence : recurrence // ignore: cast_nullable_to_non_nullable
as RecurrenceRule?,subtasks: null == subtasks ? _self.subtasks : subtasks // ignore: cast_nullable_to_non_nullable
as List<Subtask>,scheduledStart: freezed == scheduledStart ? _self.scheduledStart : scheduledStart // ignore: cast_nullable_to_non_nullable
as DateTime?,estimatedMinutes: freezed == estimatedMinutes ? _self.estimatedMinutes : estimatedMinutes // ignore: cast_nullable_to_non_nullable
as int?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskStatus,createdVia: null == createdVia ? _self.createdVia : createdVia // ignore: cast_nullable_to_non_nullable
as CreatedVia,rawTranscriptRef: freezed == rawTranscriptRef ? _self.rawTranscriptRef : rawTranscriptRef // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecurrenceRuleCopyWith<$Res>? get recurrence {
    if (_self.recurrence == null) {
    return null;
  }

  return $RecurrenceRuleCopyWith<$Res>(_self.recurrence!, (value) {
    return _then(_self.copyWith(recurrence: value));
  });
}
}


/// Adds pattern-matching-related methods to [Task].
extension TaskPatterns on Task {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Task value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Task() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Task value)  $default,){
final _that = this;
switch (_that) {
case _Task():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Task value)?  $default,){
final _that = this;
switch (_that) {
case _Task() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String title,  String notes,  String category,  int priority,  int order,  RecurrenceRule? recurrence,  List<Subtask> subtasks, @NullableTimestampConverter()  DateTime? scheduledStart,  int? estimatedMinutes, @NullableTimestampConverter()  DateTime? dueDate,  TaskStatus status,  CreatedVia createdVia,  String? rawTranscriptRef, @TimestampConverter()  DateTime createdAt, @NullableTimestampConverter()  DateTime? completedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that.id,_that.title,_that.notes,_that.category,_that.priority,_that.order,_that.recurrence,_that.subtasks,_that.scheduledStart,_that.estimatedMinutes,_that.dueDate,_that.status,_that.createdVia,_that.rawTranscriptRef,_that.createdAt,_that.completedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String title,  String notes,  String category,  int priority,  int order,  RecurrenceRule? recurrence,  List<Subtask> subtasks, @NullableTimestampConverter()  DateTime? scheduledStart,  int? estimatedMinutes, @NullableTimestampConverter()  DateTime? dueDate,  TaskStatus status,  CreatedVia createdVia,  String? rawTranscriptRef, @TimestampConverter()  DateTime createdAt, @NullableTimestampConverter()  DateTime? completedAt)  $default,) {final _that = this;
switch (_that) {
case _Task():
return $default(_that.id,_that.title,_that.notes,_that.category,_that.priority,_that.order,_that.recurrence,_that.subtasks,_that.scheduledStart,_that.estimatedMinutes,_that.dueDate,_that.status,_that.createdVia,_that.rawTranscriptRef,_that.createdAt,_that.completedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(includeFromJson: false, includeToJson: false)  String id,  String title,  String notes,  String category,  int priority,  int order,  RecurrenceRule? recurrence,  List<Subtask> subtasks, @NullableTimestampConverter()  DateTime? scheduledStart,  int? estimatedMinutes, @NullableTimestampConverter()  DateTime? dueDate,  TaskStatus status,  CreatedVia createdVia,  String? rawTranscriptRef, @TimestampConverter()  DateTime createdAt, @NullableTimestampConverter()  DateTime? completedAt)?  $default,) {final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that.id,_that.title,_that.notes,_that.category,_that.priority,_that.order,_that.recurrence,_that.subtasks,_that.scheduledStart,_that.estimatedMinutes,_that.dueDate,_that.status,_that.createdVia,_that.rawTranscriptRef,_that.createdAt,_that.completedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Task extends Task {
  const _Task({@JsonKey(includeFromJson: false, includeToJson: false) this.id = '', required this.title, this.notes = '', this.category = 'Personal', this.priority = 2, this.order = 0, this.recurrence, final  List<Subtask> subtasks = const [], @NullableTimestampConverter() this.scheduledStart, this.estimatedMinutes, @NullableTimestampConverter() this.dueDate, this.status = TaskStatus.pending, this.createdVia = CreatedVia.manual, this.rawTranscriptRef, @TimestampConverter() required this.createdAt, @NullableTimestampConverter() this.completedAt}): _subtasks = subtasks,super._();
  factory _Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);

@override@JsonKey(includeFromJson: false, includeToJson: false) final  String id;
@override final  String title;
@override@JsonKey() final  String notes;
@override@JsonKey() final  String category;
/// 1 = high, 2 = medium, 3 = low.
@override@JsonKey() final  int priority;
/// Suggested execution order within the day.
@override@JsonKey() final  int order;
@override final  RecurrenceRule? recurrence;
 final  List<Subtask> _subtasks;
@override@JsonKey() List<Subtask> get subtasks {
  if (_subtasks is EqualUnmodifiableListView) return _subtasks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_subtasks);
}

@override@NullableTimestampConverter() final  DateTime? scheduledStart;
@override final  int? estimatedMinutes;
@override@NullableTimestampConverter() final  DateTime? dueDate;
@override@JsonKey() final  TaskStatus status;
@override@JsonKey() final  CreatedVia createdVia;
@override final  String? rawTranscriptRef;
@override@TimestampConverter() final  DateTime createdAt;
@override@NullableTimestampConverter() final  DateTime? completedAt;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskCopyWith<_Task> get copyWith => __$TaskCopyWithImpl<_Task>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Task&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.category, category) || other.category == category)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.order, order) || other.order == order)&&(identical(other.recurrence, recurrence) || other.recurrence == recurrence)&&const DeepCollectionEquality().equals(other._subtasks, _subtasks)&&(identical(other.scheduledStart, scheduledStart) || other.scheduledStart == scheduledStart)&&(identical(other.estimatedMinutes, estimatedMinutes) || other.estimatedMinutes == estimatedMinutes)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdVia, createdVia) || other.createdVia == createdVia)&&(identical(other.rawTranscriptRef, rawTranscriptRef) || other.rawTranscriptRef == rawTranscriptRef)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,notes,category,priority,order,recurrence,const DeepCollectionEquality().hash(_subtasks),scheduledStart,estimatedMinutes,dueDate,status,createdVia,rawTranscriptRef,createdAt,completedAt);

@override
String toString() {
  return 'Task(id: $id, title: $title, notes: $notes, category: $category, priority: $priority, order: $order, recurrence: $recurrence, subtasks: $subtasks, scheduledStart: $scheduledStart, estimatedMinutes: $estimatedMinutes, dueDate: $dueDate, status: $status, createdVia: $createdVia, rawTranscriptRef: $rawTranscriptRef, createdAt: $createdAt, completedAt: $completedAt)';
}


}

/// @nodoc
abstract mixin class _$TaskCopyWith<$Res> implements $TaskCopyWith<$Res> {
  factory _$TaskCopyWith(_Task value, $Res Function(_Task) _then) = __$TaskCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(includeFromJson: false, includeToJson: false) String id, String title, String notes, String category, int priority, int order, RecurrenceRule? recurrence, List<Subtask> subtasks,@NullableTimestampConverter() DateTime? scheduledStart, int? estimatedMinutes,@NullableTimestampConverter() DateTime? dueDate, TaskStatus status, CreatedVia createdVia, String? rawTranscriptRef,@TimestampConverter() DateTime createdAt,@NullableTimestampConverter() DateTime? completedAt
});


@override $RecurrenceRuleCopyWith<$Res>? get recurrence;

}
/// @nodoc
class __$TaskCopyWithImpl<$Res>
    implements _$TaskCopyWith<$Res> {
  __$TaskCopyWithImpl(this._self, this._then);

  final _Task _self;
  final $Res Function(_Task) _then;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? notes = null,Object? category = null,Object? priority = null,Object? order = null,Object? recurrence = freezed,Object? subtasks = null,Object? scheduledStart = freezed,Object? estimatedMinutes = freezed,Object? dueDate = freezed,Object? status = null,Object? createdVia = null,Object? rawTranscriptRef = freezed,Object? createdAt = null,Object? completedAt = freezed,}) {
  return _then(_Task(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as int,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,recurrence: freezed == recurrence ? _self.recurrence : recurrence // ignore: cast_nullable_to_non_nullable
as RecurrenceRule?,subtasks: null == subtasks ? _self._subtasks : subtasks // ignore: cast_nullable_to_non_nullable
as List<Subtask>,scheduledStart: freezed == scheduledStart ? _self.scheduledStart : scheduledStart // ignore: cast_nullable_to_non_nullable
as DateTime?,estimatedMinutes: freezed == estimatedMinutes ? _self.estimatedMinutes : estimatedMinutes // ignore: cast_nullable_to_non_nullable
as int?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskStatus,createdVia: null == createdVia ? _self.createdVia : createdVia // ignore: cast_nullable_to_non_nullable
as CreatedVia,rawTranscriptRef: freezed == rawTranscriptRef ? _self.rawTranscriptRef : rawTranscriptRef // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecurrenceRuleCopyWith<$Res>? get recurrence {
    if (_self.recurrence == null) {
    return null;
  }

  return $RecurrenceRuleCopyWith<$Res>(_self.recurrence!, (value) {
    return _then(_self.copyWith(recurrence: value));
  });
}
}

// dart format on
