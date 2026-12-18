#!/usr/bin/env python3
"""Python runner and input validator for hr-annual-leave-accrual-payout."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "059",
  "slug": "hr-annual-leave-accrual-payout",
  "title": "Quản lý ngày phép năm và tính tiền thanh toán phép chưa nghỉ",
  "description": "Theo dõi lũy kế ngày phép năm theo thâm niên, tính toán ngày phép khi làm việc chưa đủ năm và tính tiền thanh toán những ngày phép chưa nghỉ khi người lao động thôi việc hoặc mất việc.",
  "category": "Nhân sự, Lao động, Lương & BHXH 2026",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Ngày bắt đầu làm việc và ngày nghỉ việc",
      "detail": "Thời điểm tính thâm niên (bao gồm cả thời gian thử việc nếu sau đó tiếp tục làm việc)."
    },
    {
      "field": "Loại công việc và độ tuổi",
      "detail": "Công việc bình thường (12 ngày), công việc nặng nhọc/độc hại hoặc người chưa thành niên/khuyết tật (14 ngày), đặc biệt nặng nhọc/độc hại (16 ngày)."
    },
    {
      "field": "Số ngày phép đã sử dụng trong năm",
      "detail": "Thống kê ngày phép đã nghỉ thực tế và số ngày phép tồn năm cũ được chuyển sang (nếu quy chế cho phép)."
    },
    {
      "field": "Tiền lương làm căn cứ thanh toán",
      "detail": "Tiền lương theo HĐLĐ của tháng trước liền kề tháng NLĐ thôi việc hoặc mất việc."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Xác định số ngày phép tiêu chuẩn và phép thâm niên",
      "actions": [
        "Xác định mức phép gốc: 12 ngày (bình thường), 14 ngày hoặc 16 ngày (nặng nhọc, độc hại, nguy hiểm).",
        "Cộng thêm phép thâm niên: cứ đủ 05 năm làm việc cho một NSDLĐ thì số ngày nghỉ hằng năm tăng thêm tương ứng 01 ngày."
      ]
    },
    {
      "stepTitle": "Tính số ngày phép được hưởng theo số tháng làm việc thực tế",
      "actions": [
        "Kiểm tra các khoảng thời gian được tính là thời gian làm việc để tính phép năm (thử việc, nghỉ thai sản, nghỉ ốm dưới 02 tháng/năm, nghỉ TNLĐ dưới 06 tháng...).",
        "Áp dụng quy tắc làm tròn tháng: nếu tổng số ngày làm việc và ngày nghỉ hưởng nguyên lương trong tháng chiếm từ 50% số ngày làm việc bình thường trong tháng trở lên thì tháng đó được tính là 01 tháng làm việc để tính phép."
      ]
    },
    {
      "stepTitle": "Tính số ngày phép chưa nghỉ (hoặc đã nghỉ lố)",
      "actions": [
        "Tính Số ngày phép được hưởng đến thời điểm nghỉ = (Số ngày phép cả năm / 12) x Số tháng làm việc trong năm.",
        "Lấy Số ngày phép được hưởng trừ đi Số ngày phép đã sử dụng; làm tròn theo quy tắc của Nghị định 145/2020/NĐ-CP (phần thập phân >= 0.5 làm tròn lên 1, < 0.5 làm tròn xuống hoặc theo quy chế có lợi hơn cho NLĐ)."
      ]
    },
    {
      "stepTitle": "Tính tiền thanh toán phép năm chưa nghỉ khi thôi việc",
      "actions": [
        "Xác nhận trường hợp thanh toán: Chỉ bắt buộc thanh toán bằng tiền khi NLĐ thôi việc, bị mất việc làm mà chưa nghỉ hằng năm hoặc chưa nghỉ hết số ngày nghỉ hằng năm.",
        "Tính Tiền thanh toán = (Tiền lương theo HĐLĐ tháng liền kề / Số ngày làm việc bình thường của tháng liền kề) x Số ngày phép chưa nghỉ."
      ]
    },
    {
      "stepTitle": "Xử lý thuế TNCN và cập nhật bảng quyết toán nghỉ việc",
      "actions": [
        "Đưa khoản tiền thanh toán phép chưa nghỉ vào thu nhập chịu thuế TNCN của kỳ lương cuối cùng (không tính đóng BHXH trên khoản này).",
        "Ghi rõ phép còn dư vào Biên bản thanh lý/quyết toán lương nghỉ việc để NLĐ ký xác nhận."
      ]
    }
  ],
  "rules": [
    "Số ngày phép theo tháng = (Số ngày phép tiêu chuẩn năm + Phép thâm niên) / 12 x Số tháng làm việc đủ điều kiện.",
    "Đơn giá 1 ngày phép thanh toán = Tiền lương theo HĐLĐ tháng trước liền kề / Số ngày làm việc bình thường trong tháng trước liền kề.",
    "Lưu ý BLLĐ 2019: Người lao động đang làm việc bình thường mà cuối năm không nghỉ hết phép thì không bắt buộc trả tiền thay thế (trừ khi thôi việc/mất việc hoặc công ty có chính sách tự nguyện trả)."
  ],
  "pitfalls": [
    "Không tính thời gian thử việc hoặc thời gian nghỉ thai sản vào thời gian làm việc để tính phép năm.",
    "Áp dụng quy định cũ (trả tiền phép tồn cuối năm cho nhân viên đang làm việc) gây phát sinh chi phí không đúng luật hoặc nhầm lẫn chính sách.",
    "Trừ tiền vào lương tháng cuối khi NLĐ đã nghỉ vượt quá số ngày phép lũy kế nhưng chưa có thỏa thuận rõ ràng trong quy chế (cần tuân thủ quy định về khấu trừ lương)."
  ],
  "checklist": [
    "Bảng theo dõi quỹ phép năm (Accrual & Balance) tự động cộng thâm niên.",
    "Bảng tính tiền thanh toán phép chưa nghỉ cho nhân sự thôi việc/mất việc.",
    "Quy định nội bộ rõ ràng về việc chuyển phép tồn sang quý I năm sau hoặc khuyến khích nghỉ hết phép.",
    "Xác nhận số ngày phép còn lại trong Phiếu quyết toán lương cuối cùng."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
