import 'package:get/get.dart';
import 'package:miniplayer/features/player/controllers/player_controller.dart';

class PlayerBindings extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut<PlayerController>(() => PlayerController(),);
  }
}