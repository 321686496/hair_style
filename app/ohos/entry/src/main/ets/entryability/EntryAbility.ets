
import { FlutterAbility, FlutterEngine } from '@ohos/flutter_ohos';
import SharedPreferencesPlugin from '../plugins/SharedPreferencesPlugin';
import { GeneratedPluginRegistrant } from '../plugins/GeneratedPluginRegistrant';

export default class EntryAbility extends FlutterAbility {
  configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    GeneratedPluginRegistrant.registerWith(flutterEngine);
    SharedPreferencesPlugin.registerWith(flutterEngine);
  }
}
