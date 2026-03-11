import 'package:equatable/equatable.dart';

class Biller extends Equatable {
  const Biller({required this.id, required this.name, required this.category});

  final String id;
  final String name;
  final String category;

  @override
  List<Object?> get props => [id, name, category];
}

