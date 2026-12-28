import 'package:flutter/foundation.dart';

const _supabaseUrl = 'https://bsqypwzjwvldocyqakdk.supabase.co';
const _s3PhotoBase =
    'https://university-student-photos.s3.ap-south-1.amazonaws.com/049/student_photos';

String studentPhotoUrl(String usn, {String fallback = ''}) {
  final normalizedUsn = usn.trim();
  if (normalizedUsn.isEmpty) return fallback;

  if (kIsWeb) {
    return '$_supabaseUrl/functions/v1/profile-photo?usn=${Uri.encodeQueryComponent(normalizedUsn)}';
  }

  return '$_s3PhotoBase/$normalizedUsn.JPG';
}
