import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:panorama_viewer/panorama_viewer.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/l10n/strings.dart';
import '../domain/resource.dart';

String viewTitle(ResourceView view) {
  final kind = view.isModel ? S.model : S.panorama;
  return view.label == null ? kind : '$kind : ${view.label}';
}

/// A 360 degree picture or a 3D model, full screen. Drag to turn, pinch to zoom.
class ViewerScreen extends StatelessWidget {
  const ViewerScreen({super.key, required this.view, required this.name});

  final ResourceView view;
  final String name;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      title: Text(name),
    ),
    body: SafeArea(
      child: view.isModel
          ? _Model(view.url)
          : PanoramaViewer(
              child: Image.network(
                view.url,
                errorBuilder: (_, _, _) => const _Failed(),
              ),
            ),
    ),
  );
}

/// The model is downloaded first: the web view may not fetch it from the API.
class _Model extends StatefulWidget {
  const _Model(this.url);

  final String url;

  @override
  State<_Model> createState() => _ModelState();
}

class _ModelState extends State<_Model> {
  late final Future<String> _file = _download();

  Future<String> _download() async {
    final folder = await getTemporaryDirectory();
    final file = File('${folder.path}/view-${widget.url.hashCode}.glb');
    if (!file.existsSync()) await Dio().download(widget.url, file.path);
    return file.uri.toString();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<String>(
    future: _file,
    builder: (context, snapshot) {
      if (snapshot.hasError) return const _Failed();
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      return ModelViewer(
        src: snapshot.data!,
        alt: S.model,
        cameraControls: true,
        backgroundColor: Colors.black,
      );
    },
  );
}

class _Failed extends StatelessWidget {
  const _Failed();

  @override
  Widget build(BuildContext context) => const Center(
    child: Text(S.viewFailed, style: TextStyle(color: Colors.white)),
  );
}
