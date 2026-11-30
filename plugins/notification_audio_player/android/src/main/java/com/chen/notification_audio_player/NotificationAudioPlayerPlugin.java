package com.chen.notification_audio_player;

import android.app.Service;
import android.content.Intent;
import android.os.IBinder;

/**
 * 与原 APK 中的前台播放服务同名（com.chen.notification_audio_player.AudioService）。
 *
 * 说明：本工程只面向 iOS 打包，此 Android 侧文件为占位，保证 pubspec 里
 * pluginClass 声明完整、flutter build ios 时不因缺少 android 目录而告警。
 * 真正需要 Android 构建时，在这里补 ExoPlayer/MediaPlayer 实现。
 */
public class NotificationAudioPlayerPlugin {
    // 占位：Android 端实现不在本次 iOS 转换范围内。
}

class AudioService extends Service {
    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }
}
