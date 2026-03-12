import 'package:talker/talker.dart';
import 'package:talker_bloc_logger/talker_bloc_logger.dart';

import '../../app/service_locator.dart';

class AppTalkerBlocObserver extends TalkerBlocObserver {
  AppTalkerBlocObserver()
      : super(
          talker: sl<Talker>(),
        );
}

