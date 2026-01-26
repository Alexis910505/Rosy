// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AppointmentImpl _$$AppointmentImplFromJson(Map<String, dynamic> json) =>
    _$AppointmentImpl(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      userId: json['user_id'] as String?,
      staffId: json['staff_id'] as String?,
      providerUserId: json['provider_user_id'] as String?,
      date: json['date'] as String,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
      status: json['status'] as String,
      totalPrice: (json['total_price'] as num).toDouble(),
      notes: json['notes'] as String?,
      staff: json['staff'] as Map<String, dynamic>?,
      user: json['user'] as Map<String, dynamic>?,
      provider: json['provider'] as Map<String, dynamic>?,
      appointmentServices: (json['appointment_services'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList(),
    );

Map<String, dynamic> _$$AppointmentImplToJson(_$AppointmentImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'business_id': instance.businessId,
      'user_id': instance.userId,
      'staff_id': instance.staffId,
      'provider_user_id': instance.providerUserId,
      'date': instance.date,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'status': instance.status,
      'total_price': instance.totalPrice,
      'notes': instance.notes,
      'staff': instance.staff,
      'user': instance.user,
      'provider': instance.provider,
      'appointment_services': instance.appointmentServices,
    };
