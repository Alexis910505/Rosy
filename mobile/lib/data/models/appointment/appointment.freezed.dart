// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'appointment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Appointment _$AppointmentFromJson(Map<String, dynamic> json) {
  return _Appointment.fromJson(json);
}

/// @nodoc
mixin _$Appointment {
  String get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'business_id')
  String get businessId => throw _privateConstructorUsedError;
  @JsonKey(name: 'user_id')
  String? get userId => throw _privateConstructorUsedError;
  @JsonKey(name: 'staff_id')
  String? get staffId =>
      throw _privateConstructorUsedError; // Mantener para compatibilidad
  @JsonKey(name: 'provider_user_id')
  String? get providerUserId =>
      throw _privateConstructorUsedError; // Nuevo campo del backend
  String get date => throw _privateConstructorUsedError;
  @JsonKey(name: 'start_time')
  String get startTime => throw _privateConstructorUsedError;
  @JsonKey(name: 'end_time')
  String get endTime => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_price')
  double get totalPrice => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;
  Map<String, dynamic>? get staff =>
      throw _privateConstructorUsedError; // Mantener para compatibilidad
  Map<String, dynamic>? get user =>
      throw _privateConstructorUsedError; // Cliente
  Map<String, dynamic>? get provider =>
      throw _privateConstructorUsedError; // Empleado que atiende
  @JsonKey(name: 'appointment_services')
  List<Map<String, dynamic>>? get appointmentServices =>
      throw _privateConstructorUsedError;

  /// Serializes this Appointment to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Appointment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AppointmentCopyWith<Appointment> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AppointmentCopyWith<$Res> {
  factory $AppointmentCopyWith(
          Appointment value, $Res Function(Appointment) then) =
      _$AppointmentCopyWithImpl<$Res, Appointment>;
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'business_id') String businessId,
      @JsonKey(name: 'user_id') String? userId,
      @JsonKey(name: 'staff_id') String? staffId,
      @JsonKey(name: 'provider_user_id') String? providerUserId,
      String date,
      @JsonKey(name: 'start_time') String startTime,
      @JsonKey(name: 'end_time') String endTime,
      String status,
      @JsonKey(name: 'total_price') double totalPrice,
      String? notes,
      Map<String, dynamic>? staff,
      Map<String, dynamic>? user,
      Map<String, dynamic>? provider,
      @JsonKey(name: 'appointment_services')
      List<Map<String, dynamic>>? appointmentServices});
}

/// @nodoc
class _$AppointmentCopyWithImpl<$Res, $Val extends Appointment>
    implements $AppointmentCopyWith<$Res> {
  _$AppointmentCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Appointment
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessId = null,
    Object? userId = freezed,
    Object? staffId = freezed,
    Object? providerUserId = freezed,
    Object? date = null,
    Object? startTime = null,
    Object? endTime = null,
    Object? status = null,
    Object? totalPrice = null,
    Object? notes = freezed,
    Object? staff = freezed,
    Object? user = freezed,
    Object? provider = freezed,
    Object? appointmentServices = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      businessId: null == businessId
          ? _value.businessId
          : businessId // ignore: cast_nullable_to_non_nullable
              as String,
      userId: freezed == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String?,
      staffId: freezed == staffId
          ? _value.staffId
          : staffId // ignore: cast_nullable_to_non_nullable
              as String?,
      providerUserId: freezed == providerUserId
          ? _value.providerUserId
          : providerUserId // ignore: cast_nullable_to_non_nullable
              as String?,
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as String,
      startTime: null == startTime
          ? _value.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String,
      endTime: null == endTime
          ? _value.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      totalPrice: null == totalPrice
          ? _value.totalPrice
          : totalPrice // ignore: cast_nullable_to_non_nullable
              as double,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      staff: freezed == staff
          ? _value.staff
          : staff // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      user: freezed == user
          ? _value.user
          : user // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      provider: freezed == provider
          ? _value.provider
          : provider // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      appointmentServices: freezed == appointmentServices
          ? _value.appointmentServices
          : appointmentServices // ignore: cast_nullable_to_non_nullable
              as List<Map<String, dynamic>>?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AppointmentImplCopyWith<$Res>
    implements $AppointmentCopyWith<$Res> {
  factory _$$AppointmentImplCopyWith(
          _$AppointmentImpl value, $Res Function(_$AppointmentImpl) then) =
      __$$AppointmentImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      @JsonKey(name: 'business_id') String businessId,
      @JsonKey(name: 'user_id') String? userId,
      @JsonKey(name: 'staff_id') String? staffId,
      @JsonKey(name: 'provider_user_id') String? providerUserId,
      String date,
      @JsonKey(name: 'start_time') String startTime,
      @JsonKey(name: 'end_time') String endTime,
      String status,
      @JsonKey(name: 'total_price') double totalPrice,
      String? notes,
      Map<String, dynamic>? staff,
      Map<String, dynamic>? user,
      Map<String, dynamic>? provider,
      @JsonKey(name: 'appointment_services')
      List<Map<String, dynamic>>? appointmentServices});
}

/// @nodoc
class __$$AppointmentImplCopyWithImpl<$Res>
    extends _$AppointmentCopyWithImpl<$Res, _$AppointmentImpl>
    implements _$$AppointmentImplCopyWith<$Res> {
  __$$AppointmentImplCopyWithImpl(
      _$AppointmentImpl _value, $Res Function(_$AppointmentImpl) _then)
      : super(_value, _then);

  /// Create a copy of Appointment
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? businessId = null,
    Object? userId = freezed,
    Object? staffId = freezed,
    Object? providerUserId = freezed,
    Object? date = null,
    Object? startTime = null,
    Object? endTime = null,
    Object? status = null,
    Object? totalPrice = null,
    Object? notes = freezed,
    Object? staff = freezed,
    Object? user = freezed,
    Object? provider = freezed,
    Object? appointmentServices = freezed,
  }) {
    return _then(_$AppointmentImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      businessId: null == businessId
          ? _value.businessId
          : businessId // ignore: cast_nullable_to_non_nullable
              as String,
      userId: freezed == userId
          ? _value.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String?,
      staffId: freezed == staffId
          ? _value.staffId
          : staffId // ignore: cast_nullable_to_non_nullable
              as String?,
      providerUserId: freezed == providerUserId
          ? _value.providerUserId
          : providerUserId // ignore: cast_nullable_to_non_nullable
              as String?,
      date: null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as String,
      startTime: null == startTime
          ? _value.startTime
          : startTime // ignore: cast_nullable_to_non_nullable
              as String,
      endTime: null == endTime
          ? _value.endTime
          : endTime // ignore: cast_nullable_to_non_nullable
              as String,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      totalPrice: null == totalPrice
          ? _value.totalPrice
          : totalPrice // ignore: cast_nullable_to_non_nullable
              as double,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      staff: freezed == staff
          ? _value._staff
          : staff // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      user: freezed == user
          ? _value._user
          : user // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      provider: freezed == provider
          ? _value._provider
          : provider // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      appointmentServices: freezed == appointmentServices
          ? _value._appointmentServices
          : appointmentServices // ignore: cast_nullable_to_non_nullable
              as List<Map<String, dynamic>>?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$AppointmentImpl implements _Appointment {
  const _$AppointmentImpl(
      {required this.id,
      @JsonKey(name: 'business_id') required this.businessId,
      @JsonKey(name: 'user_id') this.userId,
      @JsonKey(name: 'staff_id') this.staffId,
      @JsonKey(name: 'provider_user_id') this.providerUserId,
      required this.date,
      @JsonKey(name: 'start_time') required this.startTime,
      @JsonKey(name: 'end_time') required this.endTime,
      required this.status,
      @JsonKey(name: 'total_price') required this.totalPrice,
      this.notes,
      final Map<String, dynamic>? staff,
      final Map<String, dynamic>? user,
      final Map<String, dynamic>? provider,
      @JsonKey(name: 'appointment_services')
      final List<Map<String, dynamic>>? appointmentServices})
      : _staff = staff,
        _user = user,
        _provider = provider,
        _appointmentServices = appointmentServices;

  factory _$AppointmentImpl.fromJson(Map<String, dynamic> json) =>
      _$$AppointmentImplFromJson(json);

  @override
  final String id;
  @override
  @JsonKey(name: 'business_id')
  final String businessId;
  @override
  @JsonKey(name: 'user_id')
  final String? userId;
  @override
  @JsonKey(name: 'staff_id')
  final String? staffId;
// Mantener para compatibilidad
  @override
  @JsonKey(name: 'provider_user_id')
  final String? providerUserId;
// Nuevo campo del backend
  @override
  final String date;
  @override
  @JsonKey(name: 'start_time')
  final String startTime;
  @override
  @JsonKey(name: 'end_time')
  final String endTime;
  @override
  final String status;
  @override
  @JsonKey(name: 'total_price')
  final double totalPrice;
  @override
  final String? notes;
  final Map<String, dynamic>? _staff;
  @override
  Map<String, dynamic>? get staff {
    final value = _staff;
    if (value == null) return null;
    if (_staff is EqualUnmodifiableMapView) return _staff;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

// Mantener para compatibilidad
  final Map<String, dynamic>? _user;
// Mantener para compatibilidad
  @override
  Map<String, dynamic>? get user {
    final value = _user;
    if (value == null) return null;
    if (_user is EqualUnmodifiableMapView) return _user;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

// Cliente
  final Map<String, dynamic>? _provider;
// Cliente
  @override
  Map<String, dynamic>? get provider {
    final value = _provider;
    if (value == null) return null;
    if (_provider is EqualUnmodifiableMapView) return _provider;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

// Empleado que atiende
  final List<Map<String, dynamic>>? _appointmentServices;
// Empleado que atiende
  @override
  @JsonKey(name: 'appointment_services')
  List<Map<String, dynamic>>? get appointmentServices {
    final value = _appointmentServices;
    if (value == null) return null;
    if (_appointmentServices is EqualUnmodifiableListView)
      return _appointmentServices;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'Appointment(id: $id, businessId: $businessId, userId: $userId, staffId: $staffId, providerUserId: $providerUserId, date: $date, startTime: $startTime, endTime: $endTime, status: $status, totalPrice: $totalPrice, notes: $notes, staff: $staff, user: $user, provider: $provider, appointmentServices: $appointmentServices)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AppointmentImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.businessId, businessId) ||
                other.businessId == businessId) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.staffId, staffId) || other.staffId == staffId) &&
            (identical(other.providerUserId, providerUserId) ||
                other.providerUserId == providerUserId) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.startTime, startTime) ||
                other.startTime == startTime) &&
            (identical(other.endTime, endTime) || other.endTime == endTime) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.totalPrice, totalPrice) ||
                other.totalPrice == totalPrice) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            const DeepCollectionEquality().equals(other._staff, _staff) &&
            const DeepCollectionEquality().equals(other._user, _user) &&
            const DeepCollectionEquality().equals(other._provider, _provider) &&
            const DeepCollectionEquality()
                .equals(other._appointmentServices, _appointmentServices));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      businessId,
      userId,
      staffId,
      providerUserId,
      date,
      startTime,
      endTime,
      status,
      totalPrice,
      notes,
      const DeepCollectionEquality().hash(_staff),
      const DeepCollectionEquality().hash(_user),
      const DeepCollectionEquality().hash(_provider),
      const DeepCollectionEquality().hash(_appointmentServices));

  /// Create a copy of Appointment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AppointmentImplCopyWith<_$AppointmentImpl> get copyWith =>
      __$$AppointmentImplCopyWithImpl<_$AppointmentImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AppointmentImplToJson(
      this,
    );
  }
}

abstract class _Appointment implements Appointment {
  const factory _Appointment(
          {required final String id,
          @JsonKey(name: 'business_id') required final String businessId,
          @JsonKey(name: 'user_id') final String? userId,
          @JsonKey(name: 'staff_id') final String? staffId,
          @JsonKey(name: 'provider_user_id') final String? providerUserId,
          required final String date,
          @JsonKey(name: 'start_time') required final String startTime,
          @JsonKey(name: 'end_time') required final String endTime,
          required final String status,
          @JsonKey(name: 'total_price') required final double totalPrice,
          final String? notes,
          final Map<String, dynamic>? staff,
          final Map<String, dynamic>? user,
          final Map<String, dynamic>? provider,
          @JsonKey(name: 'appointment_services')
          final List<Map<String, dynamic>>? appointmentServices}) =
      _$AppointmentImpl;

  factory _Appointment.fromJson(Map<String, dynamic> json) =
      _$AppointmentImpl.fromJson;

  @override
  String get id;
  @override
  @JsonKey(name: 'business_id')
  String get businessId;
  @override
  @JsonKey(name: 'user_id')
  String? get userId;
  @override
  @JsonKey(name: 'staff_id')
  String? get staffId; // Mantener para compatibilidad
  @override
  @JsonKey(name: 'provider_user_id')
  String? get providerUserId; // Nuevo campo del backend
  @override
  String get date;
  @override
  @JsonKey(name: 'start_time')
  String get startTime;
  @override
  @JsonKey(name: 'end_time')
  String get endTime;
  @override
  String get status;
  @override
  @JsonKey(name: 'total_price')
  double get totalPrice;
  @override
  String? get notes;
  @override
  Map<String, dynamic>? get staff; // Mantener para compatibilidad
  @override
  Map<String, dynamic>? get user; // Cliente
  @override
  Map<String, dynamic>? get provider; // Empleado que atiende
  @override
  @JsonKey(name: 'appointment_services')
  List<Map<String, dynamic>>? get appointmentServices;

  /// Create a copy of Appointment
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AppointmentImplCopyWith<_$AppointmentImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
