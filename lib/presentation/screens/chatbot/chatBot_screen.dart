// dart:io avoided for web compatibility; use XFile/bytes instead

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pbl6_vietnomi_mobile/presentation/routes/app_routes.dart';
import 'dart:typed_data';
// import 'package:url_launcher/url_launcher.dart';

import '../../../services/api_service.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});
  @override
  _ChatbotScreenState createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Danh sách message hiển thị
  final List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;
  Uint8List? _pinnedImageBytes;
  String? _pinnedImageName;

  // Future<void> _openLink(String? href) async {
  //   if (href == null) return;

  //   final uri = Uri.tryParse(href);
  //   if (uri == null) {
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(const SnackBar(content: Text('Link không hợp lệ')));
  //     return;
  //   }

  //   if (await canLaunchUrl(uri)) {
  //     await launchUrl(
  //       uri,
  //       mode: LaunchMode.externalApplication, // mở browser ngoài
  //     );
  //   } else {
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text('Không thể mở link: $href')));
  //   }
  // }

  void sendMessage() async {
    final userText = _controller.text.trim();
    // allow sending when there is text or a pinned image
    if (userText.isEmpty && _pinnedImageBytes == null) return;
    if (_isLoading) return;

    setState(() {
      // Prepare user message; include image bytes if pinned so it stays in chat
      final Map<String, dynamic> userMsg = {
        "answer": userText.isNotEmpty
            ? userText
            : (_pinnedImageBytes != null ? "[Đã gửi ảnh]" : ""),
        "is_user": true,
      };
      if (_pinnedImageBytes != null) {
        userMsg["image_bytes"] = _pinnedImageBytes;
        if (_pinnedImageName != null) userMsg["image_name"] = _pinnedImageName;
      }

      _messages.add(userMsg);
      _isLoading = true;
    });

    _controller.clear();

    try {
      // Gọi API chatbot, truyền image nếu có
      final response = await fetchChatbotResponse(
        userText,
        imageFile: _pinnedImageBytes,
      );

      setState(() {
        // Thêm response từ chatbot
        _messages.add({
          "answer": response["answer"],
          "similar_foods": response["similar_foods"],
          "is_user": false,
        });
        _isLoading = false;
      });

      setState(() {
        _pinnedImageBytes = null;
        _pinnedImageName = null;
      });
      // Tự động scroll xuống cuối
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    } catch (e) {
      setState(() {
        _messages.add({
          "answer":
              "Xin lỗi, đã có lỗi xảy ra khi kết nối tới dịch vụ trợ lý ẩm thực. Vui lòng thử lại sau.",
          "similar_foods": [],
          "is_user": false,
        });
        _isLoading = false;
      });

      // Tự động scroll xuống cuối
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    }
  }

  // Picks an image from gallery and sets it as pinned image
  Future<void> _pickPinnedImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _pinnedImageBytes = bytes;
          _pinnedImageName = picked.name;
        });
        // scroll to bottom to show thumbnail if chat is scrolled
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
    } catch (e) {
      // ignore or show toast
      print('Image pick error: $e');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  String _formatMarkdownContent(String content) {
    // Đảm bảo có xuống dòng sau các heading
    content = content.replaceAllMapped(
      RegExp(r'(^|\n)(#{1,6})\s*([^\n]+)'),
      (match) => '${match.group(1)}${match.group(2)} ${match.group(3)}\n',
    );

    // Đảm bảo có xuống dòng trước và sau code blocks
    content = content.replaceAllMapped(
      RegExp(r'```([^`]+)```'),
      (match) => '\n```${match.group(1)}```\n',
    );

    return content.trim();
  }

  Future<Map<String, dynamic>> fetchChatbotResponse(
    String message, {
    Uint8List? imageFile,
  }) async {
    try {
      final data = await ApiService.chatbot(
        message: message,
        imageFile: imageFile,
      );

      return {
        "answer":
            data['answer']?.toString() ??
            "Xin lỗi, tôi không thể trả lời câu hỏi này.",
        "similar_foods": data['similar_foods'] ?? [],
      };
    } catch (e) {
      print('Chatbot API Error: $e');
      rethrow;
    }
  }

  Widget buildLoadingMessage() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          buildAvatar(false),
          const SizedBox(width: 10),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.orange.shade600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    "Đang suy nghĩ...",
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 15,
                      height: 1.4,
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

  Widget buildAvatar(bool isUser) {
    return CircleAvatar(
      radius: 18,
      backgroundColor: isUser ? Colors.orange : Colors.green,
      child: Icon(
        isUser ? Icons.person : Icons.restaurant_menu,
        color: Colors.white,
        size: 18,
      ),
    );
  }

  Widget buildMessage(Map<String, dynamic> msg) {
    final isUser = msg["is_user"] ?? false;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!isUser) buildAvatar(false),
          if (!isUser) const SizedBox(width: 10),
          Flexible(
            child: Column(
              crossAxisAlignment: isUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(isUser ? 14 : 12),
                  decoration: BoxDecoration(
                    color: isUser
                        ? Colors.orange.shade600
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: isUser
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      isUser
                          ? Text(
                              msg["answer"] ?? "",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                height: 1.4,
                              ),
                            )
                          : MarkdownBody(
                              data: _formatMarkdownContent(msg["answer"] ?? ""),
                              styleSheet: MarkdownStyleSheet(
                                p: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 15,
                                  height: 1.4,
                                ),
                                strong: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                                em: const TextStyle(
                                  fontStyle: FontStyle.italic,
                                  color: Colors.black87,
                                ),
                                code: TextStyle(
                                  backgroundColor: Colors.grey.shade300,
                                  fontFamily: 'monospace',
                                  fontSize: 14,
                                  color: Colors.black87,
                                ),
                                codeblockDecoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                blockquote: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontStyle: FontStyle.italic,
                                ),
                                blockquoteDecoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  border: Border(
                                    left: BorderSide(
                                      color: Colors.orange.shade400,
                                      width: 4,
                                    ),
                                  ),
                                ),
                                h1: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                                h2: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                                h3: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                                listBullet: TextStyle(
                                  color: Colors.orange.shade600,
                                ),
                                tableHead: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                                tableBody: const TextStyle(
                                  color: Colors.black87,
                                ),
                                tableBorder: TableBorder.all(
                                  color: Colors.grey.shade400,
                                  width: 1,
                                ),
                              ),
                              selectable: true,
                              onTapLink: (text, href, title) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Link: $href'),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                                // _openLink(href);
                              },
                            ),
                      if (msg["similar_foods"] != null &&
                          (msg['similar_foods'] as List).isNotEmpty)
                        Column(
                          crossAxisAlignment: isUser
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 10),
                            const Text(
                              "Món ăn tương tự:",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: (msg['similar_foods'] as List)
                                    .map(
                                      (dish) => GestureDetector(
                                        onTap: () {
                                          final String dishId = dish["id"]
                                              .toString();

                                          print('Dish tapped: ID $dishId');
                                          Navigator.pushNamed(
                                            context,
                                            AppRoutes.detail,
                                            arguments: dishId,
                                          );
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            right: 8.0,
                                          ),
                                          child: buildFoodCard(dish),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),

                // If message contains image bytes, show image right below the message bubble
                if (msg["image_bytes"] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Align(
                      alignment: isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          color: Colors.grey.shade200,
                          child: Image.memory(
                            msg["image_bytes"],
                            width: MediaQuery.of(context).size.width * 0.6,
                            height: 180,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  width:
                                      MediaQuery.of(context).size.width * 0.6,
                                  height: 180,
                                  color: Colors.grey.shade300,
                                  child: const Icon(
                                    Icons.broken_image,
                                    color: Colors.grey,
                                  ),
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (isUser) const SizedBox(width: 10),
          if (isUser) buildAvatar(true),
        ],
      ),
    );
  }

  Widget buildFoodCard(Map<String, dynamic> dish) {
    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            blurRadius: 6,
            spreadRadius: 1,
            offset: Offset(0, 2),
            color: Colors.black12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
            child: Image.network(
              dish["image_link"] ?? "",
              width: double.infinity,
              height: 100,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: double.infinity,
                height: 100,
                color: Colors.grey.shade300,
                child: const Icon(Icons.broken_image, color: Colors.grey),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              dish["dish_name"] ?? "",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              dish["description"] ?? "",
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          "Trợ Lý Ẩm Thực",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
        elevation: 1,
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Tôi có thể giúp gì cho bạn?",
                          style: TextStyle(
                            color: Colors.orange.shade500,
                            fontSize: 22,
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    physics: const BouncingScrollPhysics(),
                    itemCount: _messages.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _messages.length && _isLoading) {
                        return buildLoadingMessage();
                      }
                      return buildMessage(_messages[index]);
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onSubmitted: (_) => sendMessage(),
                    decoration: InputDecoration(
                      hintText: "Nhập tin nhắn...",
                      filled: true,
                      fillColor: Colors.grey.shade200,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Thumbnail for pinned image (if any)
                if (_pinnedImageBytes != null)
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                            image: DecorationImage(
                              image: MemoryImage(_pinnedImageBytes!),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        // Clear (x) button overlay
                        Positioned(
                          top: -6,
                          right: -6,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _pinnedImageBytes = null;
                                _pinnedImageName = null;
                              });
                            },
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.7),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1,
                                ),
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Pin image button
                GestureDetector(
                  onTap: _isLoading ? null : _pickPinnedImage,
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.grey.shade200,
                    child: Icon(
                      Icons.push_pin,
                      color: Colors.orange.shade700,
                      size: 18,
                    ),
                  ),
                ),

                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _isLoading ? null : sendMessage,
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: _isLoading
                        ? Colors.grey.shade400
                        : Colors.orange.shade600,
                    child: _isLoading
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Icon(Icons.send, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
