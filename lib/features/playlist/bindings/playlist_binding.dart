import 'package:get/get.dart';
import 'package:miniplayer/features/playlist/controllers/playlist_controller.dart';

class PlaylistBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut<PlaylistController>(() => PlaylistController(),);
  }
}