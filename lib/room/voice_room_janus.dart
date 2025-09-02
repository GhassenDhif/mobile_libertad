import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:janus_client/janus_client.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:permission_handler/permission_handler.dart';

class VoiceRoomJanus extends StatefulWidget {
  final String apiBase; // e.g. http://192.168.1.54:4000
  final String userId;  // your logged-in user id
  final String display; // shown in room

  const VoiceRoomJanus({super.key, required this.apiBase, required this.userId, required this.display});

  @override
  State<VoiceRoomJanus> createState() => _VoiceRoomJanusState();
}

class _VoiceRoomJanusState extends State<VoiceRoomJanus> {
  JanusClient? janus;
  JanusSession? session;
  JanusPlugin? roomHandle;
  final _subs = <int, JanusPlugin>{};
  MediaStream? _mic;
  bool _isPublisher = false;
  late String _wsUrl;
  late int _roomId;

  Future<void> _join() async {
    await Permission.microphone.request();

    // 1) fetch Janus config
    final cfg = await http.get(Uri.parse('${widget.apiBase}/api/voice/config'));
    final cfgJson = jsonDecode(cfg.body);
    _wsUrl = cfgJson['wsUrl'];
    _roomId = cfgJson['roomId'];

    // 2) try to claim a mic seat
    final claim = await http.post(
      Uri.parse('${widget.apiBase}/api/voice/claim'),
      headers: {'Content-Type':'application/json'},
      body: jsonEncode({'userId': widget.userId}),
    );
    _isPublisher = claim.statusCode == 200;

    // 3) connect to Janus
    janus = JanusClient(
      server: [_wsUrl],
      iceServers: [
        RTCIceServer(urls: 'stun:stun.l.google.com:19302'),
        // add TURN if needed
      ],
    );
    await janus!.connect();
    session = await janus!.createSession();
    roomHandle = await session!.attach(JanusPlugins.VIDEO_ROOM);

    if (_isPublisher) {
      // join as publisher
      await roomHandle!.send(data: {
        "request": "join", "ptype": "publisher", "room": _roomId, "display": widget.display,
      });

      _mic = await navigator.mediaDevices.getUserMedia({
        "audio": {"echoCancellation": true, "noiseSuppression": true, "autoGainControl": true},
        "video": false
      });
      final offer = await roomHandle!.createOffer(audioRecv: false, videoRecv: false, stream: _mic);
      final conf = await roomHandle!.send(data: {"request": "configure", "audio": true, "video": false, "bitrate": 128000}, jsep: offer);
      if (conf?["jsep"] != null) await roomHandle!.handleRemoteJsep(conf!["jsep"]);
    } else {
      // join as listener (we will subscribe to publishers)
      await roomHandle!.send(data: {"request": "join", "ptype": "subscriber", "room": _roomId});
    }

    // subscribe to remote publishers
    roomHandle!.messages?.listen((event) async {
      final data = event.plugindata?["data"];
      final jsep = event.jsep;

      if (data?["videoroom"] == "event" && data["publishers"] != null) {
        for (final pub in (data["publishers"] as List)) {
          final feedId = pub["id"] as int;
          if (_subs.containsKey(feedId)) continue;

          final sub = await session!.attach(JanusPlugins.VIDEO_ROOM);
          _subs[feedId] = sub;

          await sub.send(data: {"request": "join", "room": _roomId, "ptype": "subscriber", "feed": feedId});
          sub.messages?.listen((ev) async {
            if (ev.jsep != null && ev.jsep!["type"] == "offer") {
              final ans = await sub.createAnswer(audioRecv: true, videoRecv: false);
              await sub.send(data: {"request":"start","room":_roomId}, jsep: ans);
            }
          });
          sub.remoteStream?.listen((MediaStream stream) async {
            final r = RTCVideoRenderer();
            await r.initialize();
            r.srcObject = stream; // audio will play
          });
        }
      }
      if (jsep != null && jsep["type"] == "answer") {
        await roomHandle!.handleRemoteJsep(jsep);
      }
    });

    setState(() {});
  }

  Future<void> _leave() async {
    try {
      await http.post(
        Uri.parse('${widget.apiBase}/api/voice/release'),
        headers: {'Content-Type':'application/json'},
        body: jsonEncode({'userId': widget.userId}),
      );
    } catch (_) {}
    _mic?.getTracks().forEach((t) => t.stop());
    await roomHandle?.hangup();
    await session?.dispose();
    await janus?.dispose();
  }

  @override
  void initState() { super.initState(); _join(); }
  @override
  void dispose() { _leave(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Voice Room (max 9 mics)')),
      body: Center(child: Text(_isPublisher ? 'You have the mic' : 'Listener mode')),
    );
  }
}
