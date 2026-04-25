
$htmlDir = 'H:\Jeevika Accounting\html'

$sectionPages = @{
  'nav-transactions' = @('member-bill.html','member-receipt.html','cheque-adjustment.html','debit-note.html','credit-note.html','receipt-voucher.html','payment-voucher.html','journal-voucher.html','contra-voucher.html','member-journal.html','bank-reconciliation.html','member-billing.html')
  'nav-reports'      = @('member-register.html','outstanding-list.html','member-ledger.html','receipt-register.html','payment-register.html','bank-book.html','cash-book.html','account-ledger.html','monthly-report.html','trial-balance.html','income-expenditure.html','balance-sheet.html','gst-returns.html','interest-calc.html','reports.html')
  'nav-billing-util' = @('bulk-bill-print.html','bill-modification.html','bill-cancellation.html','multi-receipt.html','billing-utilities.html')
}

foreach ($groupId in $sectionPages.Keys) {
  foreach ($fileName in $sectionPages[$groupId]) {
    $path = Join-Path $htmlDir $fileName
    if (-not (Test-Path $path)) { Write-Host "SKIP (not found): $fileName"; continue }

    $content = Get-Content $path -Raw -Encoding UTF8

    # 1. Add 'active' class to the correct nav-group (idempotent)
    $content = $content -replace "class=""nav-group"" id=""$groupId""", "class=""nav-group active"" id=""$groupId"""

    # 2. Set aria-expanded=true on the toggle inside this group
    $content = [regex]::Replace(
      $content,
      "(?s)(id=""$groupId"".*?aria-expanded="")false("")",
      '${1}true${2}'
    )

    # 3. Add style=display:block to the nav-dropdown inside that group (only first match after groupId)
    $content = [regex]::Replace(
      $content,
      "(?s)(id=""$groupId"".*?<div class=""nav-dropdown"")(?! style)",
      '$1 style="display:block;"'
    )

    # 4. Add per-page style block if not already present
    $cssRule = "#$groupId .nav-dropdown { display: block !important; }"
    if ($content -notmatch [regex]::Escape($cssRule)) {
      $styleBlock = "`n<style>`n  /* Nav: keep $groupId open */`n  $cssRule`n  #$groupId .nav-arrow { transform: rotate(90deg); }`n</style>"
      $content = $content -replace '(</head>)', "$styleBlock`n`$1"
    }

    [System.IO.File]::WriteAllText($path, $content, [System.Text.Encoding]::UTF8)
    Write-Host "FIXED: $fileName ($groupId)"
  }
}
Write-Host "`nALL DONE"
