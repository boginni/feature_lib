import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

class AuthLegalMarkdownComponent extends StatelessWidget {
  const AuthLegalMarkdownComponent({
    super.key,
    required this.markdown,
    required this.maxContentWidth,
    required this.onOpenLink,
  });

  final String markdown;
  final double maxContentWidth;
  final ValueChanged<String> onOpenLink;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxContentWidth),
        child: Markdown(
          data: markdown,
          selectable: true,
          padding: const EdgeInsets.all(24),
          onTapLink: (text, href, title) {
            if (href != null) {
              onOpenLink(href);
            }
          },
        ),
      ),
    );
  }
}
