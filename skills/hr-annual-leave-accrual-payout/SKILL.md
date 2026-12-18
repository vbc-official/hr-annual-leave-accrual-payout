---
name: hr-annual-leave-accrual-payout
description: >-
  Kích hoạt khi: Khi thiết lập công thức theo dõi quỹ phép năm trên hệ thống HRIS/Excel cho toàn công ty. Theo dõi lũy kế ngày phép năm theo thâm niên, tính toán ngày phép khi làm việc chưa đủ năm và tính tiền thanh toán những ngày phép chưa nghỉ khi người lao động thôi việc hoặc mất việc. Đầu ra: Bảng theo dõi quỹ phép năm (Accrual & Balance) tự động cộng thâm niên.
---

# Quản lý ngày phép năm và tính tiền thanh toán phép chưa nghỉ

> **Nhóm chuyên môn:** Nhân sự, Lao động, Lương & BHXH 2026 | **Repository:** `vbc-official/hr-annual-leave-accrual-payout`

## 1. Khi nào kích hoạt
- Khi thiết lập công thức theo dõi quỹ phép năm trên hệ thống HRIS/Excel cho toàn công ty.
- Khi người lao động nghỉ việc và cần tính tiền thanh toán số ngày phép năm chưa nghỉ hết.
- Khi tính phép năm tăng thêm theo thâm niên (cứ đủ 05 năm làm việc tăng thêm 01 ngày).

## 2. Căn cứ pháp lý & Chuẩn nghiệp vụ
- Bộ luật Lao động 2019 (Điều 113 về nghỉ hằng năm, thanh toán tiền phép khi thôi việc; Điều 114 về ngày nghỉ hằng năm tăng thêm theo thâm niên).
- Nghị định 145/2020/NĐ-CP (Điều 65, 66, 67 về thời gian được coi là thời gian làm việc để tính phép năm và cách tính tiền lương trả cho những ngày chưa nghỉ).
- Thông tư 111/2013/TT-BTC và các quy định về thuế TNCN, BHXH (xác định tiền thanh toán phép năm chưa nghỉ chịu thuế TNCN nhưng không tính đóng BHXH).

## 3. Dữ liệu đầu vào cần thu thập
| Thông tin cần có | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Ngày bắt đầu làm việc và ngày nghỉ việc** | Thời điểm tính thâm niên (bao gồm cả thời gian thử việc nếu sau đó tiếp tục làm việc). |
| **Loại công việc và độ tuổi** | Công việc bình thường (12 ngày), công việc nặng nhọc/độc hại hoặc người chưa thành niên/khuyết tật (14 ngày), đặc biệt nặng nhọc/độc hại (16 ngày). |
| **Số ngày phép đã sử dụng trong năm** | Thống kê ngày phép đã nghỉ thực tế và số ngày phép tồn năm cũ được chuyển sang (nếu quy chế cho phép). |
| **Tiền lương làm căn cứ thanh toán** | Tiền lương theo HĐLĐ của tháng trước liền kề tháng NLĐ thôi việc hoặc mất việc. |

## 4. Quy trình thực hiện từng bước
### Bước 1: Xác định số ngày phép tiêu chuẩn và phép thâm niên
  - Xác định mức phép gốc: 12 ngày (bình thường), 14 ngày hoặc 16 ngày (nặng nhọc, độc hại, nguy hiểm).
  - Cộng thêm phép thâm niên: cứ đủ 05 năm làm việc cho một NSDLĐ thì số ngày nghỉ hằng năm tăng thêm tương ứng 01 ngày.

### Bước 2: Tính số ngày phép được hưởng theo số tháng làm việc thực tế
  - Kiểm tra các khoảng thời gian được tính là thời gian làm việc để tính phép năm (thử việc, nghỉ thai sản, nghỉ ốm dưới 02 tháng/năm, nghỉ TNLĐ dưới 06 tháng...).
  - Áp dụng quy tắc làm tròn tháng: nếu tổng số ngày làm việc và ngày nghỉ hưởng nguyên lương trong tháng chiếm từ 50% số ngày làm việc bình thường trong tháng trở lên thì tháng đó được tính là 01 tháng làm việc để tính phép.

### Bước 3: Tính số ngày phép chưa nghỉ (hoặc đã nghỉ lố)
  - Tính Số ngày phép được hưởng đến thời điểm nghỉ = (Số ngày phép cả năm / 12) x Số tháng làm việc trong năm.
  - Lấy Số ngày phép được hưởng trừ đi Số ngày phép đã sử dụng; làm tròn theo quy tắc của Nghị định 145/2020/NĐ-CP (phần thập phân >= 0.5 làm tròn lên 1, < 0.5 làm tròn xuống hoặc theo quy chế có lợi hơn cho NLĐ).

### Bước 4: Tính tiền thanh toán phép năm chưa nghỉ khi thôi việc
  - Xác nhận trường hợp thanh toán: Chỉ bắt buộc thanh toán bằng tiền khi NLĐ thôi việc, bị mất việc làm mà chưa nghỉ hằng năm hoặc chưa nghỉ hết số ngày nghỉ hằng năm.
  - Tính Tiền thanh toán = (Tiền lương theo HĐLĐ tháng liền kề / Số ngày làm việc bình thường của tháng liền kề) x Số ngày phép chưa nghỉ.

### Bước 5: Xử lý thuế TNCN và cập nhật bảng quyết toán nghỉ việc
  - Đưa khoản tiền thanh toán phép chưa nghỉ vào thu nhập chịu thuế TNCN của kỳ lương cuối cùng (không tính đóng BHXH trên khoản này).
  - Ghi rõ phép còn dư vào Biên bản thanh lý/quyết toán lương nghỉ việc để NLĐ ký xác nhận.

## 5. Công thức & Quy tắc kiểm soát
- Số ngày phép theo tháng = (Số ngày phép tiêu chuẩn năm + Phép thâm niên) / 12 x Số tháng làm việc đủ điều kiện.
- Đơn giá 1 ngày phép thanh toán = Tiền lương theo HĐLĐ tháng trước liền kề / Số ngày làm việc bình thường trong tháng trước liền kề.
- Lưu ý BLLĐ 2019: Người lao động đang làm việc bình thường mà cuối năm không nghỉ hết phép thì không bắt buộc trả tiền thay thế (trừ khi thôi việc/mất việc hoặc công ty có chính sách tự nguyện trả).

## 6. Lỗi thường gặp & Checklist nghiệm thu
### Lỗi thực tế cần tránh
- [!] Không tính thời gian thử việc hoặc thời gian nghỉ thai sản vào thời gian làm việc để tính phép năm.
- [!] Áp dụng quy định cũ (trả tiền phép tồn cuối năm cho nhân viên đang làm việc) gây phát sinh chi phí không đúng luật hoặc nhầm lẫn chính sách.
- [!] Trừ tiền vào lương tháng cuối khi NLĐ đã nghỉ vượt quá số ngày phép lũy kế nhưng chưa có thỏa thuận rõ ràng trong quy chế (cần tuân thủ quy định về khấu trừ lương).

### Checklist đầu ra bắt buộc
- [ ] Bảng theo dõi quỹ phép năm (Accrual & Balance) tự động cộng thâm niên.
- [ ] Bảng tính tiền thanh toán phép chưa nghỉ cho nhân sự thôi việc/mất việc.
- [ ] Quy định nội bộ rõ ràng về việc chuyển phép tồn sang quý I năm sau hoặc khuyến khích nghỉ hết phép.
- [ ] Xác nhận số ngày phép còn lại trong Phiếu quyết toán lương cuối cùng.
