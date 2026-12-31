param(
    [string]$BundleBin = '',
    [string]$OutDir = ''
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$repoRoot = Split-Path -Parent $PSScriptRoot
$workspace = Split-Path -Parent $repoRoot
$binDir = Join-Path $repoRoot 'bin\Release'
$assemblyName = 'QuickLook.Plugin.PagViewer'
if ($BundleBin) {
    $binDir = (Resolve-Path -LiteralPath $BundleBin).Path
    $assemblyName = 'QuickLook.Plugin.MotionViewer'
}
if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = Join-Path $workspace ("scratch\layer-inspector\pag-" + [DateTime]::Now.ToString('yyyyMMdd-HHmmss'))
}
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
$OutDir = (Resolve-Path -LiteralPath $OutDir).Path
Write-Host "PAG inspector test bin: $binDir"
Write-Host "PAG inspector test out: $OutDir"

$script:passCount = 0
function Assert-True([bool]$Condition, [string]$Label) {
    if (-not $Condition) { throw "ASSERT FAILED: $Label" }
    $script:passCount++; Write-Host "PASS $Label"
}
function Assert-Equal($Actual, $Expected, [string]$Label) {
    if ("$Actual" -ne "$Expected") { throw "ASSERT FAILED: $Label (expected '$Expected', got '$Actual')" }
    $script:passCount++; Write-Host "PASS $Label"
}
foreach ($dll in 'QuickLook.Common', 'Microsoft.Web.WebView2.Core', 'Microsoft.Web.WebView2.Wpf', $assemblyName) {
    [Reflection.Assembly]::LoadFrom((Join-Path $binDir "$dll.dll")) | Out-Null
}
$samplePath = Join-Path $repoRoot 'Samples\AudioMarker.pag'
$script:wv = $null; $script:win = $null; $script:plugin = $null
function Wait-Motion([scriptblock]$Condition, [int]$TimeoutSec = 20) {
    $timer = [Diagnostics.Stopwatch]::StartNew()
    while (-not (& $Condition)) {
        if ($timer.Elapsed.TotalSeconds -gt $TimeoutSec) { throw "Timeout waiting for condition" }
        [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 25
    }
}
function Invoke-Js([string]$Js) {
    $pending = $script:wv.CoreWebView2.ExecuteScriptAsync($Js)
    Wait-Motion { $pending.IsCompleted }
    return $pending.Result
}
function JsBool([string]$Expr) { return ((Invoke-Js $Expr) -eq 'true') }
function JsVal([string]$Expr) {
    $raw = Invoke-Js $Expr
    if ($raw -eq 'null' -or $raw -eq 'undefined') { return $null }
    return ($raw | ConvertFrom-Json)
}
function Save-Shot([string]$Name) {
    $path = Join-Path $OutDir $Name
    $fs = [IO.File]::Open($path, [IO.FileMode]::Create, [IO.FileAccess]::Write, [IO.FileShare]::ReadWrite)
    try {
        $task = $script:wv.CoreWebView2.CapturePreviewAsync([Microsoft.Web.WebView2.Core.CoreWebView2CapturePreviewImageFormat]::Png, $fs)
        Wait-Motion { $task.IsCompleted } 15
        if ($task.IsFaulted) { throw "Capture failed: $Name" }
    } finally { $fs.Dispose() }
    Write-Host "SHOT $path"
}
function Open-Panel([string]$Path = $samplePath) {
    $script:plugin = New-Object "$assemblyName.Plugin"
    if ($script:plugin.PSObject.Methods['Init']) { $script:plugin.Init() }
    $ctx = New-Object QuickLook.Common.Plugin.ContextObject
    if (-not $script:plugin.CanHandle($Path)) { throw "CanHandle false" }
    $script:plugin.Prepare($Path, $ctx)
    $script:plugin.View($Path, $ctx)
    $panel = $ctx.ViewerContent
    $script:wv = $panel.FindName('WebView')
    $script:win = New-Object System.Windows.Window
    $script:win.Width = 1000; $script:win.Height = 700
    $script:win.ShowInTaskbar = $false; $script:win.Left = -3000; $script:win.Top = -100; $script:win.ShowActivated = $false
    $script:win.Content = $panel; $script:win.Show()
    Wait-Motion { $script:wv.CoreWebView2 -and (Invoke-Js "!!window.__pagInspector && typeof window.__pagDebug === 'function' && document.querySelectorAll('.p-row[data-row-id]').length > 0 && document.getElementById('status').style.display === 'none'") -eq 'true' } 30
}
function Close-Panel {
    if ($script:win) { try { $script:win.Close() } catch {}; $script:win = $null }
    if ($script:plugin) { try { $script:plugin.Cleanup() } catch {}; $script:plugin = $null }
    $script:wv = $null
}
$origTemp = $env:TEMP; $origTmp = $env:TMP
$tempSettings = Join-Path ([IO.Path]::GetTempPath()) ("mi-pag-" + [Guid]::NewGuid().ToString('N').Substring(0, 8))
$env:MOTIONVIEWER_SETTINGS_ROOT = $tempSettings
New-Item -ItemType Directory -Path $tempSettings -Force | Out-Null
$exitCode = 0
try {
    [Threading.Thread]::CurrentThread.CurrentUICulture = [Globalization.CultureInfo]::GetCultureInfo('zh-CN')
    [Threading.Thread]::CurrentThread.CurrentCulture = [Globalization.CultureInfo]::GetCultureInfo('zh-CN')
    Open-Panel
    $init = JsVal "({ rows: document.querySelectorAll('.p-row[data-row-id]').length, stats: window.__pagInspector.stats(), dbg: window.__pagDebug() })"
    Assert-Equal $init.rows 3 'pag: 3 structure rows built (AudioMarker sample)'
    Assert-Equal $init.stats.loads 0 'pag: thumbnails lazy while panel closed'
    Assert-True ($init.dbg.hasSetVisible -and $init.dbg.hasGetLayersUnderPoint) 'pag: runtime layer APIs available'

    Invoke-Js "document.getElementById('btnStruct').click(); 'ok'" | Out-Null
    Wait-Motion { (JsBool "document.getElementById('structPanel').classList.contains('show')") } 5
    Wait-Motion { (JsBool "window.__pagInspector.stats().ready >= 1 && window.__pagInspector.stats().pending === 0 && window.__pagInspector.stats().running === 0") } 18
    $openStats = JsVal "window.__pagInspector.stats()"
    Assert-True ($openStats.ready -ge 1) 'pag: visible layer previews loaded after panel opens'
    Assert-True ($openStats.loads -gt 0) 'pag: resource loads recorded'

    # Pause, pick a layer whose current-frame overlay is visible.
    Invoke-Js "if (document.getElementById('btnPlayPause').getAttribute('data-playing') !== 'false') document.getElementById('btnPlayPause').click(); 'ok'" | Out-Null
    Start-Sleep -Milliseconds 150; [Windows.Forms.Application]::DoEvents()
    $pick = JsVal @'
(() => {
  window.__pagInspector.clearSelection();
  const rows = Array.from(document.querySelectorAll('.p-row[data-row-id]'));
  const imgRows = rows.filter(r => /Image|图片/.test(r.querySelector('.p-type')?.textContent || ''));
  const ordered = imgRows.concat(rows.filter(r => imgRows.indexOf(r) < 0));
  for (const r of ordered) {
    r.click();
    const o = window.__pagOverlay.stats();
    if (o.visible && o.rect && o.rect.width > 2 && o.rect.height > 2) {
      const c = document.getElementById('pagCanvas').getBoundingClientRect();
      return { id: r.dataset.rowId, name: r.querySelector('.p-name-txt').textContent, rect: o.rect, canvas: { l: c.left, t: c.top, r: c.right, b: c.bottom }, stats: window.__pagInspector.stats() };
    }
  }
  return { id: '' };
})()
'@
    Assert-True ($pick.id -ne '') 'pag: found visible layer with canvas selection overlay'
    Assert-Equal $pick.stats.selectedId $pick.id 'pag: row click selects layer'
    $r = $pick.rect
    Assert-True ($r.left -ge ($pick.canvas.l - 3) -and $r.top -ge ($pick.canvas.t - 3) -and ($r.left + $r.width) -le ($pick.canvas.r + 3) -and ($r.top + $r.height) -le ($pick.canvas.b + 3)) 'pag: overlay box stays inside canvas'
    Wait-Motion { (JsBool "document.querySelector('#structFooter .mi-preview-media')?.dataset.state === 'ready'") } 10
    $footer = [string](JsVal "document.getElementById('structFooter').innerText")
    Assert-True ($footer -match '当前帧图层|Current frame layer') 'pag: preview labels current-frame layer source'
    $acts = JsVal "Array.from(document.querySelectorAll('#structFooter .mi-action')).map(x => x.getAttribute('data-mi-action'))"
    Assert-True (@($acts) -contains 'locate' -and @($acts) -contains 'isolate' -and @($acts) -contains 'hide') 'pag: locate/isolate/hide offered'
    Assert-True (-not (@($acts) -contains 'export')) 'pag: export not offered (no raw asset export)'
    Save-Shot 'pag-zh-layer.png'

    # Resources tab: dedup grid + reverse reference jump.
    Invoke-Js "document.querySelectorAll('.mi-tab')[1].click(); 'ok'" | Out-Null
    Start-Sleep -Milliseconds 200; [Windows.Forms.Application]::DoEvents()
    $res = JsVal "({ cells: Array.from(document.querySelectorAll('.mi-res-cell')).map(c => ({ name: c.querySelector('.mi-res-name')?.textContent, count: c.querySelector('.mi-res-count')?.textContent, refs: c.querySelectorAll('.mi-ref-btn').length })), stats: window.__pagInspector.stats() })"
    Assert-True (@($res.cells).Count -ge 1) 'pag: resource grid lists image resources'
    Assert-True (@($res.cells | Where-Object { [int]$_.count -ge 1 }).Count -ge 1) 'pag: resource cell reports reference count'
    Invoke-Js "document.querySelector('.mi-res-cell').click(); 'ok'" | Out-Null
    Wait-Motion { (JsBool "document.querySelector('#structFooter .mi-ref-btn') !== null") } 5
    $refCount = JsVal "document.querySelectorAll('#structFooter .mi-ref-btn').length"
    Assert-True ($refCount -ge 1) 'pag: resource footer exposes reverse-reference buttons'
    Save-Shot 'pag-zh-resources.png'
    $jump = JsVal @'
(() => {
  const btn = document.querySelector('#structFooter .mi-ref-btn');
  if (!btn) return { ok: false };
  const targetName = btn.textContent;
  btn.click();
  return { ok: true, targetName, selectedId: window.__pagInspector.stats().selectedId, stats: window.__pagInspector.stats(), tab: window.__pagInspector.stats().activeTab };
})()
'@
    Assert-True ($jump.ok -eq $true) 'pag: reference button clickable'
    Assert-True ($jump.selectedId -ne '') 'pag: reverse reference jumps to layer'
    Invoke-Js "document.querySelectorAll('.mi-tab')[0].click(); 'ok'" | Out-Null
    Wait-Motion { (JsBool "window.__pagInspector.stats().activeTab === 'layers'") } 4

    # Multi select + hide/restore.
    $multi = JsVal @'
(() => {
  const rows = Array.from(document.querySelectorAll('.p-row[data-row-id]'));
  const a = rows[0], b = rows[1];
  window.__pagInspector.clearSelection();
  a.click();
  b.dispatchEvent(new MouseEvent('click', { bubbles: true, ctrlKey: true }));
  return { stats: window.__pagInspector.stats(), highlighted: document.querySelectorAll('.p-row.selected').length };
})()
'@
    Assert-Equal $multi.stats.multiSelected $true 'pag: ctrl-click enables multi-select'
    Assert-Equal @($multi.stats.selectedIds).Count 2 'pag: two layers selected'
    Assert-Equal $multi.highlighted 2 'pag: two rows highlighted'
    $hideAct = JsVal "({ hasHide: !!document.querySelector('#structFooter .mi-action[data-mi-action=hide]'), text: document.querySelector('#structFooter .mi-action[data-mi-action=hide]')?.textContent })"
    Assert-True $hideAct.hasHide 'pag: multi-select hide action offered'
    Invoke-Js "document.querySelector('#structFooter .mi-action[data-mi-action=hide]').click(); 'ok'" | Out-Null
    Wait-Motion { (JsBool "window.__pagDebug().hidden.length === 2") } 5
    $hidden = JsVal "({ dbg: window.__pagDebug(), labels: Array.from(document.querySelectorAll('#structFooter .mi-action')).map(x => x.textContent) })"
    Assert-Equal @($hidden.dbg.hidden).Count 2 'pag: both selected layers hidden'
    Assert-True ((JsVal "document.querySelector('#structFooter .mi-action[data-mi-action=hide]').textContent") -match '显示|Show') 'pag: hide action switches to show'
    Invoke-Js "document.querySelector('#structFooter .mi-action[data-mi-action=hide]').click(); 'ok'" | Out-Null
    Wait-Motion { (JsBool "window.__pagDebug().hidden.length === 0") } 5
    Assert-Equal @((JsVal "window.__pagDebug().hidden")).Count 0 'pag: second click restores layers'

    # Isolate + exit.
    Invoke-Js "window.__pagInspector.clearSelection(); document.querySelectorAll('.p-row[data-row-id]')[0].click(); 'ok'" | Out-Null
    Invoke-Js "document.querySelector('#structFooter .mi-action[data-mi-action=isolate]').click(); 'ok'" | Out-Null
    Wait-Motion { (JsBool "window.__pagDebug().solo !== ''") } 5
    $solo = JsVal "({ solo: window.__pagDebug().solo, text: document.querySelector('#structFooter .mi-action[data-mi-action=isolate]').textContent })"
    Assert-True ($solo.solo -ne '') 'pag: isolate marks solo layer'
    Assert-True ($solo.text -match '退出独显|Exit isolate') 'pag: isolate label switches to exit'
    Save-Shot 'pag-zh-isolate.png'
    Invoke-Js "document.querySelector('#structFooter .mi-action[data-mi-action=isolate]').click(); 'ok'" | Out-Null
    Wait-Motion { (JsBool "window.__pagDebug().solo === ''") } 5
    Assert-Equal (JsVal "window.__pagDebug().solo") '' 'pag: exit isolate restores state'

    # Locate action runs for all layers without error (AudioMarker layers share the full timeline).
    $loc = JsVal @'
(() => {
  const rows = Array.from(document.querySelectorAll('.p-row[data-row-id]'));
  let clicks = 0, valid = 0;
  for (const rr of rows) {
    window.__pagInspector.clearSelection();
    rr.click();
    const btn = document.querySelector('#structFooter .mi-action[data-mi-action=locate]');
    if (!btn) continue;
    btn.click(); clicks++;
    const p = window.__pagDebug().progress;
    if (isFinite(p) && p >= 0 && p <= 1) valid++;
  }
  return { clicks, valid };
})()
'@
    Assert-True ($loc.clicks -ge 1 -and $loc.valid -eq $loc.clicks) 'pag: locate action executes with valid progress'

    # Esc clears selection but keeps panel open.
    Invoke-Js "window.__pagInspector.clearSelection(); document.querySelectorAll('.p-row[data-row-id]')[0].click(); 'ok'" | Out-Null
    Invoke-Js "document.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true, cancelable: true })); 'ok'" | Out-Null
    Wait-Motion { (JsBool "window.__pagInspector.stats().selectedId === '' && document.getElementById('structPanel').classList.contains('show')") } 5
    Assert-Equal (JsVal "window.__pagInspector.stats().selectedId") '' 'pag: Esc clears layer selection'
    Assert-True (JsBool "document.getElementById('structPanel').classList.contains('show')") 'pag: Esc keeps inspector panel open'
    Save-Shot 'pag-zh-final.png'

    # Second sample (PAG_LOGO) has staggered layer start times; verify locate actually seeks.
    Close-Panel
    Open-Panel (Join-Path $repoRoot 'Samples\PAG_LOGO.pag')
    Invoke-Js "document.getElementById('btnStruct').click(); 'ok'" | Out-Null
    Wait-Motion { (JsBool "document.getElementById('structPanel').classList.contains('show')") } 5
    Invoke-Js "document.getElementById('btnPlayPause').click(); 'ok'" | Out-Null
    Start-Sleep -Milliseconds 100; [Windows.Forms.Application]::DoEvents()
    Invoke-Js "document.dispatchEvent(new KeyboardEvent('keydown', { key: 'Home', bubbles: true, cancelable: true })); 'ok'" | Out-Null
    Wait-Motion { (JsBool "window.__pagDebug().progress < 0.05") } 5
    $locateJump = JsVal @'
(() => {
  const rows = Array.from(document.querySelectorAll('.p-row[data-row-id]'));
  const changed = [];
  for (const rr of rows) {
    window.__pagInspector.clearSelection();
    rr.click();
    const before = window.__pagDebug().progress;
    const btn = document.querySelector('#structFooter .mi-action[data-mi-action=locate]');
    if (!btn) continue;
    btn.click();
    const after = window.__pagDebug().progress;
    if (Math.abs(after - before) > 1e-4) changed.push({ id: rr.dataset.rowId, before, after });
  }
  return { count: changed.length, sample: changed.slice(0, 2) };
})()
'@
    Assert-True ($locateJump.count -ge 1) 'pag: locate jumps to layer start when outside its time range'
    Save-Shot 'pag-logo-locate.png'
} catch {
    Write-Host "FAIL $($_.Exception.Message)"
    try { if ($script:wv) { Save-Shot 'failure.png' } } catch {}
    $exitCode = 1
} finally {
    if ($script:win) { try { $script:win.Close() } catch {} }
    if ($script:plugin) { try { $script:plugin.Cleanup() } catch {} }
    $env:TEMP = $origTemp; $env:TMP = $origTmp
    try { Remove-Item -LiteralPath $tempSettings -Recurse -Force -ErrorAction SilentlyContinue } catch {}
}
Write-Host "TOTAL pass=$($script:passCount) fail=$(if ($exitCode -eq 0) { 0 } else { 1 })"
exit $exitCode
