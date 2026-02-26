import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class UserAvatar extends StatefulWidget {
  static const String fallbackAvatarUrl =
      'https://avatars.githubusercontent.com/u/583231?v=4';

  final String imageUrl;
  final double size;

  const UserAvatar({super.key, required this.imageUrl, required this.size});

  @override
  State<UserAvatar> createState() => _UserAvatarState();
}

class _UserAvatarState extends State<UserAvatar> {
  late String _activeImageUrl;

  @override
  void initState() {
    super.initState();
    _activeImageUrl = widget.imageUrl;
  }

  @override
  void didUpdateWidget(covariant UserAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageUrl != widget.imageUrl) {
      _activeImageUrl = widget.imageUrl;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Image.network(
      _activeImageUrl,
      width: widget.size,
      height: widget.size,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        if (_activeImageUrl != UserAvatar.fallbackAvatarUrl) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            setState(() {
              _activeImageUrl = UserAvatar.fallbackAvatarUrl;
            });
          });
          return _loadingFallback();
        }

        return Container(
          width: widget.size,
          height: widget.size,
          color: AppColors.primary.withValues(alpha: 0.12),
          alignment: Alignment.center,
          child: Icon(
            Icons.person,
            color: AppColors.primary,
            size: widget.size * 0.48,
          ),
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _loadingFallback();
      },
    );
  }

  Widget _loadingFallback() {
    return Container(
      width: widget.size,
      height: widget.size,
      color: AppColors.primary.withValues(alpha: 0.12),
      alignment: Alignment.center,
      child: SizedBox(
        width: widget.size * 0.34,
        height: widget.size * 0.34,
        child: const CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }
}
