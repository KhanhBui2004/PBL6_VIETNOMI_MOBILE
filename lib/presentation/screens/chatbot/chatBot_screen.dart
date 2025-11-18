import 'package:flutter/material.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});
  @override
  _ChatbotScreenState createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _controller = TextEditingController();

  final Map<String, dynamic> data = {
    "answer":
        "Dựa trên thông tin bạn cung cấp, dưới đây là một số gợi ý về món thịt gà:\n\n1. Gà nướng chảo: Đây là một phương pháp nướng mới không dùng lò, với thịt gà có lớp da ươm màu vàng rụm và hương vị thơm ngon.\n2. Thịt gà kho rau răm: Món ăn này có thịt gà mềm, mang màu vàng tự nhiên, rất hấp dẫn và ăn ngon.\n3. Gà hon đậu phộng: Thịt gà thơm kết hợp với đậu phộng rang bùi, tạo nên một món ăn lạ miệng.\n4. Đu đủ xào thịt gà: Món ăn này có thịt gà mềm nhưng vẫn giữ độ dai ngon, cùng vị đu đủ ngọt thanh.\n\nHy vọng những gợi ý này sẽ giúp bạn có thêm ý tưởng cho món thịt gà!",
    "similar_foods": [
      {
        "id": 100,
        "dish_name": "Gà nướng chảo",
        "description":
            "Các bạn đã bao giờ thắc mắc liệu có cách nào chế biến món gà nướng mà không cần lò không Hôm nay Món Ngon Mỗi Ngày sẽ bật mí các bạn một phương pháp nướng mới không dùng lò với món Gà nướng áp chảo. Thịt gà với lớp da ươm màu vàng rụm, hương vị thơm ngon hoà quyện chắc chắn sẽ khiến bàn cơm gia đình hôm nay thật thú vị đấy",
        "dish_type": "Món mặn",
        "serving_size": "4 người",
        "cooking_time": "20",
        "ingredients":
            "Thịt gà má đùi 4 cái, Hạt ngò tươi 1 muỗng, Tỏi 4 tép, Hành tím 2 củ, Ớt hiểm 4 trái, Vỏ chanh vàng mài nhỏ 2 muỗng, Nước cốt chanh vàng 2 muỗng, Mật ong, nước mắm, dầu ăn, Ngò rí, hành tím, tỏi, tiêu, Ăn kèm: xà lách, cà chua, muối ớt chanh, Bột ngọt AJI-NO-MOTO",
        "cooking_method":
            "Đặt chảo lên bếp cho nóng, phết 1 lớp dầu, gắp miếng thịt gà đặt phần da áp lên mặt chảo nướng chín thơm, sau đó trở miếng thịt nướng chín mặt còn lại.",
        "calories": 337,
        "fat": 18,
        "fiber": 4,
        "sugar": 23,
        "protein": 9,
        "image_link":
            "https://monngonmoingay.com/wp-content/uploads/2016/08/58-GaNuongChao-540-360.jpg",
        "nutrient_content": "337, 18, 4, 23, 9",
        "matching_count": 1,
      },
      {
        "id": 148,
        "dish_name": "Thịt gà kho rau răm",
        "description":
            "Thịt gà kho rau răm là món của miền Trung ăn ngon và rất bắt cơm, thịt gà vừa mềm, vừa mang màu vàng tự nhiên, rất hấp dẫn.",
        "dish_type": "Món mặn",
        "serving_size": "4 người",
        "cooking_time": "20",
        "ingredients":
            "- Thịt gà: 500g, - Rau răm: 200g, - Dừa xiêm: 1 trái, - Ớt sừng: 1 trái, - Tỏi băm, - Tiêu, muối, đường, - Dầu ăn, nước mắm, Hạt nêm Aji-ngon Heo",
        "cooking_method":
            "Đun nóng ít dầu, cho gà vào chiên áp chảo, chiết lượng dầu thừa ra chén. Cho thêm 1/2 lít nước dừa xiêm vào nấu với gà, nêm 2 muỗng nước mắm và 1 muỗng đường, cho ớt sừng, 1/2 lượng rau răm vào, kho lửa nhỏ đến khi gà mềm và cạn nước thì cho lượng rau răm còn lại vào, nấu thêm khoảng 2 phút rồi tắt bếp.",
        "calories": 337,
        "fat": 19,
        "fiber": 7,
        "sugar": 11,
        "protein": 36,
        "image_link":
            "https://monngonmoingay.com/wp-content/uploads/2015/08/IMG-2781-thit-ga-kho-rau-ram.png",
        "nutrient_content": "337, 19, 7, 11, 36",
        "matching_count": 1,
      },
      {
        "id": 445,
        "dish_name": "Bánh gà chiên xốt mè",
        "description":
            "Bánh có sự kết dình và không bị bể, có độ dai và độ xốp. Bánh chín, lớp vỏ bột bên ngoài thì vàng giòn rất hấp dẫn. Vị đậm đà, bùi của hạt sen, thơm của mè. Thịt gà, giò sống, hạt se, trứng muối là những nguyên liệu rất phổ biến và thông dụng với tất cả mọi gia đình, rất dễ kết hợp để tạo nên món ăn cho bữa cơm hàng ngày trong gia đình.",
        "dish_type": "Món mặn",
        "serving_size": "4 người",
        "cooking_time": "30",
        "ingredients":
            "Thịt gà xay: 200g, Giò sống: 100g, Hạt sen tươi: 100g, Lòng đỏ trứng muối: 2 Cái, Bắp mỹ: 50g, Mè trắng rang: 50g, Cọng ngò rí cắt nhỏ: 2 muỗng, Nước chanh: 1/2 muỗng, Mỡ heo: 50g, ĂN KÈM: Salad các loại xà lách dún xanh, xà lách Mỹ, cà chua bi, dưa leo., Gia vị: Dầu ăn, Hành phi, Bột ngọt AJI-NO-MOTO, Xốt Mayonnaise Aji-mayo Vị Nguyên Bản, Gia vị nêm sẵn Aji-Quick Bột tẩm khô chiên giòn",
        "cooking_method":
            "Tạo hình: Chia lượng gà thành 2 phần, tạo hình bánh lớn tròn dẹp có đường kính 12-14cm, tẩm qua bột chiên giòn, se tròn sau đó ấn dẹp phần thịt gà để tạo thành những cái bánh tròn. Khuấy xốt ăn kèm: Khuấy đều 3 muỗng Xốt Mayonnaise Aji-mayo, 50g mè trắng rang xay nhỏ, 1/2 muỗng nước cốt chanh, ớt băm Chiên bánh gà: Làm nóng dầu, lăng đều bánh gà qua Aji-Quick Bột tẩm khô chiên giòn, lần lượt thả vào chiên với lửa vừa, khi bánh gà chín vàng giòn gắp ra giấy thấm dầu.",
        "calories": 287,
        "fat": 33,
        "fiber": 7,
        "sugar": 15,
        "protein": 10,
        "image_link":
            "https://monngonmoingay.com/wp-content/uploads/2022/03/banh-ga-chien-xo-me-880.jpg",
        "nutrient_content": "287, 33, 7, 15, 10",
        "matching_count": 1,
      },
      {
        "id": 487,
        "dish_name": "Đu đủ xào thịt gà",
        "description":
            "Thử tài với món đu đủ xào thịt gà, bạn sẽ mang tới một món ăn vừa quen vừa lạ cho gia đình tuần này nhé. Thịt gà mềm nhưng vẫn giữ độ dai ngon cùng vị đu đủ ngọt thanh.Bạn còn đợi gì mà không thử ngay nào",
        "dish_type": "Món mặn",
        "serving_size": "4 người",
        "cooking_time": "20",
        "ingredients":
            "Thịt gà má đùi không xương 150g, Đu đủ hườm 250g, Bông hẹ 100g, Lá rau quế 20g, Hành tỏi băm, muối, tiêu xay, Dầu ăn, Bột ngọt AJI-NO-MOTO, Hạt nêm Aji-ngon Gà",
        "cooking_method":
            "Phi thơm 2 muỗng hành tỏi băm, cho thịt gà vào xào săn, trút ra dĩa. Thêm 2 muỗng dầu ăn vào chảo, cho tiếp đu đủ vào xào, nêm 1,5 muỗng hạt nêm Aji-ngon , cho 1/2 chén nước vào xào đến khi đu đủ chín, thêm bông hẹ, lá quế , thịt gà vào đảo đều cho bông hẹ chín rồi tắt bếp.",
        "calories": 225,
        "fat": 39,
        "fiber": 9,
        "sugar": 22,
        "protein": 21,
        "image_link":
            "https://monngonmoingay.com/wp-content/uploads/2018/05/du-du-xao-thit-ga-500-min.jpg",
        "nutrient_content": "225, 39, 9, 22, 21",
        "matching_count": 1,
      },
      {
        "id": 634,
        "dish_name": "Gà hon đậu phộng",
        "description":
            "Thịt gà thơm thơm kết hợp với đậu phộng rang bùi thì còn gì bằng nhỉ Cùng với Món Ngon Mỗi Ngày vào bếp làm món Thịt gà hon đậu phộng và thưởng thức món ăn lạ miệng cùng với gia đình vào ngày cuối tuần ngay thôi nào",
        "dish_type": "Món mặn",
        "serving_size": "4 người",
        "cooking_time": "15",
        "ingredients":
            "Thịt gà ta 1/2 con 500g, Đậu phộng rang 100g, Hành tỏi băm 1 muỗng, Ớt hiểm 3 quả, Ớt sừng 1 quả, Sả băm 3 muỗng, Sả cây 4 cây, RAU NÊM: hành lá, ngò gai, ĂN KÈM: cơm trắng, xôi trắng hoặc bánh mì, rau thơm, Gia vị: bột nghệ, đường, rượu trắng, nước mắm, mắm ruốc Huế, dầu điều, Bột ngọt AJI-NO-MOTO, Hạt nêm Aji-ngon Gà",
        "cooking_method":
            "Ướp gà: Thịt gà chặt miếng vừa ăn, ướp với 1/2 muỗng bột nghệ, 2 muỗng rượu trắng, 2 muỗng Hạt nêm Aji-ngon Gà, 1 muỗng bột ngọt AJI-NO-MOTO, 1/2 muỗng đường, 1/2 muỗng nước mắm, 1 muỗng hành tỏi băm, 3 muỗng sả băm, 3 quả ớt hiểm đập dập, để thấm 30. Hon gà: Cho gà vào nồi hoặc chảo, xào đến khi thịt gà săn kỹ, cho nước ruốc và sả cây, 2 muỗng dầu điều vào, đun sôi rồi giảm lửa rim cho thịt gà mềm thì cho phần đậu phộng rang giã nhuyễn vào, rim đến khi nước sánh lại vừa phải, rắc hành lá, ngò gai, ớt sừng vào, tắt lửa.",
        "calories": 486,
        "fat": 40,
        "fiber": 10,
        "sugar": 17,
        "protein": 5,
        "image_link":
            "https://monngonmoingay.com/wp-content/uploads/2019/04/ga-hon-dau-phong-rang-500.jpg",
        "nutrient_content": "486, 40, 10, 17, 5",
        "matching_count": 1,
      },
    ],
    "live_search": false,
  };

  // Danh sách message hiển thị
  final List<Map<String, dynamic>> _messages = [];

  void sendMessage() {
    final userText = _controller.text.trim();
    if (userText.isEmpty) return;

    setState(() {
      // Thêm message của user
      _messages.add({"answer": userText, "is_user": true});

      // Thêm message chatbot (luôn trả về data cố định)
      _messages.add({
        "answer": data["answer"],
        "similar_foods": data["similar_foods"],
        "is_user": false,
      });
    });

    _controller.clear();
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
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isUser ? Colors.orange.shade600 : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: isUser
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Text(
                    msg["answer"] ?? "",
                    style: TextStyle(
                      color: isUser ? Colors.white : Colors.black87,
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                  if (msg["similar_foods"] != null)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: (msg['similar_foods'] as List)
                            .map((dish) => buildFoodCard(dish))
                            .toList(),
                      ),
                    ),
                ],
              ),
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
                    child: Text(
                      "Tôi có thể giúp gì cho bạn?",
                      style: TextStyle(color: Colors.orange.shade500, fontSize: 22),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    physics: const BouncingScrollPhysics(),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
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
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: sendMessage,
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.orange.shade600,
                    child: const Icon(Icons.send, color: Colors.white),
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
