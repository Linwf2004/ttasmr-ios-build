#
# iOS 本地插件 podspec
#
Pod::Spec.new do |s|
  s.name             = 'notification_audio_player'
  s.version          = '1.0.0'
  s.summary          = 'Notification audio player (iOS recreation of com.chen.notification_audio_player)'
  s.description      = <<-DESC
                        AVAudioPlayer + MPNowPlayingInfoCenter implementation that mirrors the
                        Android NotificationAudioPlayer plugin found in the original APK.
                       DESC
  s.homepage         = 'https://example.com/ttasmr'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'ttasmr' => 'dev@example.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform         = :ios, '12.0'
  s.swift_version    = '5.0'

  s.frameworks       = 'AVFoundation', 'MediaPlayer'

  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
end
