import 'package:flutter/foundation.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';

class VideoCallService {
  static const String appId = "188d542a781c4004ac758fe7e66dd1c6"; 
  RtcEngine? _engine;
  bool _isJoined = false;
  int? _remoteUid;

  // Initialize Agora engine
  Future<void> initialize() async {
    try {
      // Request permissions
      await [Permission.microphone, Permission.camera].request();

      // Create RTC engine
      _engine = createAgoraRtcEngine();
      await _engine!.initialize(const RtcEngineContext(
        appId: appId,
        channelProfile: ChannelProfileType.channelProfileCommunication,
      ));

      // Register event handlers
      _engine!.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            debugPrint("Local user ${connection.localUid} joined");
            _isJoined = true;
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            debugPrint("Remote user $remoteUid joined");
            _remoteUid = remoteUid;
          },
          onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
            debugPrint("Remote user $remoteUid left channel");
            _remoteUid = null;
          },
          onTokenPrivilegeWillExpire: (RtcConnection connection, String token) {
            debugPrint('[onTokenPrivilegeWillExpire] connection: ${connection.toJson()}, token: $token');
          },
        ),
      );

      // Enable video
      await _engine!.enableVideo();
      await _engine!.startPreview();
    } catch (e) {
      debugPrint('Error initializing Agora: $e');
      rethrow;
    }
  }

  // Join a channel
  Future<void> joinChannel(String channelName, {String? token}) async {
    try {
      if (_engine == null) {
        await initialize();
      }

      await _engine!.joinChannel(
        token: token ?? '',
        channelId: channelName,
        uid: 0,
        options: const ChannelMediaOptions(),
      );
    } catch (e) {
      debugPrint('Error joining channel: $e');
      rethrow;
    }
  }

  // Leave channel
  Future<void> leaveChannel() async {
    try {
      await _engine?.leaveChannel();
      _isJoined = false;
      _remoteUid = null;
    } catch (e) {
      debugPrint('Error leaving channel: $e');
    }
  }

  // Toggle microphone
  Future<void> toggleMicrophone(bool mute) async {
    try {
      await _engine?.muteLocalAudioStream(mute);
    } catch (e) {
      debugPrint('Error toggling microphone: $e');
    }
  }

  // Toggle camera
  Future<void> toggleCamera(bool disable) async {
    try {
      await _engine?.muteLocalVideoStream(disable);
    } catch (e) {
      debugPrint('Error toggling camera: $e');
    }
  }

  // Switch camera
  Future<void> switchCamera() async {
    try {
      await _engine?.switchCamera();
    } catch (e) {
      debugPrint('Error switching camera: $e');
    }
  }

  // Dispose resources
  Future<void> dispose() async {
    try {
      await leaveChannel();
      await _engine?.release();
      _engine = null;
    } catch (e) {
      debugPrint('Error disposing video call service: $e');
    }
  }

  // Getters
  bool get isJoined => _isJoined;
  int? get remoteUid => _remoteUid;
  RtcEngine? get engine => _engine;
}
