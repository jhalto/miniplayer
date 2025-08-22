import 'package:get/get.dart';
import 'package:miniplayer/features/navbar/controller/navbar_controller.dart';

class NavbarBindings extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut<NavbarController>(()=> NavbarController());
  }
}