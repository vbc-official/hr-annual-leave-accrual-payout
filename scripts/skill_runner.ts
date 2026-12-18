import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
