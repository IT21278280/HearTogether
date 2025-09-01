import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import '../../theme/app_theme.dart';
import '../../services/video_call_service.dart';
import '../../models/user_profile.dart';

class CallScreen extends StatefulWidget {
  final UserProfile recipient;

  const CallScreen({
    super.key,
    required this.recipient,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  final VideoCallService _videoCallService = VideoCallService();
  bool _isCallActive = false;
  bool _isMuted = false;
  bool _isVideoEnabled = true;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeCall();
  }

  @override
  void dispose() {
    _videoCallService.dispose();
    super.dispose();
  }


  Future<void> _initializeCall() async {
    try {
      await _videoCallService.initialize();
      await _videoCallService.joinChannel('heartogether_${widget.recipient.uid}');
      setState(() {
        _isInitialized = true;
        _isCallActive = true;
      });
      debugPrint('Call initialized with ${widget.recipient.displayName}');
    } catch (e) {
      debugPrint('Failed to initialize call: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start call: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });
    _videoCallService.toggleMicrophone(_isMuted);
    debugPrint('Microphone ${_isMuted ? 'muted' : 'unmuted'}');
  }

  void _toggleVideo() {
    setState(() {
      _isVideoEnabled = !_isVideoEnabled;
    });
    _videoCallService.toggleCamera(!_isVideoEnabled);
    debugPrint('Video ${_isVideoEnabled ? 'enabled' : 'disabled'}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.recipient.displayName),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.primaryGradient,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Video area
            Expanded(
              flex: 4,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.black,
                ),
                child: _isInitialized && _isCallActive
                    ? Stack(
                        children: [
                          // Remote video
                          _videoCallService.remoteUid != null
                              ? AgoraVideoView(
                                  controller: VideoViewController.remote(
                                    rtcEngine: _videoCallService.engine!,
                                    canvas: VideoCanvas(
                                      uid: _videoCallService.remoteUid!,
                                    ),
                                    connection: const RtcConnection(),
                                  ),
                                )
                              : Container(
                                  width: double.infinity,
                                  height: double.infinity,
                                  color: Colors.grey[800],
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      CircleAvatar(
                                        radius: 60,
                                        backgroundImage: widget.recipient.photoURL.isNotEmpty
                                            ? NetworkImage(widget.recipient.photoURL)
                                            : null,
                                        child: widget.recipient.photoURL.isEmpty
                                            ? const Icon(Icons.person, size: 60, color: Colors.white54)
                                            : null,
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Calling ${widget.recipient.displayName}...',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                          // Local video (small overlay)
                          if (_isVideoEnabled)
                            Positioned(
                              top: 20,
                              right: 20,
                              child: Container(
                                width: 120,
                                height: 160,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: AgoraVideoView(
                                    controller: VideoViewController(
                                      rtcEngine: _videoCallService.engine!,
                                      canvas: const VideoCanvas(uid: 0),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      )
                    : const Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.cadillac,
                        ),
                      ),
              ),
            ),
            // Call controls
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Mute button
                  Container(
                    decoration: BoxDecoration(
                      gradient: _isMuted
                          ? const LinearGradient(colors: [Colors.red, Colors.redAccent])
                          : const LinearGradient(
                              colors: [AppTheme.buccaneer, AppTheme.lividBrown],
                            ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (_isMuted ? Colors.red : AppTheme.buccaneer).withValues(alpha: 0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: FloatingActionButton(
                      heroTag: "mute",
                      onPressed: _toggleMute,
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      child: Icon(
                        _isMuted ? Icons.mic_off : Icons.mic,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                  // Call/Hang up button
                  Container(
                    decoration: BoxDecoration(
                      gradient: _isCallActive
                          ? const LinearGradient(colors: [Colors.red, Colors.redAccent])
                          : const LinearGradient(colors: [Colors.green, Colors.lightGreen]),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (_isCallActive ? Colors.red : Colors.green).withValues(alpha: 0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: FloatingActionButton.large(
                      heroTag: "call",
                      onPressed: () async {
                        await _videoCallService.leaveChannel();
                        if (mounted && context.mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      child: const Icon(
                        Icons.call_end,
                        size: 32,
                      ),
                    ),
                  ),
                  // Video toggle button
                  Container(
                    decoration: BoxDecoration(
                      gradient: _isVideoEnabled 
                        ? AppTheme.primaryGradient
                        : const LinearGradient(colors: [Colors.red, Colors.redAccent]),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (_isVideoEnabled ? AppTheme.cadillac : Colors.red)
                              .withValues(alpha: 0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: FloatingActionButton(
                      heroTag: "video",
                      onPressed: _toggleVideo,
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      child: Icon(
                        _isVideoEnabled ? Icons.videocam : Icons.videocam_off,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Captions area
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.white, AppTheme.champagne],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.lividBrown.withValues(alpha: 0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      gradient: AppTheme.goldGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.closed_caption,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Auto-captions will appear here...',
                      style: TextStyle(
                        color: AppTheme.buccaneer.withValues(alpha: 0.8),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
