import dataPreferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import {
  Any,
  FlutterPlugin,
  FlutterPluginBinding,
  MethodCall,
  MethodCallHandler,
  MethodChannel,
  MethodResult,
  FlutterEngine,
} from '@ohos/flutter_ohos';

const METHOD_CHANNEL = 'plugins.flutter.io/shared_preferences';

export default class SharedPreferencesPlugin implements FlutterPlugin, MethodCallHandler {
  private methodChannel: MethodChannel | null = null;
  private preferences: dataPreferences.Preferences | null = null;

  getUniqueClassName(): string {
    return 'SharedPreferencesPlugin';
  }

  static registerWith(flutterEngine: FlutterEngine): void {
    flutterEngine.getPlugins()?.add(new SharedPreferencesPlugin());
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    this.methodChannel = new MethodChannel(binding.getBinaryMessenger(), METHOD_CHANNEL);
    this.methodChannel.setMethodCallHandler(this);
    const context = binding.getApplicationContext() as common.Context;
    dataPreferences.getPreferences(context, 'FlutterSharedPreferences')
      .then((preferences: dataPreferences.Preferences) => {
        this.preferences = preferences;
      })
      .catch((error: Error) => {
        console.error('SharedPreferences init failed: ' + error.message);
      });
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    this.methodChannel?.setMethodCallHandler(null);
    this.preferences?.flush();
  }

  async onMethodCall(call: MethodCall, result: MethodResult): Promise<void> {
    if (this.preferences == null) {
      result.error('unavailable', 'SharedPreferences is not initialized', null);
      return;
    }
    const method = call.method;
    const key = call.argument('key') as string;
    const value: Any = call.argument('value') as Any;
    if (method === 'getAll' || method === 'getAllWithParameters') {
      const allRaw: Object = await this.preferences.getAll();
      const all = allRaw as Record<string, Any>;
      if (method === 'getAll') {
        result.success(all);
        return;
      }
      const prefix = (call.argument('prefix') as string) ?? '';
      const allowList = call.argument('allowList') as Array<string> | null;
      const filtered: Record<string, Any> = {};
      for (const storageKey of Object.keys(all)) {
        if (!storageKey.startsWith(prefix)) {
          continue;
        }
        if (allowList != null && allowList.length > 0 && !allowList.includes(storageKey)) {
          continue;
        }
        filtered[storageKey] = all[storageKey];
      }
      result.success(filtered);
      return;
    }
    if (method === 'clear') {
      result.success(
        this.preferences.clear()
          .then(() => this.preferences!.flush())
          .then(() => true),
      );
      return;
    }
    if (method === 'clearWithParameters') {
      const prefix = (call.argument('prefix') as string) ?? '';
      const allowList = call.argument('allowList') as Array<string> | null;
      const allValuesRaw: Object = await this.preferences.getAll();
      const allValues = allValuesRaw as Record<string, Any>;
      const matches = Object.keys(allValues)
        .filter((storageKey: string) => storageKey.startsWith(prefix))
        .filter((storageKey: string) =>
          allowList == null || allowList.length == 0 || allowList.includes(storageKey));
      const deletions = matches.map((storageKey: string) => this.preferences!.delete(storageKey));
      Promise.all(deletions)
        .then(() => this.preferences!.flush())
        .then(() => result.success(true))
        .catch((error: Error) => result.error('clear_failed', error.message, null));
      return;
    }
    if (method === 'remove') {
      this.preferences.delete(key)
        .then(() => this.preferences!.flush())
        .then(() => result.success(true))
        .catch(() => result.success(false));
      return;
    }
    switch (method) {
      case 'setInt':
        this.preferences.put(key, Number(value));
        break;
      case 'setDouble':
        this.preferences.put(key, Number(value));
        break;
      case 'setBool':
        this.preferences.put(key, Boolean(value));
        break;
      case 'setString':
        this.preferences.put(key, String(value));
        break;
      case 'setStringList':
        this.preferences.put(key, value as Array<string>);
        break;
      default:
        result.notImplemented();
        return;
    }
    this.preferences.flush()
      .then(() => result.success(true))
      .catch((error: Error) => result.error('save_failed', error.message, null));
  }
}
