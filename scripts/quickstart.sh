#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="059"
SKILL_SLUG="hr-annual-leave-accrual-payout"
REPO_URL="https://github.com/vbc-official/hr-annual-leave-accrual-payout.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Ngày bắt đầu làm việc và ngày nghỉ việc" "Thời điểm tính thâm niên (bao gồm cả thời gian thử việc nếu sau đó tiếp tục làm việc)."
  printf '  - %s: %s\n' "Loại công việc và độ tuổi" "Công việc bình thường (12 ngày), công việc nặng nhọc/độc hại hoặc người chưa thành niên/khuyết tật (14 ngày), đặc biệt nặng nhọc/độc hại (16 ngày)."
  printf '  - %s: %s\n' "Số ngày phép đã sử dụng trong năm" "Thống kê ngày phép đã nghỉ thực tế và số ngày phép tồn năm cũ được chuyển sang (nếu quy chế cho phép)."
  printf '  - %s: %s\n' "Tiền lương làm căn cứ thanh toán" "Tiền lương theo HĐLĐ của tháng trước liền kề tháng NLĐ thôi việc hoặc mất việc."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Bảng theo dõi quỹ phép năm (Accrual & Balance) tự động cộng thâm niên."
  printf '%s\n' "2. [ ] Bảng tính tiền thanh toán phép chưa nghỉ cho nhân sự thôi việc/mất việc."
  printf '%s\n' "3. [ ] Quy định nội bộ rõ ràng về việc chuyển phép tồn sang quý I năm sau hoặc khuyến khích nghỉ hết phép."
  printf '%s\n' "4. [ ] Xác nhận số ngày phép còn lại trong Phiếu quyết toán lương cuối cùng."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Xác định số ngày phép tiêu chuẩn và phép thâm niên"
  printf '   - %s\n' "Xác định mức phép gốc: 12 ngày (bình thường), 14 ngày hoặc 16 ngày (nặng nhọc, độc hại, nguy hiểm)."
  printf '   - %s\n' "Cộng thêm phép thâm niên: cứ đủ 05 năm làm việc cho một NSDLĐ thì số ngày nghỉ hằng năm tăng thêm tương ứng 01 ngày."
  printf '%s\n' "2. Tính số ngày phép được hưởng theo số tháng làm việc thực tế"
  printf '   - %s\n' "Kiểm tra các khoảng thời gian được tính là thời gian làm việc để tính phép năm (thử việc, nghỉ thai sản, nghỉ ốm dưới 02 tháng/năm, nghỉ TNLĐ dưới 06 tháng...)."
  printf '   - %s\n' "Áp dụng quy tắc làm tròn tháng: nếu tổng số ngày làm việc và ngày nghỉ hưởng nguyên lương trong tháng chiếm từ 50% số ngày làm việc bình thường trong tháng trở lên thì tháng đó được tính là 01 tháng làm việc để tính phép."
  printf '%s\n' "3. Tính số ngày phép chưa nghỉ (hoặc đã nghỉ lố)"
  printf '   - %s\n' "Tính Số ngày phép được hưởng đến thời điểm nghỉ = (Số ngày phép cả năm / 12) x Số tháng làm việc trong năm."
  printf '   - %s\n' "Lấy Số ngày phép được hưởng trừ đi Số ngày phép đã sử dụng; làm tròn theo quy tắc của Nghị định 145/2020/NĐ-CP (phần thập phân >= 0.5 làm tròn lên 1, < 0.5 làm tròn xuống hoặc theo quy chế có lợi hơn cho NLĐ)."
  printf '%s\n' "4. Tính tiền thanh toán phép năm chưa nghỉ khi thôi việc"
  printf '   - %s\n' "Xác nhận trường hợp thanh toán: Chỉ bắt buộc thanh toán bằng tiền khi NLĐ thôi việc, bị mất việc làm mà chưa nghỉ hằng năm hoặc chưa nghỉ hết số ngày nghỉ hằng năm."
  printf '   - %s\n' "Tính Tiền thanh toán = (Tiền lương theo HĐLĐ tháng liền kề / Số ngày làm việc bình thường của tháng liền kề) x Số ngày phép chưa nghỉ."
  printf '%s\n' "5. Xử lý thuế TNCN và cập nhật bảng quyết toán nghỉ việc"
  printf '   - %s\n' "Đưa khoản tiền thanh toán phép chưa nghỉ vào thu nhập chịu thuế TNCN của kỳ lương cuối cùng (không tính đóng BHXH trên khoản này)."
  printf '   - %s\n' "Ghi rõ phép còn dư vào Biên bản thanh lý/quyết toán lương nghỉ việc để NLĐ ký xác nhận."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Số ngày phép theo tháng = (Số ngày phép tiêu chuẩn năm + Phép thâm niên) / 12 x Số tháng làm việc đủ điều kiện."
  printf '  * %s\n' "Đơn giá 1 ngày phép thanh toán = Tiền lương theo HĐLĐ tháng trước liền kề / Số ngày làm việc bình thường trong tháng trước liền kề."
  printf '  * %s\n' "Lưu ý BLLĐ 2019: Người lao động đang làm việc bình thường mà cuối năm không nghỉ hết phép thì không bắt buộc trả tiền thay thế (trừ khi thôi việc/mất việc hoặc công ty có chính sách tự nguyện trả)."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
