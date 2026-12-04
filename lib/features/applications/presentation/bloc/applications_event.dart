import 'package:equatable/equatable.dart';

abstract class ApplicationsEvent extends Equatable {
  const ApplicationsEvent();

  @override
  List<Object?> get props => [];
}

class ApplicationsLoadRequested extends ApplicationsEvent {
  final String? filter;
  final int page;

  const ApplicationsLoadRequested({this.filter, this.page = 1});

  @override
  List<Object?> get props => [filter, page];
}

class ApplicationsFilterChanged extends ApplicationsEvent {
  final String filter;

  const ApplicationsFilterChanged(this.filter);

  @override
  List<Object?> get props => [filter];
}
