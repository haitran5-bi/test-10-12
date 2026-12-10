## Mô tả thay đổi
<!-- Thay đổi gì và vì sao? Viết ngắn gọn 1–3 câu. -->


Closes #<!-- số Issue, ví dụ: Closes #12 -->

## Loại thay đổi
- [ ] `feat` – thêm báo cáo / chỉ số / query mới
- [ ] `fix` – sửa lỗi, sửa số liệu sai
- [ ] `refactor` – sắp xếp lại code, không đổi kết quả
- [ ] `docs` – tài liệu, data dictionary, định nghĩa KPI
- [ ] `chore` – cấu hình, việc lặt vặt

## Ảnh hưởng
<!-- Bảng / view / báo cáo / dashboard nào bị ảnh hưởng? Có đổi hoặc xóa cột không? -->
- Bảng / view:
- Báo cáo / dashboard:
- Có đổi tên hoặc xóa cột? <!-- Có / Không – nếu có, liệt kê và nêu dashboard nào cần cập nhật -->

## Đã kiểm tra thế nào
<!-- Chạy thử ở đâu, so sánh với nguồn nào, kết quả ra sao. Dán ảnh chụp hoặc số liệu đối chiếu nếu có. -->


## Checklist người mở PR
- [ ] Đã `git fetch` + `git rebase origin/main` ngay trước khi mở PR
- [ ] PR nhỏ, gọn (dưới ~400 dòng); chỉ chứa thay đổi của việc này
- [ ] Không commit dữ liệu (`.csv`, `.xlsx`), mật khẩu hay file `.env`
- [ ] Số liệu đã khớp với nguồn đã xác nhận
- [ ] Đã báo trước trong nhóm nếu sửa file dùng chung / file `.pbix`, `.xlsx`

## Checklist người review
- [ ] JOIN có làm nhân dòng không?
- [ ] Xử lý NULL, biên ngày (`<` hay `<=`), timezone đúng chưa?
- [ ] Số liệu có khớp nguồn đã xác nhận?
- [ ] Có quét toàn bảng lớn (thiếu filter partition / ngày) không?
- [ ] Đổi/xóa cột có làm vỡ dashboard không?
