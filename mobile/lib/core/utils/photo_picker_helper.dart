import 'photo_picker_stub.dart'
    if (dart.library.html) 'photo_picker_web.dart';

class PhotoPickerHelper {
  static Future<String?> pickCattlePhotoDataUrl() => pickImageAsDataUrl();
}
