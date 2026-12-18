<#
.SYNOPSIS
PowerShell runner for standalone skill repository hr-annual-leave-accrual-payout.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/hr-annual-leave-accrual-payout'
)

$ErrorActionPreference = 'Stop'
$SkillId = '059'
$SkillSlug = 'hr-annual-leave-accrual-payout'
$RepoUrl = 'https://github.com/vbc-official/hr-annual-leave-accrual-payout.git'

$RequiredInputs = @(
    @{ Field = 'Ngày bắt đầu làm việc và ngày nghỉ việc'; Detail = 'Thời điểm tính thâm niên (bao gồm cả thời gian thử việc nếu sau đó tiếp tục làm việc).' },
    @{ Field = 'Loại công việc và độ tuổi'; Detail = 'Công việc bình thường (12 ngày), công việc nặng nhọc/độc hại hoặc người chưa thành niên/khuyết tật (14 ngày), đặc biệt nặng nhọc/độc hại (16 ngày).' },
    @{ Field = 'Số ngày phép đã sử dụng trong năm'; Detail = 'Thống kê ngày phép đã nghỉ thực tế và số ngày phép tồn năm cũ được chuyển sang (nếu quy chế cho phép).' },
    @{ Field = 'Tiền lương làm căn cứ thanh toán'; Detail = 'Tiền lương theo HĐLĐ của tháng trước liền kề tháng NLĐ thôi việc hoặc mất việc.' }
)
$Checklist = @(
    'Bảng theo dõi quỹ phép năm (Accrual & Balance) tự động cộng thâm niên.',
    'Bảng tính tiền thanh toán phép chưa nghỉ cho nhân sự thôi việc/mất việc.',
    'Quy định nội bộ rõ ràng về việc chuyển phép tồn sang quý I năm sau hoặc khuyến khích nghỉ hết phép.',
    'Xác nhận số ngày phép còn lại trong Phiếu quyết toán lương cuối cùng.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Quản lý ngày phép năm và tính tiền thanh toán phép chưa nghỉ'
            Category = 'Nhân sự, Lao động, Lương & BHXH 2026'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
