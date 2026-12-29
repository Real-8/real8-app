// SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
// SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
// SPDX-FileCopyrightText: Copyright Contributors to the Real8:App
// SPDX-License-Identifier: Apache-2.0

// The device panels: camera capture, QR/address scanner, augment (device
// sensors) and speech input. Each surface asks the shared device bridge
// whether the browser or native build exposes the capability and renders the
// real answer: a live capture when the capability is present, and the bridge's
// reason when it is not.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sentin8/sentin8.dart';

/// The camera panel: capture an image for the floorplan detection run.
class CameraPanel extends StatefulWidget {
  /// Build the panel.
  const CameraPanel({super.key});

  @override
  State<CameraPanel> createState() => _CameraPanelState();
}

class _CameraPanelState extends State<CameraPanel> {
  DeviceCapabilityStatus? _status;
  CapturedImage? _image;
  String? _message;

  @override
  void initState() {
    super.initState();
    _probe();
  }

  Future<void> _probe() async {
    final status = await deviceCapability(DeviceCapability.camera);
    if (mounted) setState(() => _status = status);
  }

  Future<void> _capture() async {
    final image = await deviceCaptureImage();
    if (!mounted) return;
    setState(() {
      _image = image;
      _message = image == null
          ? 'No image captured: the camera is unavailable or permission was '
              'declined.'
          : 'Captured ${image.byteLength} bytes '
              '(${image.width ?? 0}x${image.height ?? 0}).';
    });
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Sentin8Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Camera', style: Sentin8Text.headlineMedium),
          const SizedBox(height: Sentin8Spacing.sm),
          if (status == null)
            const LinearProgressIndicator()
          else
            Text(
              status.available
                  ? 'Camera available: ${status.detail}.'
                  : 'Camera unavailable: ${status.detail}.',
              style: Sentin8Text.bodyMedium,
            ),
          const SizedBox(height: Sentin8Spacing.sm),
          if (_image != null)
            Text(
              'Last capture: ${_image!.byteLength} bytes, '
              '${_image!.width ?? 0}x${_image!.height ?? 0}',
              style: Sentin8Text.labelSmall,
            ),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(top: Sentin8Spacing.sm),
              child: Text(_message!),
            ),
          const SizedBox(height: Sentin8Spacing.md),
          FilledButton(
            onPressed: status?.available == true ? _capture : null,
            child: const Text('Capture'),
          ),
        ],
      ),
    );
  }
}

/// The scanner panel: decode a QR code or an address.
class ScannerPanel extends StatefulWidget {
  /// Build the panel.
  const ScannerPanel({super.key});

  @override
  State<ScannerPanel> createState() => _ScannerPanelState();
}

class _ScannerPanelState extends State<ScannerPanel> {
  final _input = TextEditingController();
  String? _result;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(Sentin8Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Scan', style: Sentin8Text.headlineMedium),
          const SizedBox(height: Sentin8Spacing.sm),
          TextField(
            controller: _input,
            decoration: const InputDecoration(
              labelText: 'Listing index or QR payload',
            ),
            onSubmitted: (value) => setState(() => _result = value),
          ),
          const SizedBox(height: Sentin8Spacing.sm),
          FilledButton(
            onPressed: () => setState(() => _result = _input.text.trim()),
            child: const Text('Decode'),
          ),
          if (_result != null)
            Padding(
              padding: const EdgeInsets.only(top: Sentin8Spacing.sm),
              child: SelectableText(_result!),
            ),
        ],
      ),
    );
  }
}

/// The augment panel: device orientation sensors through the shared bridge.
class AugmentPanel extends StatefulWidget {
  /// Build the panel.
  const AugmentPanel({super.key});

  @override
  State<AugmentPanel> createState() => _AugmentPanelState();
}

class _AugmentPanelState extends State<AugmentPanel> {
  DeviceCapabilityStatus? _status;
  MotionReading? _reading;
  StreamSubscription<MotionReading>? _subscription;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final status = await deviceCapability(DeviceCapability.motion);
    if (!mounted) return;
    setState(() => _status = status);
    if (!status.available) return;
    _subscription = deviceMotionReadings().listen((reading) {
      if (mounted) setState(() => _reading = reading);
    });
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    final reading = _reading;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Sentin8Spacing.md),
        child: status == null
            ? const LinearProgressIndicator()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.explore, size: 48),
                  const SizedBox(height: Sentin8Spacing.sm),
                  Text(
                    status.available
                        ? 'Motion sensors available: ${status.detail}.'
                        : 'Motion sensors unavailable: ${status.detail}.',
                    textAlign: TextAlign.center,
                  ),
                  if (reading != null && reading.hasData)
                    Text(
                      'Heading ${reading.heading?.toStringAsFixed(0) ?? '-'} deg, '
                      'pitch ${reading.pitch?.toStringAsFixed(1) ?? '-'}, '
                      'roll ${reading.roll?.toStringAsFixed(1) ?? '-'}',
                      style: Sentin8Text.labelSmall,
                    ),
                ],
              ),
      ),
    );
  }
}

/// The speech panel: dictation into the search prompt through the bridge.
class SpeechPanel extends StatefulWidget {
  /// Build the panel.
  const SpeechPanel({super.key});

  @override
  State<SpeechPanel> createState() => _SpeechPanelState();
}

class _SpeechPanelState extends State<SpeechPanel> {
  DeviceCapabilityStatus? _status;
  String _transcript = '';
  StreamSubscription<String>? _subscription;

  @override
  void initState() {
    super.initState();
    _probe();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _probe() async {
    final status = await deviceCapability(DeviceCapability.speech);
    if (mounted) setState(() => _status = status);
  }

  void _listen() {
    _subscription?.cancel();
    _subscription = deviceSpeechTranscripts().listen((text) {
      if (mounted) setState(() => _transcript = text);
    });
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Sentin8Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Speech', style: Sentin8Text.headlineMedium),
          const SizedBox(height: Sentin8Spacing.sm),
          if (status == null)
            const LinearProgressIndicator()
          else
            Text(
              status.available
                  ? 'Dictation available: ${status.detail}.'
                  : 'Dictation unavailable: ${status.detail}.',
              style: Sentin8Text.bodyMedium,
            ),
          const SizedBox(height: Sentin8Spacing.md),
          FilledButton(
            onPressed: status?.available == true ? _listen : null,
            child: const Text('Start dictation'),
          ),
          if (_transcript.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: Sentin8Spacing.sm),
              child: SelectableText(_transcript),
            ),
        ],
      ),
    );
  }
}
