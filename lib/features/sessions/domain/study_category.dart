import 'package:flutter/material.dart';

@immutable
final class StudyCategory {
  const StudyCategory({
    required this.id,
    required this.name,
    required this.colorValue,
  });

  final String id;
  final String name;
  final int colorValue;

  Color get color => Color(colorValue);
}
