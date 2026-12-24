# English Quiz

Ứng dụng học từ vựng Anh–Việt cho bài tập tuyển dụng iOS Intern của DevWorld. Ứng dụng tải bộ dữ liệu được cung cấp, làm sạch các bản ghi lỗi, tạo quiz theo chủ đề, lên lịch ôn bằng năm hộp và lưu nội dung cùng tiến độ để sử dụng khi không có mạng.

## Yêu cầu môi trường

- Xcode 16.4, build 16F6: phiên bản sử dụng trong quá trình phát triển.
- iOS 17.0 trở lên. Cả target ứng dụng và target unit test đều đặt phiên bản iOS tối thiểu là 17.0.
- Swift; project được cấu hình ở chế độ ngôn ngữ Swift 5.
- Đã cài một phiên bản iOS Simulator tương thích.
- Sử dụng SwiftUI, Observation, Foundation, `URLSession`, `Codable` và XCTest.
- Không cần thư viện bên thứ ba, API key, backend riêng hoặc file cấu hình bổ sung.

## Cách chạy ứng dụng và test

### Chạy ứng dụng

1. Clone repository và mở `English_Quiz.xcodeproj` tại thư mục gốc.
2. Chọn scheme **English_Quiz** và một iPhone Simulator đã cài trên máy.
3. Nhấn **Command-R**.
4. Giữ kết nối mạng cho lần tải từ vựng thành công đầu tiên. Các lần mở sau có thể sử dụng dữ liệu đã lưu khi không có mạng.

Nếu chạy trên iPhone thật, chọn tài khoản development team của bạn trong Signing & Capabilities. Chạy trên Simulator không cần cấu hình provisioning cho thiết bị thật.

Giao diện sử dụng tiếng Việt và hiện được thiết kế ở chế độ sáng.

### Chạy unit test

Trong Xcode, chọn scheme **English_Quiz** và một Simulator, sau đó nhấn **Command-U**. Mở Test Navigator bằng **Command-6** để xem kết quả.

Hoặc chạy lệnh sau trong Terminal tại thư mục gốc repository:

```bash
xcodebuild \
  -project English_Quiz.xcodeproj \
  -scheme English_Quiz \
  -destination 'platform=iOS Simulator,name=iPhone 11 Pro Max' \
  -parallel-testing-enabled NO \
  test
```

Thay tên Simulator bằng thiết bị đã cài trên máy. Có thể xem các thiết bị đích khả dụng bằng:

```bash
xcodebuild -project English_Quiz.xcodeproj -scheme English_Quiz -showdestinations
```

Lệnh ví dụ tắt chạy test song song vì quá trình tạo bản sao Simulator từng gây lỗi khởi chạy trong lúc phát triển. Nếu test runner không khởi động được, hãy mở Simulator đã chọn, chạy ứng dụng một lần rồi thử lại.

Test sử dụng file JSON mẫu trên máy, thư mục lưu trữ tạm, ngày cố định, phản hồi mạng giả và bộ sinh số ngẫu nhiên có seed. Test không cần gọi endpoint thật và không phụ thuộc ngày chạy thực tế. File `English_QuizTests/Fixtures/words.json` chỉ phục vụ test; ứng dụng vẫn tải dữ liệu từ URL của đề khi chạy.

## Chức năng và cách sử dụng

- **Chủ đề:** hiển thị số từ dùng được và số từ đã học; xử lý trạng thái đang tải, rỗng, lỗi, thử lại và kéo để cập nhật.
- **Quiz:** tối đa 10 từ đủ điều kiện trong một chủ đề, mỗi câu có bốn nghĩa khác nhau, phản hồi sau khi lưu câu trả lời, điểm cuối phiên và danh sách từ sai.
- **Tiến độ:** năm hộp ôn tập, ngày đến hạn theo ngày lịch và lưu sau từng câu trả lời.
- **Offline:** nội dung đã cache và tiến độ vẫn còn sau khi đóng rồi mở lại ứng dụng.
- **Lịch ôn:** mở **Lịch ôn của bạn** từ màn hình chủ đề hoặc **Xem lịch ôn** từ màn hình kết quả. Xem từ đến hạn, sắp đến hạn và lọc từ có lần trả lời gần nhất là sai.

Từ vừa trả lời thường không xuất hiện trong quiz mới cho đến ngày hẹn tiếp theo. Từ không bị xóa: người dùng vẫn có thể tìm và xem lại trong lịch ôn.

## Cấu trúc code

```text
English_Quiz.xcodeproj/      Project Xcode và các target
English_Quiz/
  App/                      Điểm khởi chạy và khởi tạo các thành phần
  Models/                   Model từ vựng, tiến độ, ngày lịch, quiz và lịch ôn
  Services/                 Tải mạng, repository, làm sạch, tạo câu hỏi,
                            chọn từ cho quiz và tính lịch ôn
  Storage/                  Đọc/ghi JSON, cache nội dung và lưu tiến độ
  ViewModels/               Trạng thái màn hình và xử lý thao tác người dùng
  Views/
    Topics/                 Màn hình danh sách chủ đề
    Quiz/                   Câu hỏi, phản hồi đáp án và điều hướng
    Result/                 Điểm và danh sách từ trả lời sai
    Review/                 Lịch ôn và bộ lọc từ sai
English_QuizTests/           Các test XCTest và file JSON mẫu gốc
```

Ứng dụng dùng MVVM ở quy mô nhỏ. View hiển thị trạng thái và chuyển thao tác sang ViewModel. Các ViewModel dùng `@Observable`, cập nhật trên main actor và điều phối service cùng lưu trữ. Quy tắc nghiệp vụ được viết bằng Swift độc lập với SwiftUI. Các thành phần được truyền qua hàm khởi tạo; protocol `VocabularyFetching` cho phép thay mạng thật bằng phản hồi giả khi test.

`ContentView.swift` là màn hình mẫu ban đầu không còn được sử dụng. Ứng dụng khởi chạy qua `AppRootView` và `TopicListView`.

## Các vấn đề dữ liệu và cách xử lý

Dữ liệu nguồn: [words.json của DevWorld](https://devworldvn.com/assets/data/intern-assignment/words.json). File mẫu trong repository có 5 chủ đề và 40 bản ghi từ vựng. Ứng dụng sửa dữ liệu trong bộ nhớ, không chỉnh file JSON nguồn.

| Bản ghi hoặc trường hợp | Vấn đề | Cách xử lý |
| --- | --- | --- |
| `w034`, `"  Homework "` | Trùng chủ đề, từ và nghĩa với `w001` sau chuẩn hóa | Giữ bản ghi nội dung hợp lệ đầu tiên, loại bản ghi trùng. |
| `w035`, `fridge` | `meaning` là `null` | Loại vì không có nghĩa để tạo câu hỏi. |
| `w036` | Từ tiếng Anh rỗng | Loại. |
| `w037`, `elephant` | Tham chiếu `animals`, không có trong danh sách chủ đề | Loại, không tự tạo thêm chủ đề. |
| `w038`, `journey` | Nghĩa chỉ có khoảng trắng | Loại sau khi chuẩn hóa. |
| `pencil`, ID `w003` | Trùng ID với `subject` nhưng khác nội dung | Giữ cả hai. `subject` giữ `w003`; `pencil` nhận ID mới `w039`. |
| `w040`, `hotel` | Thiếu câu ví dụ | Giữ vì ví dụ là trường tùy chọn. |
| `luggage` và `baggage` | Hai từ khác nhau cùng nghĩa “hành lý” | Giữ cả hai từ; không dùng nghĩa lặp này làm hai lựa chọn đáp án khác nhau. |
| Chủ đề `Sports` | Không có từ | Giữ chủ đề và hiển thị trạng thái chưa có từ để học. |

### Chuẩn hóa và kiểm tra

- Chuẩn hóa cách biểu diễn Unicode, bỏ khoảng trắng đầu/cuối và gộp khoảng trắng bên trong.
- Khóa so sánh không phân biệt hoa/thường, sử dụng locale cố định và giữ dấu tiếng Việt.
- ID vẫn phân biệt hoa/thường sau chuẩn hóa khoảng trắng.
- Chủ đề phải có ID và tên không rỗng; nếu trùng ID, giữ chủ đề hợp lệ đầu tiên.
- Từ phải có ID, từ tiếng Anh, nghĩa không rỗng và tham chiếu một chủ đề hợp lệ.
- Ví dụ rỗng được chuyển thành `nil`.

`LossyDecodableArray` bỏ qua bản ghi không decode được và ghi nhận lỗi cùng vị trí gốc. Một trường chuỗi chứa số hoặc object khiến bản ghi đó bị bỏ qua; trường tùy chọn thiếu hoặc `null` được đọc trước rồi kiểm tra ở bước làm sạch. JSON sai cú pháp hoặc thiếu/sai kiểu mảng cấp cao khiến toàn bộ lần tải bị từ chối.

### Xử lý trùng

Trùng nội dung được xác định bằng `(topicID, từ tiếng Anh đã chuẩn hóa, nghĩa đã chuẩn hóa)`. Kiểm tra nội dung trùng trước khi cấp ID thay thế.

Nếu khác nội dung nhưng ID đã được chấp nhận trước đó, bản ghi phía sau nhận ID dạng `wNNN` nhỏ nhất còn trống. Bộ cấp ID giữ chỗ cho các ID không rỗng trong mọi bản ghi từ đã decode thành công, kể cả bản ghi phía sau. Báo cáo làm sạch ghi lại cả lý do loại và thông tin sửa ID.

Sau làm sạch, file mẫu còn **35 từ dùng được**:

| Chủ đề | Số từ |
| --- | ---: |
| School | 13 |
| Food | 10 |
| Travel | 10 |
| Weather | 2 |
| Sports | 0 |

Vị trí gốc của bản ghi được giữ lại để việc loại dữ liệu lỗi không làm sai thứ tự chọn từ theo file.

## Các quyết định triển khai chính

### Tạo câu hỏi và chọn từ cho quiz

Mỗi câu có ba nghĩa sai khác nhau. Ưu tiên lấy nghĩa sai cùng chủ đề; chủ đề khác chỉ bổ sung phần còn thiếu. Khóa so sánh giúp loại nghĩa trùng và nghĩa đúng. Những bản ghi có cùng từ tiếng Anh sau chuẩn hóa với từ đang hỏi không được dùng làm đáp án sai vì có thể là một nghĩa đúng khác của từ đó.

Nếu không đủ ba nghĩa sai khác nhau, ứng dụng không tạo câu hỏi. Số từ dùng được trên giao diện và phần chọn quiz đều xét điều kiện này. ID lựa chọn được gán trước khi trộn để vẫn xác định đúng đáp án sau khi đổi vị trí. Nguồn ngẫu nhiên được truyền từ ngoài vào để test có thể lặp lại.

Thứ tự chọn từ trong một chủ đề:

1. Từ đến hạn trước, ngày đến hạn sớm nhất trước; tính cả từ đến hạn hôm nay.
2. Cùng ngày đến hạn thì theo thứ tự gốc trong file.
3. Sau đó đến từ chưa từng trả lời, theo thứ tự file.
4. Lấy tối đa 10 từ; không lấy từ chưa đến hạn để bù cho đủ 10.

Khi chỉ còn từ có hạn trong tương lai, thẻ chủ đề hiển thị ngày ôn tiếp theo. Danh sách câu hỏi được giữ cố định trong mỗi phiên quiz.

### Hộp ôn tập và ngày lịch

Từ mới bắt đầu ở hộp 1, chưa có ngày đến hạn. Trả lời đúng tăng một hộp, tối đa 5; trả lời sai về hộp 1.

| Hộp sau khi trả lời | Ngày ôn tiếp theo |
| --- | --- |
| 1 | Ngày trả lời + 1 ngày |
| 2 | Ngày trả lời + 2 ngày |
| 3 | Ngày trả lời + 4 ngày |
| 4 | Ngày trả lời + 7 ngày |
| 5 | Ngày trả lời + 14 ngày |

Khoảng cách được tính theo **hộp mới**. Từ mới trả lời đúng lần đầu lên hộp 2 và được hẹn sau 2 ngày. Từ quá hạn được tính lịch mới từ ngày thực sự trả lời, không cộng vào hạn cũ. Chỉ từ đang ở hộp 4 hoặc 5 được tính là đã học.

`LocalDate` lưu năm/tháng/ngày hợp lệ theo lịch Gregorian. Ngày trả lời được lấy theo múi giờ hiện tại của thiết bị. Phép cộng ngày dùng lịch UTC cố định làm môi trường tính toán cho giá trị ngày, tránh cộng cứng 24 giờ và tránh ảnh hưởng chuyển giờ mùa hè.

Khi đổi múi giờ, ngày hẹn đã lưu giữ nguyên; “hôm nay” được xác định theo múi giờ hiện tại của thiết bị. Ứng dụng cập nhật khi tải dữ liệu và khi trở lại foreground, chưa có bộ hẹn giờ nền tự cập nhật vào nửa đêm.

### Cache và lưu tiến độ

`VocabularyRepository` tải bằng `URLSession` và decode bằng `Codable`. ViewModel chủ đề hiển thị cache hợp lệ trước rồi thử tải mới. Khi mạng hoặc decode thất bại, ứng dụng dùng cache hợp lệ. Nguồn có bản ghi từ nhưng không còn từ nào sau làm sạch bị từ chối để không thay thế cache tốt; nguồn thực sự có mảng từ rỗng vẫn được xử lý thành trạng thái rỗng.

Dữ liệu được lưu trong sandbox ứng dụng tại `Application Support/English_Quiz/`:

- `catalog.json`: chủ đề và từ đã làm sạch.
- `progress.json`: danh tính từ và tiến độ học.

Hai file đều có phiên bản định dạng. Thao tác ghi dùng `.atomic`; cache và tiến độ được quản lý bằng actor. Chưa có lần tải thành công và chưa có cache hợp lệ thì hiển thị lỗi cùng nút thử lại. Ghi tiến độ thất bại thì báo lỗi, không thông báo đã lưu. File tiến độ hỏng không bị âm thầm xóa hoặc ghi đè.

Tiến độ được đối chiếu theo `(topicID, từ tiếng Anh đã chuẩn hóa, nghĩa đã chuẩn hóa)` và gắn lại với ID hiện tại khi đọc. Vì vậy, chỉ thay đổi ID tự cấp không làm mất hoặc gán nhầm tiến độ. Khi chủ đề hoặc nội dung định danh thay đổi, từ được xem là nội dung mới và bắt đầu tiến độ mới. Không có tài khoản đám mây hoặc lưu tiến độ trên server.

Sau khi chọn đáp án, các lựa chọn được khóa. Hộp và ngày ôn mới được tính một lần, giữ ở trạng thái chờ cho đến khi lưu thành công. Thử lưu lại sử dụng đúng giá trị đang chờ, không tăng hộp thêm lần nữa. Các câu đã lưu vẫn được giữ nếu đóng ứng dụng giữa phiên quiz.

### Cải tiến tùy chọn: màn hình lịch ôn

Màn hình lịch ôn giúp người học tìm lại từ đã trả lời ngay cả khi chưa đến hạn xuất hiện trong quiz. Màn hình chia nhóm quá hạn/đến hạn hôm nay và nhóm sắp đến hạn theo ngày, có bộ lọc từ trả lời sai và hoạt động offline từ dữ liệu trên máy.

Bộ lọc nhận diện từ đã trả lời đang ở hộp 1, tức lần trả lời gần nhất là sai theo quy tắc của ứng dụng. Đây không phải lịch sử toàn bộ những lần từng sai. Sau khi trả lời đúng, từ rời bộ lọc nhưng vẫn có trong lịch ôn. Xem lại từ không thay đổi hộp và không bỏ qua quy tắc ngày đến hạn của quiz.

### Lý do chọn công nghệ

SwiftUI và Observation phù hợp để quản lý trạng thái giao diện trên iOS 17. Model giá trị và service Swift độc lập giúp test nghiệp vụ dễ hơn. Với bộ dữ liệu nhỏ, file JSON có phiên bản định dạng đáp ứng việc lưu trữ mà không cần cơ sở dữ liệu hoặc thư viện ngoài. Truyền thành phần qua hàm khởi tạo và dùng protocol mạng giúp thay thế dữ liệu khi test mà không cần framework dependency injection.

## Kiểm thử và kết quả xác minh

Các test kiểm tra decode chịu lỗi, làm sạch và sửa ID, Unicode/khoảng trắng, điều kiện tạo câu hỏi và nghĩa sai, bốn lựa chọn khác nhau, ngày lịch và múi giờ, chuyển hộp, thứ tự quiz, cache dự phòng, lưu tiến độ và đối chiếu danh tính từ, chống ghi nhận đáp án hai lần, thử lưu lại, lọc và cập nhật lịch ôn.

Các kiểm tra phát triển gần nhất:

- Ứng dụng iOS và target test đã build thành công bằng `xcodebuild build-for-testing`.
- 90 test XCTest cho nghiệp vụ và ViewModel đã pass trong một Swift Package tạm trên macOS. Bộ chạy này sao chép source/test và điều chỉnh cách tìm tài nguyên trong test bundle; không nằm trong repository.
- Các kết quả trên không thay thế việc chạy toàn bộ test trên iOS Simulator, kiểm tra giao diện hoặc xác minh bản clone sạch. Cần chạy Command-U trong project Xcode và hoàn thành kiểm tra thủ công trước khi nộp.

Các tình huống nên kiểm tra thủ công:

- Mở lần đầu khi có mạng: 5 chủ đề và 35 từ dùng được.
- Quiz Weather: 2 câu, mỗi câu 4 lựa chọn khác nhau, điểm và danh sách từ sai chính xác.
- Đóng/mở sau khi lưu một câu: tiến độ còn và từ chưa được chọn lại trước hạn.
- Sau lần tải thành công, ngắt mạng, đóng/mở, làm quiz và mở lại để kiểm tra tiến độ offline.
- Cài mới, chưa có cache và không có mạng: có lỗi và thử lại; bật mạng rồi thử lại thành công.
- Lịch ôn: tìm từ vừa trả lời sai, kiểm tra ngày hẹn, mở lại ứng dụng và vẫn tìm được.
- Kiểm tra cuộn, nội dung dài, cỡ chữ lớn và điều hướng trên Simulator màn hình nhỏ.

## Những gì còn thiếu và giới hạn

- Chưa điền tổng số giờ thực tế và link video demo bên dưới.
- Cần xác nhận lần chạy test iOS Simulator cuối cùng, bản clone sạch và khả năng truy cập repository/video trước khi nộp.
- Không khôi phục nguyên phiên quiz đang làm dở. Câu đã lưu vẫn còn tiến độ; phiên mới chọn từ theo tiến độ hiện tại.
- Chỉ hỗ trợ định dạng lưu phiên bản 1. Chưa có chức năng chuyển đổi định dạng hoặc khôi phục/reset trong ứng dụng khi file tiến độ hỏng hay không tương thích; ứng dụng báo lỗi.
- Chưa có bộ test giao diện tự động. Ứng dụng cố định giao diện sáng, chưa có giao diện tối riêng.
- Có cập nhật khi trở lại foreground; chưa có thông báo nhắc học, cập nhật lịch ôn chạy nền hoặc đồng bộ đám mây.
- Kiểm tra dữ liệu dựa trên cấu trúc và chuỗi, không phân tích ngữ nghĩa. Chưa phát hiện được mọi cặp bản dịch mà con người có thể coi là tương đương.

## Thời gian thực hiện

**CẦN ĐIỀN — tổng số giờ thực tế ước tính:** ______ giờ.

Tính cả viết code, học/tìm hiểu, kiểm thử/sửa lỗi, giao diện, tài liệu và chuẩn bị demo. Đây là thời gian chủ động làm bài, không phải số ngày lịch kể từ commit đầu tiên.

## Video demo

**CẦN ĐIỀN — link video 2–3 phút có thể truy cập công khai:**

```text
DIEN_LINK_VIDEO_DEMO_TAI_DAY
```

Nội dung gợi ý: danh sách chủ đề; một quiz Weather có câu đúng và câu sai; điểm và lịch ôn; ngắt mạng, mở lại ứng dụng và cho thấy nội dung cache cùng tiến độ đã lưu. Kiểm tra quyền truy cập video bằng cửa sổ trình duyệt riêng tư trước khi nộp.

## Công cụ AI và nguồn tham khảo

**OpenAI ChatGPT / Codex** được sử dụng để phân tích yêu cầu, gợi ý kiến trúc, giải thích Swift và XCTest, tạo/chỉnh sửa code, hỗ trợ sửa lỗi, triển khai giao diện, bổ sung lịch ôn và soạn README. Một số thay đổi được Codex áp dụng trực tiếp vào project. Hỗ trợ AI bao gồm cả phần triển khai và test, không chỉ gợi ý hoàn thành câu lệnh hoặc sửa văn bản.

Nguồn tham khảo trong quá trình phát triển:

- [Đề bài DevWorld](https://devworldvn.com/careers-assignment)
- [Dữ liệu gốc của bài tập](https://devworldvn.com/assets/data/intern-assignment/words.json)
- [Apple: kiểm thử trong Xcode](https://developer.apple.com/documentation/xcode/testing)
- [Apple: XCTest](https://developer.apple.com/documentation/xctest)

File dữ liệu test được lấy từ endpoint của đề bài. Ứng dụng không sử dụng thư viện bên thứ ba khi chạy.

## Trước khi nộp

- [ ] Điền số giờ thực tế.
- [ ] Thêm link video demo.
- [ ] Clone repository vào thư mục mới, chạy ứng dụng và test.
- [ ] Ghi chính xác các lỗi hoặc yêu cầu còn thiếu nếu có.
- [ ] Mở repository công khai và video bằng cửa sổ riêng tư để kiểm tra quyền truy cập.
