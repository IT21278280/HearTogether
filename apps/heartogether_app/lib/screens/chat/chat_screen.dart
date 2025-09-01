import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:vibration/vibration.dart';
import '../../l10n/strings.dart';
import '../../main.dart';
import '../../theme/app_theme.dart';

class ChatScreen extends ConsumerStatefulWidget { 
  final String chatName;
  const ChatScreen({super.key, required this.chatName}); 
  @override 
  ConsumerState<ChatScreen> createState() => _ChatScreenState(); 
}

class _ChatScreenState extends ConsumerState<ChatScreen> with WidgetsBindingObserver {
  final _controller = TextEditingController();
  final _messages = <Map<String, dynamic>>[];
  late stt.SpeechToText _stt;
  final _tts = FlutterTts();
  bool _isListening = false;
  final _scrollController = ScrollController();

  @override 
  void initState(){
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _stt = stt.SpeechToText();
    _initializeTTS();
    _loadMockMessages();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    // Handle keyboard animation optimizations
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _initializeTTS() async {
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.5);
  }

  void _loadMockMessages() {
    _messages.addAll([
      {'text': 'Hi there! Nice to meet you', 'isMe': false, 'time': DateTime.now().subtract(const Duration(minutes: 5))},
      {'text': 'Hello! Nice to meet you too', 'isMe': true, 'time': DateTime.now().subtract(const Duration(minutes: 4))},
      {'text': 'How are you doing today?', 'isMe': false, 'time': DateTime.now().subtract(const Duration(minutes: 3))},
    ]);
  }

  Future<void> _startSTT() async {
    bool available = await _stt.initialize();
    if (available) {
      setState(() => _isListening = true);
      await _stt.listen(onResult: (r){
        setState(() => _controller.text = r.recognizedWords);
      });
    }
  }
  
  Future<void> _stopSTT() async { 
    await _stt.stop(); 
    setState(() => _isListening = false);
  }

  Future<void> _speak(String text) async { 
    await _tts.speak(text); 
  }

  void _send(){
    if(_controller.text.trim().isEmpty) return;
    
    setState(() {
      _messages.add({
        'text': _controller.text.trim(),
        'isMe': true,
        'time': DateTime.now(),
      });
    });
    
    _controller.clear();
    Vibration.hasVibrator().then((v){ 
      if(v == true) Vibration.vibrate(duration: 35); 
    });
  }

  @override
  Widget build(BuildContext context){
    final lang = ref.watch(langProvider);
    final l = L(lang);
    
    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: Text(
          widget.chatName,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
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
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.videocam, color: Colors.white),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Video call feature coming soon!'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppTheme.backgroundGradient,
              ),
              child: ListView.builder(
                controller: _scrollController,
                reverse: true,
                padding: const EdgeInsets.all(16),
                physics: const BouncingScrollPhysics(),
                itemCount: _messages.length,
                itemBuilder: (_, i) {
                  final m = _messages[_messages.length - 1 - i];
                  final isMe = m['isMe'] as bool;
                  
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      mainAxisAlignment: isMe 
                        ? MainAxisAlignment.end 
                        : MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (!isMe) ...[
                          Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Container(
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width * 0.75,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              gradient: isMe 
                                ? AppTheme.primaryGradient
                                : const LinearGradient(
                                    colors: [Colors.white, AppTheme.champagne],
                                  ),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(20),
                                topRight: const Radius.circular(20),
                                bottomLeft: Radius.circular(isMe ? 20 : 4),
                                bottomRight: Radius.circular(isMe ? 4 : 20),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.lividBrown.withValues(alpha: 0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  m['text'] as String,
                                  style: TextStyle(
                                    color: isMe ? Colors.white : AppTheme.lividBrown,
                                    fontSize: 16,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${(m['time'] as DateTime).hour}:${(m['time'] as DateTime).minute.toString().padLeft(2, '0')}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isMe 
                                          ? Colors.white.withValues(alpha: 0.8)
                                          : AppTheme.buccaneer.withValues(alpha: 0.6),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () => _speak(m['text'] as String),
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: isMe 
                                            ? Colors.white.withValues(alpha: 0.2)
                                            : AppTheme.cadillac.withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          Icons.volume_up,
                                          size: 16,
                                          color: isMe 
                                            ? Colors.white
                                            : AppTheme.cadillac,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (isMe) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              gradient: AppTheme.goldGradient,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          
          // Message Input Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.lividBrown.withValues(alpha: 0.1),
                  blurRadius: 12,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  // Microphone Button
                  Container(
                    decoration: BoxDecoration(
                      gradient: _isListening 
                        ? const LinearGradient(colors: [Colors.red, Colors.redAccent])
                        : AppTheme.primaryGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (_isListening ? Colors.red : AppTheme.cadillac)
                              .withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: Icon(_isListening ? Icons.mic : Icons.mic_none),
                      color: Colors.white,
                      onPressed: _isListening ? _stopSTT : _startSTT,
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Text Input
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.cream,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppTheme.champagne,
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        controller: _controller,
                        decoration: InputDecoration(
                          hintText: l.t('type_message'),
                          hintStyle: TextStyle(
                            color: AppTheme.buccaneer.withValues(alpha: 0.6),
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        style: const TextStyle(
                          color: AppTheme.lividBrown,
                          fontSize: 16,
                        ),
                        maxLines: 3,
                        minLines: 1,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // TTS Button
                  Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.goldGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.goldenGrass.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.volume_up),
                      color: Colors.white,
                      onPressed: () => _speak(_controller.text),
                    ),
                  ),
                  const SizedBox(width: 8),
                  
                  // Send Button
                  Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.cadillac.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send),
                      color: Colors.white,
                      onPressed: _send,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
