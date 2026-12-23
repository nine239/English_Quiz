# English_Quiz


## Làm sạch dữ liệu

- Chuẩn hóa Unicode và khoảng trắng; giữ dấu tiếng Việt.
- Loại từ thiếu ID, từ, nghĩa hoặc tham chiếu chủ đề không hợp lệ.
- Ví dụ là tùy chọn. Giữ chủ đề không có từ.
- Nội dung trùng được xác định bằng chủ đề, từ và nghĩa sau chuẩn hóa; giữ bản ghi hợp lệ đầu tiên. Hai từ khác nhau cùng nghĩa vẫn được giữ.
- Nếu nội dung khác nhưng ID trùng, giữ cả hai: bản ghi phía sau nhận ID dạng `wNNN` nhỏ nhất chưa nằm trong nguồn hoặc các ID đã cấp thêm. Kiểm tra nội dung trùng trước khi cấp ID.
- Việc sửa ID được ghi nhận trong báo cáo `issues`; không chỉnh file JSON nguồn.
- Fixture hiện tại có 35 từ hợp lệ: School 13, Food 10, Travel 10, Weather 2, Sports 0. `subject` giữ `w003`; `pencil` nhận `w039`.
- Cùng dữ liệu và thứ tự cho cùng ID. Khi nguồn thay đổi, ID tự cấp có thể đổi; cần xét việc đối chiếu tiến độ khi bổ sung lưu trữ.
