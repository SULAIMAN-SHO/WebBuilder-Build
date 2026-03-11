Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
# تعريف محرك حركة النوافذ العالمي (Win32 API)
$signature = @'
[DllImport("user32.dll")] public static extern bool ReleaseCapture();
[DllImport("user32.dll")] public static extern int SendMessage(IntPtr hWnd, int Msg, int wParam, int lParam);
'@
if (-not ([System.Management.Automation.PSTypeName]"Win32.WindowMover").Type) {
    Add-Type -MemberDefinition $signature -Name "WindowMover" -Namespace "Win32"
}

$win32Code = @"
using System;
using System.Runtime.InteropServices;
public class Win32 {
[DllImport("user32.dll")]
public static extern int GetWindowLong(IntPtr hWnd, int nIndex);
[DllImport("user32.dll")]
public static extern int SetWindowLong(IntPtr hWnd, int nIndex, int dwNewLong);
}
"@
Add-Type -TypeDefinition $win32Code
function Test-NodeJS {
    try {
        node -v | Out-Null
        return $true
    }
    catch {
        return $false
    }
}



function New-SchoWindow {
    param([string]$Title, [int]$Width, [int]$Height, [bool]$IsMain = $false)
    $form = New-Object System.Windows.Forms.Form
    $form.Text = $Title
    $form.Size = New-Object System.Drawing.Size($Width, $Height)
    $form.StartPosition = "CenterScreen"
    $form.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#282828")
    $form.FormBorderStyle = "None"
    $form.RightToLeft = if ($script:isEnglish) { "No" } else { "Yes" }
    $pnlHeader = New-Object System.Windows.Forms.Panel
    $pnlHeader.SetBounds(1, 1, ($Width - 2), 35)
    $pnlHeader.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#2D2D2D")
    $form.Controls.Add($pnlHeader)
    $lblHeaderTitle = New-Object System.Windows.Forms.Label
    $lblHeaderTitle.Text = $Title
    $lblHeaderTitle.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#d4d4d4")
    $lblHeaderTitle.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $lblHeaderTitle.TextAlign = "MiddleCenter"
    $lblHeaderTitle.Dock = "Fill"
    $pnlHeader.Controls.Add($lblHeaderTitle)
    $OnMove = {
        [Win32.WindowMover]::ReleaseCapture() | Out-Null
        [Win32.WindowMover]::SendMessage($this.FindForm().Handle, 0xA1, 0x2, 0) | Out-Null
    }
    $pnlHeader.Add_MouseDown($OnMove)
    $lblHeaderTitle.Add_MouseDown($OnMove)
    $form.Add_MouseDown($OnMove)
    # --- رسم إطار مخصص حول النافذة ---
    $form.add_Paint({
            param($sender, $e)
            $rect = $sender.ClientRectangle
            $rect.Width -= 1
            $rect.Height -= 1
        
            # يمكنك تغيير اللون هنا (استخدمنا لون رمادي أنيق يتماشى مع التصميم الداكن)
            $customPen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml("#555555"), 1)
        
            # رسم المستطيل على حواف النافذة
            $e.Graphics.DrawRectangle($customPen, $rect)
        
            # تحرير موارد القلم بعد الانتهاء للحفاظ على أداء الذاكرة
            $customPen.Dispose()
        })
    return @($form, $pnlHeader, $lblHeaderTitle)
}
# طول النافذة الاساسية
$schoUI = New-SchoWindow -Title "SULAIMAN SHO | WebDev Builder" -Width 450 -Height 532
$mainForm = $schoUI[0]
$pnlMainHeader = $schoUI[1]
$lblMainHeaderTitle = $schoUI[2]
$btnCloseApp = New-Object System.Windows.Forms.Label
$btnCloseApp.Text = "✕"; $btnCloseApp.SetBounds(415, 5, 25, 25); $btnCloseApp.ForeColor = "White"; $btnCloseApp.Cursor = "Hand"; $btnCloseApp.TextAlign = "MiddleCenter"
$btnCloseApp.Add_Click({ for ($i = 1; $i -ge 0; $i -= 0.05) { $mainForm.Opacity = $i; Start-Sleep -Milliseconds 10 }; $mainForm.Close() })
$pnlMainHeader.Controls.Add($btnCloseApp)
$btnCloseApp.BringToFront()
$btnMinimizeApp = New-Object System.Windows.Forms.Label
$btnMinimizeApp.Text = "—"; $btnMinimizeApp.SetBounds(385, 5, 25, 25); $btnMinimizeApp.ForeColor = "White"; $btnMinimizeApp.Cursor = "Hand"; $btnMinimizeApp.TextAlign = "MiddleCenter"
$btnMinimizeApp.Add_Click({ $mainForm.WindowState = 'Minimized' })
$pnlMainHeader.Controls.Add($btnMinimizeApp)
$btnMinimizeApp.BringToFront()
$btnLangToggle = New-Object System.Windows.Forms.Label
$btnLangToggle.Text = "EN"; $btnLangToggle.SetBounds(355, 5, 25, 25); $btnLangToggle.ForeColor = "White"; $btnLangToggle.Cursor = "Hand"; $btnLangToggle.TextAlign = "MiddleCenter"; $btnLangToggle.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$pnlMainHeader.Controls.Add($btnLangToggle)
$btnLangToggle.BringToFront()
$picIcon = New-Object System.Windows.Forms.PictureBox
$picIcon.SetBounds(10, 7, 20, 20); $picIcon.SizeMode = "Zoom"
try { 
    $currentPath = [System.Diagnostics.Process]::GetCurrentProcess().MainModule.FileName
    $myIcon = [System.Drawing.Icon]::ExtractAssociatedIcon($currentPath)
    $mainForm.Icon = $myIcon
    $picIcon.Image = $myIcon.ToBitmap()
}
catch { 
    $picIcon.Image = [System.Drawing.SystemIcons]::Application.ToBitmap()
}
$pnlMainHeader.Controls.Add($picIcon)
$picIcon.BringToFront() 
# إنشاء كائن التلميحات (ToolTip)
$toolTip = New-Object System.Windows.Forms.ToolTip

# إعداد وقت ظهور التلميح (اختياري لجعلها أسرع)
$toolTip.InitialDelay = 300
$toolTip.ReshowDelay = 100

# تعيين التلميحات للأزرار العلوية (باللغة العربية كافتراضي)
$toolTip.SetToolTip($btnCloseApp, "إغلاق البرنامج")
$toolTip.SetToolTip($btnMinimizeApp, "تصغير النافذة")
$toolTip.SetToolTip($btnLangToggle, "تغيير لغة الواجهة")
$script:isEnglish = $false
# --- بداية كود اختيار المجلد ---
$global:TargetDir = (Get-Location).Path # حفظ المسار الحالي مبدئياً

$lblCurrentPath = New-Object System.Windows.Forms.Label
$lblCurrentPath.Text = $global:TargetDir
$lblCurrentPath.SetBounds(20, 60, 290, 45)
$lblCurrentPath.ForeColor = [System.Drawing.Color]::Gold
$lblCurrentPath.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Italic)
$lblCurrentPath.RightToLeft = "No" # لضمان ظهور المسار الإنجليزي بشكل صحيح دائماً
$mainForm.Controls.Add($lblCurrentPath)

$btnSelectFolder = New-Object System.Windows.Forms.Button
$btnSelectFolder.Text = "تغيير المجلد"
$btnSelectFolder.SetBounds(320, 55, 110, 30)
$btnSelectFolder.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#444444")
$btnSelectFolder.ForeColor = [System.Drawing.Color]::White
$btnSelectFolder.FlatStyle = "Flat"
$btnSelectFolder.Cursor = "Hand"
$btnSelectFolder.Add_Click({
        $fbd = New-Object System.Windows.Forms.FolderBrowserDialog
        $fbd.Description = if ($script:isEnglish) { "Select installation folder" } else { "اختر مجلد التثبيت" }
    
        if ($fbd.ShowDialog() -eq "OK") {
            $global:TargetDir = $fbd.SelectedPath
            Set-Location -Path $global:TargetDir # تغيير مسار عمل السكربت الفعلي!
            $lblCurrentPath.Text = if ($script:isEnglish) { "Path: " + $global:TargetDir } else { "المسار: " + $global:TargetDir }
        }
    })
$mainForm.Controls.Add($btnSelectFolder)
# --- نهاية كود اختيار المجلد ---
$lblBodyTitle = New-Object System.Windows.Forms.Label
$lblBodyTitle.Text = "اختر بيئة العمل التي تريد إنشاءها"
$lblBodyTitle.ForeColor = [System.Drawing.Color]::White
$lblBodyTitle.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
$lblBodyTitle.SetBounds(20, 105, 400, 30)
$mainForm.Controls.Add($lblBodyTitle)
$pnlOptions = New-Object System.Windows.Forms.Panel
$pnlOptions.SetBounds(20, 120, 400, 100)
$mainForm.Controls.Add($pnlOptions)

$rdoTailwind = New-Object System.Windows.Forms.RadioButton
$rdoTailwind.Text = "بيئة عمل Tailwind CSS"
$rdoTailwind.ForeColor = [System.Drawing.Color]::White
$rdoTailwind.Font = New-Object System.Drawing.Font("Segoe UI", 11)
$rdoTailwind.SetBounds(10, 20, 390, 30)
$rdoTailwind.Checked = $true
$pnlOptions.Controls.Add($rdoTailwind)

$rdoScss = New-Object System.Windows.Forms.RadioButton
$rdoScss.Text = "بيئة عمل SCSS"
$rdoScss.ForeColor = [System.Drawing.Color]::White
$rdoScss.Font = New-Object System.Drawing.Font("Segoe UI", 11)
$rdoScss.SetBounds(10, 55, 390, 30)
$pnlOptions.Controls.Add($rdoScss)

# إضافة مربع اختيار لمكتبة Font Awesome
$chkFontAwesome = New-Object System.Windows.Forms.CheckBox
$chkFontAwesome.Text = "تثبيت مكتبة Font Awesome (للأيقونات)"
$chkFontAwesome.ForeColor = [System.Drawing.Color]::White
$chkFontAwesome.Font = New-Object System.Drawing.Font("Segoe UI", 10)
$chkFontAwesome.SetBounds(30, 220, 390, 30)
$mainForm.Controls.Add($chkFontAwesome)
# إضافة مربع اختيار لتحميل أداة GitSync
$chkGitTool = New-Object System.Windows.Forms.CheckBox
$chkGitTool.Text = "تحميل أداة GitSync (لرفع المشروع على Github)"
$chkGitTool.ForeColor = [System.Drawing.Color]::White
$chkGitTool.Font = New-Object System.Drawing.Font("Segoe UI", 10)
$chkGitTool.SetBounds(30, 250, 390, 30)
$mainForm.Controls.Add($chkGitTool)
# نهاية الكود الجديد
# إضافة شريط التحميل (Progress Bar)
$progressBar = New-Object System.Windows.Forms.ProgressBar
$progressBar.SetBounds(20, 360, 410, 15)
$progressBar.Minimum = 0
$progressBar.Maximum = 100
$progressBar.Value = 0
$progressBar.Visible = $false # يظل مخفياً في البداية
$mainForm.Controls.Add($progressBar)
# إضافة نص الحالة (Status Label) ليخبرنا ماذا يحدث الآن
$lblStatus = New-Object System.Windows.Forms.Label
$lblStatus.SetBounds(20, 360, 410, 20)
$lblStatus.ForeColor = [System.Drawing.Color]::SkyBlue
$lblStatus.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Italic)
$lblStatus.TextAlign = "MiddleCenter"
$lblStatus.Text = ""
$lblStatus.Visible = $false
$mainForm.Controls.Add($lblStatus)
# 1. إنشاء الظل (تم استخدام Panel بدلاً من Label لضمان استقرار العرض)
$btnShadow = New-Object System.Windows.Forms.Panel
$btnShadow.SetBounds(20, 310, 405, 45) # مزاح لليمين وللأسفل
$btnShadow.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#1B3651")

# 2. إنشاء زر التثبيت
$btnStart = New-Object System.Windows.Forms.Button
$btnStart.Text = "تثبيت بيئة العمل"
$btnStart.SetBounds(20, 305, 400, 45)
$btnStart.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#2E5A88")
$btnStart.ForeColor = [System.Drawing.Color]::White
$btnStart.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
$btnStart.FlatStyle = "Flat"
$btnStart.FlatAppearance.BorderSize = 0
$btnStart.Cursor = "Hand"

# 3. إضافة العناصر للنافذة والتأكيد الصارم على الترتيب
$mainForm.Controls.Add($btnStart)
$mainForm.Controls.Add($btnShadow)

# الفهرس 0 يضع الزر في المقدمة، والفهرس 1 يضع الظل خلفه مباشرة
$mainForm.Controls.SetChildIndex($btnStart, 0)
$mainForm.Controls.SetChildIndex($btnShadow, 1)

# 4. تأثير الحركة السحري
$btnStart.Add_MouseEnter({
        if ($this.Enabled) {
            $this.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#34679a")
            $this.Left += 2; $this.Top += 2 # يقترب من الظل (كأنه ينضغط)
        }
    })
$btnStart.Add_MouseLeave({
        if ($this.Enabled) {
            $this.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#2E5A88")
            $this.Left -= 2; $this.Top -= 2 # يرتفع للأعلى بعيداً عن الظل
        }
    })
$lblLogTitle = New-Object System.Windows.Forms.Label
$lblLogTitle.Text = "LOG سجل العمليات"
$lblLogTitle.ForeColor = [System.Drawing.Color]::LightGray
$lblLogTitle.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)

$lblLogTitle.SetBounds(20, 380, 410, 15)

# محاذاة النص إلى أقصى اليمين (لأن البداية عربية)
$lblLogTitle.TextAlign = "MiddleRight"
$mainForm.Controls.Add($lblLogTitle)
# أضف الكود الجديد هنا (لإنشاء مربع السجل ودالة الكتابة فيه)
$txtLog = New-Object System.Windows.Forms.TextBox
$txtLog.Multiline = $true # السماح بعدة أسطر
$txtLog.ReadOnly = $true # لمنع المستخدم من الكتابة داخله
$txtLog.ScrollBars = "Vertical" # إضافة شريط تمرير عمودي
$txtLog.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#1E1E1E") # لون خلفية داكن
$txtLog.ForeColor = [System.Drawing.Color]::LimeGreen # لون خط أخضر احترافي
$txtLog.Font = New-Object System.Drawing.Font("Consolas", 9)
$txtLog.SetBounds(20, 400, 410, 100) 
$txtLog.Visible = $true # نجعله مخفياً في البداية حتى يتم الضغط على زر التثبيت
$mainForm.Controls.Add($txtLog)

# أداة صغيرة لكتابة النصوص داخل السجل بسهولة
function Write-Log {
    param([string]$Message)
    $time = (Get-Date).ToString("HH:mm:ss") # أخذ الوقت الحالي
    $txtLog.AppendText("[$time] >> $Message `r`n") # إضافة النص مع سطر جديد
    $txtLog.ScrollToCaret() # النزول التلقائي لآخر سطر
    $txtLog.Refresh() # تحديث المربع فوراً
}
# أضف الكود الجديد هنا (لإضافة عبارة التذكير في أسفل التطبيق)
$lblFooter = New-Object System.Windows.Forms.Label
$lblFooter.Text = "- اذكر الله يذكرك -"
$lblFooter.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#ccc")
$lblFooter.Font = New-Object System.Drawing.Font("Segoe UI", 9)
$lblFooter.SetBounds(20, 505, 410, 20)
$lblFooter.TextAlign = "MiddleCenter" # لجعل النص في منتصف الشاشة
$mainForm.Controls.Add($lblFooter)
function Show-NodeJsDialog {
    $dialogTitle = if ($script:isEnglish) { "SULAIMAN SHO | Missing Node.js" } else { "SULAIMAN SHO | تنبيه المتطلبات" }

    # 1. إنشاء النافذة بحجم متناسق ليستوعب الأزرار مع ظلالها
    $ui = New-SchoWindow -Title $dialogTitle -Width 490 -Height 430
    $dlg = $ui[0]
    $pnlHeader = $ui[1]

    # 2. زر الإغلاق في الشريط العلوي
    $btnClose = New-Object System.Windows.Forms.Label
    $btnClose.Text = "✕"
    $btnClose.SetBounds(455, 5, 25, 25)
    $btnClose.ForeColor = "White"
    $btnClose.Cursor = "Hand"
    $btnClose.TextAlign = "MiddleCenter"
    $btnClose.Add_Click({ $dlg.Close() })
    $btnClose.Add_MouseEnter({ $btnClose.ForeColor = [System.Drawing.Color]::Red })
    $btnClose.Add_MouseLeave({ $btnClose.ForeColor = "White" })
    $pnlHeader.Controls.Add($btnClose)
    $btnClose.BringToFront()

    # 3. الأيقونة
    $lblIcon = New-Object System.Windows.Forms.Label
    $lblIcon.Text = "!"
    $lblIcon.ForeColor = [System.Drawing.Color]::Gold
    $lblIcon.Font = New-Object System.Drawing.Font("Segoe UI", 45, [System.Drawing.FontStyle]::Bold)
    $lblIcon.SetBounds(0, 40, 490, 60)
    $lblIcon.TextAlign = "MiddleCenter"
    $dlg.Controls.Add($lblIcon)

    # 4. رسالة التنبيه
    $lblMsg = New-Object System.Windows.Forms.Label
    $lblMsg.Text = if ($script:isEnglish) { 
        "Node.js is missing! Choose your OS and architecture for a direct download:" 
    } else { 
        "عذراً، برنامج Node.js غير مثبت!`nاختر نظام التشغيل ومعمارية جهازك للتحميل المباشر:" 
    }
    $lblMsg.ForeColor = [System.Drawing.Color]::White
    $lblMsg.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $lblMsg.SetBounds(10, 105, 470, 50)
    $lblMsg.TextAlign = "MiddleCenter"
    $dlg.Controls.Add($lblMsg)

    # --- العناوين النصية للأنظمة ---
    $lblWin10 = New-Object System.Windows.Forms.Label
    $lblWin10.Text = if ($script:isEnglish) { "Latest (Windows 10 / 11)" } else { "أحدث إصدار (ويندوز 10 / 11)" }
    $lblWin10.SetBounds(20, 160, 450, 20); $lblWin10.ForeColor = "LightGray"; $lblWin10.TextAlign = "MiddleCenter"
    $dlg.Controls.Add($lblWin10)

    $lblWin8 = New-Object System.Windows.Forms.Label
    $lblWin8.Text = if ($script:isEnglish) { "Windows 8 / 8.1 (v14.21.3)" } else { "ويندوز 8 / 8.1 (الإصدار 14)" }
    $lblWin8.SetBounds(20, 240, 450, 20); $lblWin8.ForeColor = "LightGray"; $lblWin8.TextAlign = "MiddleCenter"
    $dlg.Controls.Add($lblWin8)

    $lblWin7 = New-Object System.Windows.Forms.Label
    $lblWin7.Text = if ($script:isEnglish) { "Windows 7 (v13.14.0)" } else { "ويندوز 7 (الإصدار 13)" }
    $lblWin7.SetBounds(20, 320, 450, 20); $lblWin7.ForeColor = "LightGray"; $lblWin7.TextAlign = "MiddleCenter"
    $dlg.Controls.Add($lblWin7)

# ==========================================
    # 🛠️ الدالة السحرية المصغرة لإنشاء الأزرار مع الظلال (نسخة مطورة)
    # ==========================================
    function Add-SmartButton ($Text, $X, $Y, $BaseColor, $HoverColor, $ShadowColor, $Url) {
        # 1. إنشاء الظل (Panel لاستقرار العرض)
        $shadow = New-Object System.Windows.Forms.Panel
        $shadow.SetBounds(($X + 5), ($Y + 5), 200, 35)
        $shadow.BackColor = [System.Drawing.ColorTranslator]::FromHtml($ShadowColor)
        
        # 2. إنشاء الزر المسطح
        $btn = New-Object System.Windows.Forms.Button
        $btn.Text = $Text
        $btn.SetBounds($X, $Y, 200, 35)
        $btn.BackColor = [System.Drawing.ColorTranslator]::FromHtml($BaseColor)
        $btn.ForeColor = [System.Drawing.Color]::White
        $btn.FlatStyle = "Flat"
        $btn.FlatAppearance.BorderSize = 0
        $btn.Cursor = "Hand"
        $btn.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
        
        # 🌟 الحل 1: إجبار الزر على البقاء بالاتجاه الإنجليزي دائماً لحماية التصميم
        $btn.RightToLeft = "No"
        
        # 🌟 الحل 2: حفظ الألوان داخل ذاكرة الزر (Tag) لمنع ضياعها أثناء حركة الماوس
        $btn.Tag = @{ Base = $BaseColor; Hover = $HoverColor }
        
        # 3. تأثير الحركة السحري (يقرأ الألوان من ذاكرة الزر)
        $btn.Add_MouseEnter({
            $this.BackColor = [System.Drawing.ColorTranslator]::FromHtml($this.Tag.Hover)
            $this.Left += 2; $this.Top += 2
        })
        $btn.Add_MouseLeave({
            $this.BackColor = [System.Drawing.ColorTranslator]::FromHtml($this.Tag.Base)
            $this.Left -= 2; $this.Top -= 2
        })
        
        # 4. حدث التحميل وإغلاق النافذة
        $btn.Add_Click({
            Start-Process $Url
            $dlg.Close()
        })

        # إضافة العناصر للنافذة وضبط الترتيب بدقة
        $dlg.Controls.Add($btn)
        $dlg.Controls.Add($shadow)
        $dlg.Controls.SetChildIndex($btn, 0)
        $dlg.Controls.SetChildIndex($shadow, 1)
    }

    # ==========================================
    # 🚀 إنشاء الأزرار الـ 6 بأسطر قصيرة ونظيفة جداً
    # ==========================================
    # 1. ويندوز 10/11 (اللون الأخضر)
    Add-SmartButton "📥 Win 10/11 (64-bit)" 260 185 "#4CAF50" "#5cb860" "#2e6b31" "https://nodejs.org/dist/v20.18.0/node-v20.18.0-x64.msi"
    Add-SmartButton "📥 Win 10/11 (32-bit)" 30  185 "#4CAF50" "#5cb860" "#2e6b31" "https://nodejs.org/dist/v20.18.0/node-v20.18.0-x86.msi"

    # 2. ويندوز 8 (اللون الأزرق الداكن الأساسي للبرنامج)
    Add-SmartButton "📥 Win 8 (64-bit)"     260 265 "#2E5A88" "#34679a" "#1B3651" "https://nodejs.org/dist/v14.21.3/node-v14.21.3-x64.msi"
    Add-SmartButton "📥 Win 8 (32-bit)"     30  265 "#2E5A88" "#34679a" "#1B3651" "https://nodejs.org/dist/v14.21.3/node-v14.21.3-x86.msi"

    # 3. ويندوز 7 (اللون الرمادي المزرق للتمييز)
    Add-SmartButton "📥 Win 7 (64-bit)"     260 345 "#476b6b" "#5c8a8a" "#293d3d" "https://nodejs.org/dist/v13.14.0/node-v13.14.0-x64.msi"
    Add-SmartButton "📥 Win 7 (32-bit)"     30  345 "#476b6b" "#5c8a8a" "#293d3d" "https://nodejs.org/dist/v13.14.0/node-v13.14.0-x86.msi"

    # تفعيل ميزة السحب للنافذة
    $moveAction = {
        [Win32.WindowMover]::ReleaseCapture() | Out-Null
        [Win32.WindowMover]::SendMessage($this.FindForm().Handle, 0xA1, 0x2, 0) | Out-Null
    }
    $lblIcon.Add_MouseDown($moveAction)
    $lblMsg.Add_MouseDown($moveAction)
    $lblWin10.Add_MouseDown($moveAction)
    $lblWin8.Add_MouseDown($moveAction)
    $lblWin7.Add_MouseDown($moveAction)
    $dlg.Add_MouseDown($moveAction)

    $dlg.ShowDialog() | Out-Null
}
function Show-ConfirmDialog {
    param([string]$Message)
    
    # 1. استدعاء المصنع لإنشاء نافذة التأكيد
    $ui = New-SchoWindow -Title "SULAIMAN SHO | WebDev Builder" -Width 420 -Height 200
    $confirmDlg = $ui[0]
    $pnlHeader = $ui[1]

    # 2. إضافة نص الرسالة
    $lblMsg = New-Object System.Windows.Forms.Label
    $lblMsg.Text = $Message
    $lblMsg.ForeColor = [System.Drawing.Color]::White
    $lblMsg.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $lblMsg.SetBounds(20, 50, 380, 80)
    $lblMsg.TextAlign = "MiddleCenter"
    $confirmDlg.Controls.Add($lblMsg)
    $lblMsg.Add_MouseDown({
            [Win32.WindowMover]::ReleaseCapture() | Out-Null
            [Win32.WindowMover]::SendMessage($this.FindForm().Handle, 0xA1, 0x2, 0) | Out-Null
        })
    # 3. إضافة زر موافق (OK)
    $btnOk = New-Object System.Windows.Forms.Button
    $btnOk.Text = if ($script:isEnglish) { "OK" } else { "موافق" }
    $btnOk.SetBounds(220, 140, 100, 35)
    $btnOk.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#4CAF50")
    $btnOk.ForeColor = [System.Drawing.Color]::White
    $btnOk.FlatStyle = "Flat"
    $btnOk.Cursor = "Hand"
    # عند الضغط على موافق، نرسل نتيجة "OK" للبرنامج
    $btnOk.Add_Click({ $confirmDlg.DialogResult = [System.Windows.Forms.DialogResult]::OK; $confirmDlg.Close() })
    $confirmDlg.Controls.Add($btnOk)

    # 4. إضافة زر إلغاء (Cancel)
    $btnCancel = New-Object System.Windows.Forms.Button
    $btnCancel.Text = if ($script:isEnglish) { "Cancel" } else { "إلغاء الأمر" }
    $btnCancel.SetBounds(100, 140, 100, 35)
    $btnCancel.BackColor = [System.Drawing.Color]::Gray
    $btnCancel.ForeColor = [System.Drawing.Color]::White
    $btnCancel.FlatStyle = "Flat"
    $btnCancel.Cursor = "Hand"
    # عند الضغط على إلغاء، نرسل نتيجة "Cancel" للبرنامج
    $btnCancel.Add_Click({ $confirmDlg.DialogResult = [System.Windows.Forms.DialogResult]::Cancel; $confirmDlg.Close() })
    $confirmDlg.Controls.Add($btnCancel)

    return $confirmDlg.ShowDialog()
}

function Show-SuccessDialog {
    param([string]$Message)
    
    # 1. استدعاء المصنع بمقاسات مناسبة لنافذة النجاح
    $ui = New-SchoWindow -Title "SULAIMAN SHO | WebDev Builder" -Width 400 -Height 260
    $dlg = $ui[0]
    $pnlHeader = $ui[1]

    # 2. إضافة أيقونة النجاح الخضراء ✅
    $lblIcon = New-Object System.Windows.Forms.Label
    $lblIcon.Text = "✅"
    $lblIcon.ForeColor = [System.Drawing.Color]::LimeGreen
    $lblIcon.Font = New-Object System.Drawing.Font("Segoe UI", 60)
    $lblIcon.SetBounds(0, 45, 400, 90)
    $lblIcon.TextAlign = "MiddleCenter"
    $dlg.Controls.Add($lblIcon)

    # 3. إضافة نص الرسالة
    $lblMsg = New-Object System.Windows.Forms.Label
    $lblMsg.Text = $Message
    $lblMsg.ForeColor = [System.Drawing.Color]::White
    $lblMsg.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
    $lblMsg.SetBounds(10, 140, 380, 50)
    $lblMsg.TextAlign = "MiddleCenter"
    $dlg.Controls.Add($lblMsg)
    $moveAction = {
        [Win32.WindowMover]::ReleaseCapture() | Out-Null
        [Win32.WindowMover]::SendMessage($this.FindForm().Handle, 0xA1, 0x2, 0) | Out-Null
    }
    $lblIcon.Add_MouseDown($moveAction)
    $lblMsg.Add_MouseDown($moveAction)
    # 4. إضافة زر موافق
    $btnOk = New-Object System.Windows.Forms.Button
    $btnOk.Text = if ($script:isEnglish) { "OK" } else { "موافق" }
    $btnOk.SetBounds(140, 200, 120, 35)
    $btnOk.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#4CAF50")
    $btnOk.ForeColor = [System.Drawing.Color]::White
    $btnOk.FlatStyle = "Flat"
    $btnOk.Cursor = "Hand"
    $btnOk.Add_Click({ $dlg.Close() })
    $dlg.Controls.Add($btnOk)

    $dlg.ShowDialog() | Out-Null
}
function Show-InfoDialog {
    param([string]$Message)
    
    # 1. تحديد عنوان النافذة بناءً على اللغة
    $dialogTitle = if ($script:isEnglish) { "Alert" } else { "تنبيه" }

    # 2. استدعاء المصنع لإنشاء نافذة متناسقة
    $ui = New-SchoWindow -Title $dialogTitle -Width 400 -Height 220
    $dlg = $ui[0]
    $pnlHeader = $ui[1]

    # 3. إضافة أيقونة تنبيه (استخدمنا علامة تعجب لحل مشكلة المربع الغريب نهائياً)
    $lblIcon = New-Object System.Windows.Forms.Label
    $lblIcon.Text = "!"
    $lblIcon.ForeColor = [System.Drawing.Color]::Gold
    $lblIcon.Font = New-Object System.Drawing.Font("Segoe UI", 45, [System.Drawing.FontStyle]::Bold)
    $lblIcon.SetBounds(0, 40, 400, 70)
    $lblIcon.TextAlign = "MiddleCenter"
    $dlg.Controls.Add($lblIcon)

    # 4. إضافة نص الرسالة
    $lblMsg = New-Object System.Windows.Forms.Label
    $lblMsg.Text = $Message
    $lblMsg.ForeColor = [System.Drawing.Color]::White
    $lblMsg.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $lblMsg.SetBounds(10, 115, 380, 50)
    $lblMsg.TextAlign = "MiddleCenter"
    $dlg.Controls.Add($lblMsg)

    # 5. إضافة زر الموافقة (مترجم تلقائياً)
    $btnOk = New-Object System.Windows.Forms.Button
    $btnOk.Text = if ($script:isEnglish) { "OK" } else { "حسناً" }
    $btnOk.SetBounds(140, 170, 120, 35)
    $btnOk.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#2E5A88")
    $btnOk.ForeColor = [System.Drawing.Color]::White
    $btnOk.FlatStyle = "Flat"
    $btnOk.Cursor = "Hand"
    $btnOk.Add_Click({ $dlg.Close() })
    $dlg.Controls.Add($btnOk)

    # تفعيل ميزة السحب للنافذة من النص والأيقونة
    $moveAction = {
        [Win32.WindowMover]::ReleaseCapture() | Out-Null
        [Win32.WindowMover]::SendMessage($this.FindForm().Handle, 0xA1, 0x2, 0) | Out-Null
    }
    $lblIcon.Add_MouseDown($moveAction)
    $lblMsg.Add_MouseDown($moveAction)

    $dlg.ShowDialog() | Out-Null
}
function Start-ScssSetup {
    $confirmMsg = if ($script:isEnglish) { "Installing workspace... Click OK to continue. Fill the waiting time with the remembrance of Allah." } else { "جاري تثبيت بيئة العمل… اضغط موافق للمتابعة، واملأ وقت الانتظار بذكر الله واستغفر الله، ففيهما أجر عظيم" }
    $msgResult = Show-ConfirmDialog $confirmMsg
    if ($msgResult -ne "OK") {
        $cancelMsg = if ($script:isEnglish) { "Process cancelled as requested.`nGreetings, SULAIMAN SHO" } else { "تم إلغاء العملية بناء على طلبك`nتحياتي لك SULAIMAN SHO" }
        Show-InfoDialog $cancelMsg
        return
    }
    Set-ExecutionPolicy Unrestricted -Scope CurrentUser
    npm init -y | Out-Null
    $msg = if ($script:isEnglish) { "Initializing project..." } else { "جاري تهيئة المشروع..." }
    Write-Log $msg
    $progressBar.Value = 10
    $mainForm.Refresh()
    npm pkg delete scripts.test | Out-Null
    npm pkg set scripts.sass="sass --watch scss/style.scss:assets/css/style.css" | Out-Null
    npm install sass --silent --no-fund --no-audit | Out-Null
    $msg = if ($script:isEnglish) { "Installing Sass (this may take a moment)..." } else { "جاري تثبيت Sass (قد يستغرق لحظات)..." }
    Write-Log $msg
    $progressBar.Value = 30
    $mainForm.Refresh()
    $vscodeDir = ".\.vscode"
    $msg = if ($script:isEnglish) { "Creating folders and files..." } else { "جاري إنشاء المجلدات والملفات..." }
    Write-Log $msg
    $progressBar.Value = 60
    $mainForm.Refresh()
    if (-not (Test-Path $vscodeDir)) { New-Item -ItemType Directory -Path $vscodeDir | Out-Null }

    $tasksJsonContent = @'
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "Autoplay Sass",
      "type": "shell",
      "command": "npm run sass",
      "runOptions": { "runOn": "folderOpen" },
      "presentation": { "reveal": "always", "panel": "new", "focus": true },
      "group": "build"
    }
  ]
}
'@
    Set-Content -Path "$vscodeDir\tasks.json" -Value $tasksJsonContent -Encoding UTF8
    $msg = if ($script:isEnglish) { "Finalizing assets and styles..." } else { "جاري إنهاء ملفات التنسيق والهيكلة..." }
    Write-Log $msg
    $progressBar.Value = 85
    $mainForm.Refresh()
    $packageJsonContentEnd = @'
{
  "name": "SUALIMAN-SHO-SCSS_END",
  "install_command": "npm install -D terser html-minifier-terser",
  "scripts": {
    "sass": "sass --watch scss/style.scss:assets/css/style.css --style=compressed --no-source-map",
    "minify-html": "html-minifier-terser --input-dir . --output-dir dist --collapse-whitespace --remove-comments --file-ext html",
    "minify-js": "terser assets/js/main.js -o assets/js/minified-js/main.js -c -m && terser assets/js/nav.js -o assets/js/minified-js/nav.js -c -m"
  }
}
'@
    Set-Content -Path ".\package_scripts_End.json" -Value $packageJsonContentEnd -Encoding UTF8

    New-Item -ItemType File -Path ".\.gitignore" -Force | Out-Null

    $assetsBase = ".\assets"
    $assetDirs = @("$assetsBase\js", "$assetsBase\css", "$assetsBase\images", "$assetsBase\svg")
    foreach ($dir in $assetDirs) {
        if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    }
    $faLink = ""
    if ($chkFontAwesome.Checked) {
        $faLink = '<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">'
    }
    New-Item -ItemType File -Path "$assetsBase\js\script.js" -Force | Out-Null

    $indexHtmlContent = @"

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <!-- Page language -->
    <meta http-equiv="Content-Language" content="ar"/>
    <!-- Keywords for search engines -->
    <meta name="keywords" content="Sulaiman, Web Developer, Programming, JavaScript, HTML, CSS, Sass"/>
    <!-- Author name -->
    <meta name="author" content="Sulaiman Sho"/>
    <!-- Open Graph: title -->
    <meta property="og:title" content="Sulaiman Website"/>
    <!-- Open Graph: description -->
    <meta property="og:description" content="Personal website for a creative web developer."/>
    <!-- Open Graph: site URL -->
    <meta property="og:url" content="https://sulaiman.com"/>
    <!-- Open Graph: type of content -->
    <meta property="og:type" content="website"/>
    <!-- Open Graph: image -->
    <meta property="og:image" content="https://sulaiman.com/assets/images/logo.webp"/>
    <title>SULAIMAN SHO - New Project</title>
    <link rel="icon" href="assets/images/logo.png">
    $faLink
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>

    <h3>Welcome This tool was created by SULAIMAN SHO - enjoy your new project</h3>

    <!-- JavaScript Link -->
    <script src="assets/js/script.js"></script>
</body>
</html>
"@
    Set-Content -Path ".\index.html" -Value $indexHtmlContent -Encoding UTF8
    if ($chkGitTool.Checked) {
        $lblStatus.Text = if ($script:isEnglish) { "Downloading GitSync Tool..." } else { "جاري تحميل أداة GitSync..." }
        $mainForm.Refresh()
        $url = "https://github.com/SULAIMAN-SHO/Git-Github-Push/releases/download/v1.0.0.2/GitSyns.exe"
        try {
            Invoke-WebRequest -Uri $url -OutFile ".\GitSync.exe" -ErrorAction Stop | Out-Null
        }
        catch {
            $errorMsg = if ($script:isEnglish) { "Failed to download GitSync.`nPlease check your internet connection." } else { "فشل تحميل أداة GitSync.`nتأكد من اتصال الإنترنت." }
            Show-InfoDialog $errorMsg
        }
    }
    $variablesContent = @'
$dark-color: #282828;
$light-color: white;
$mincolor: #313131;
$font-free: "Font Awesome 5 Free";
$font-brands: "Font Awesome 5 Brands";
$fa-free: 900;
$fa-brands: 400;

$breakpoints: (
    xs:400px,
    sm:550px,
    md:750px,
    lg:992px,
    xl:1200px,
    2xl:1536px,
    3xl:1792px,
    4xl:2036px,
    5xl:2300px
);

$container-width: (
    xs:25px,
    sm:40px,
    md:55px,
    lg:70px,
    xl:80px,
    2xl:120px,
    3xl:140px,
    4xl:160px,
    5xl:180px
);

$shortcut-menu: (
    "cen": center,
    "start": flex-start,
    "end": flex-end,
    "bet": space-between,
    "around": space-around,
    "col": column,
    "rev": row-reverse,
    "col-rev": column-reverse,
    "lit": make-light,
    "dark": make-dark,
    "dir": direction,
);
'@

    $mixinsContent = @'
//! NEW WAY: We must import the built-in map module first
@use "sass:map";

//! OLD WAY: No import needed
//* NEW WAY: We must import the built-in color module first
@use "sass:color";

@use './variables' as *;

@mixin container-s {
    width: 100%;
    margin-inline: auto;
    padding-inline: 15px;

    @each $breakpoint , $px in $container-width {

        //! OLD WAY: @media (min-width: map-get($breakpoints, $breakpoint))
        @media (min-width: map.get($breakpoints , $breakpoint)) {
            padding-inline: $px;
        }
    }
}

@mixin media($breakpoint) {
    @media (min-width: map.get($breakpoints , $breakpoint)) {
        @content;
    }
}

@function get($key) {

    //! OLD WAY: @if map-has-key($shortcut-menu, $key)
    //* NEW WAY: @if map.has-key($shortcut-menu, $key)
    @if map.has-key($shortcut-menu, $key) {
        @return map.get($shortcut-menu, $key);
    }

    @return $key;
}

@mixin flex($justify-content: "cen", $align-items: "cen", $dir: false) {
    $j-c: get($justify-content);
    $a-items: get($align-items);
    $dir: get($dir);

    display: flex;
    justify-content: $j-c;
    align-items: $a-items;

    @if $dir !=false {
        flex-direction: $dir;
    }
}

@mixin flex-bet {
    @include flex("bet", "cen");
}

@mixin flex-colcen {
    @include flex("cen", "cen", "col");
}

@mixin flex-colbet {
    @include flex("bet", "cen", "col");
}

// ==========================================
//* 🚀 The Magic Grid System (Smart & Auto-Responsive)
// ==========================================

@mixin grid($cols-or-width, $gap: 20px) {
    display: grid;
    gap: $gap;

    @if type-of($cols-or-width)=='number' and unitless($cols-or-width) {
        grid-template-columns: repeat($cols-or-width, 1fr);
    }

    @else {
        grid-template-columns: repeat(auto-fit, minmax($cols-or-width, 1fr));
    }
}

@mixin grid-cen {
    display: grid;
    place-items: center;
}

@mixin bg-caver($img, $bg-cen: center) {
    background-image: $img;
    background-color: $mincolor;
    background-size: cover;
    background-repeat: no-repeat;
    background-position: $bg-cen;
}

@mixin overlay () {
    position: absolute;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
}

@mixin size($width, $height: $width) {
    width: $width;
    height: $height;
}

@mixin circle($width, $height: $width) {
    width: $width;
    height: $height;
    border-radius: 50%;
}

@mixin cut-text($max-width: 100%) {
    max-width: $max-width;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
}

// ==========================================
//* (Unified shortcut for both Lighten & Darken)
// ==========================================

@function color($color, $amount) {
    @return color.adjust($color, $lightness: $amount);
}

@mixin fa-base {
    display: inline-block;
    font-style: normal;
    font-variant: normal;
    text-rendering: auto;
    line-height: 1;
    -webkit-font-smoothing: antialiased;
}

@mixin font-free {
    @include fa-base;
    font-family: $font-free;
    font-weight: $fa-free;
}

@mixin font-brands {
    @include fa-base;
    font-family: $font-brands;
    font-weight: $fa-brands;
}
'@
    # Global (Reset)
    $globalContent = @'
@use './variables' as *;
@use './mixins' as *;

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    background-color: $dark-color;
    color: $light-color;
}

a {
    text-decoration: none;
}

ul {
    list-style: none;
}

img,
svg,
video,
canvas,
audio {
    display: block;
}

.container-s {
    @include container-s();
}
'@

    $buttonsContent = @'
//! OLD WAY: No import needed
//* NEW WAY: We must import the built-in color module first
@use "sass:color";

@use '../helpers/variables' as *;
@use '../helpers/mixins' as *;

// ==========================================
//* Method 1: Using Custom Mediator Functions
// ==========================================

.btn-dark {
    background-color: $mincolor;

    &:hover {
        //! OLD WAY: background-color: darken($mincolor, 10%);

        //* Negative value (-) to make the color darker
        background-color: color($mincolor, -10%);

    }
}

.btn-light {
    background-color: $mincolor;

    &:hover {
        //! OLD WAY: background-color: lighten($mincolor, 10%);

        //* Positive value (+) to make the color lighter
        background-color: color($mincolor, 15%);

    }
}
'@


    $fileContents = @{
        "_variables.scss" = $variablesContent
        "_mixins.scss"    = $mixinsContent
        "_global.scss"    = $globalContent
        "_buttons.scss"   = $buttonsContent
    }

    $scssBase = ".\scss"
    $scssStructure = @{
        "components" = @("_buttons.scss", "_product.scss", "_testimonial.scss")
        "helpers"    = @("_global.scss", "_mixins.scss", "_variables.scss")
        "layout"     = @("_footer.scss", "_header.scss")
        "pages"      = @("_index.scss")
    }

    foreach ($folder in $scssStructure.Keys) {
        $path = Join-Path $scssBase $folder
        if (-not (Test-Path $path)) { New-Item -ItemType Directory -Path $path -Force | Out-Null }
    
        foreach ($file in $scssStructure[$folder]) {
            $filePath = Join-Path $path $file
        
            if ($fileContents.ContainsKey($file)) {
                Set-Content -Path $filePath -Value $fileContents[$file] -Encoding UTF8
            }
            else {
                Set-Content -Path $filePath -Value "// $file content" -Encoding UTF8
            }
        }
    }

    $styleContent = @"
// Helpers
@use './helpers/variables';
@use './helpers/mixins';
@use './helpers/global';

// Layout
@use './layout/header';
@use './layout/footer';

// Components
@use './components/buttons';
@use './components/product';
@use './components/testimonial';

// Pages
@use './pages/index';
"@
    Set-Content -Path "$scssBase\style.scss" -Value $styleContent -Encoding UTF8
    $lblStatus.Text = if ($script:isEnglish) { "Setup Complete!" } else { "تم التجهيز بنجاح!" }
    $progressBar.Value = 100
    $mainForm.Refresh()
    Start-Sleep -Seconds 1
    $successMsgScss = if ($script:isEnglish) { "SULAIMAN SHO | SCSS environment is ready. Happy coding!" } else { "SULAIMAN SHO | بيئة SCSS جاهزة الآن. برمجة ممتعة!" }
    Show-SuccessDialog $successMsgScss
    if (Get-Command code -ErrorAction SilentlyContinue) {
        Start-Process code -ArgumentList "." -WindowStyle Hidden
    }
}

function Start-TailwindSetup {
    $confirmMsg = if ($script:isEnglish) { "Installing Tailwind workspace... Click OK to continue. Fill the waiting time with the remembrance of Allah." } else { "جاري تثبيت بيئة العمل… اضغط موافق للمتابعة، واملأ وقت الانتظار بذكر الله واستغفر الله، ففيهما أجر عظيم" }
    $msgResult = Show-ConfirmDialog $confirmMsg
    if ($msgResult -ne "OK") {
        $cancelMsg = if ($script:isEnglish) { "Process cancelled as requested.`nGreetings, SULAIMAN SHO" } else { "تم إلغاء العملية بناء على طلبك`nتحياتي لك SULAIMAN SHO" }
        Show-InfoDialog $cancelMsg
        return
    }
    Set-ExecutionPolicy Unrestricted -Scope CurrentUser
    npm init -y
    # محطة 1: تهيئة المشروع
    $msg = if ($script:isEnglish) { "Initializing Tailwind project..." } else { "جاري تهيئة مشروع Tailwind..." }
    Write-Log $msg
    $progressBar.Value = 10
    $mainForm.Refresh()
    npm pkg delete scripts.test
    npm pkg set scripts.build="npx @tailwindcss/cli -i ./src/input.css -o ./dist/assets/css/style.css"
    npm pkg set scripts.watch="npx @tailwindcss/cli -i ./src/input.css -o ./dist/assets/css/style.css --watch"
    # محطة 2: تحميل مكتبات Tailwind (تستغرق وقتاً)
    $msg = if ($script:isEnglish) { "Downloading Tailwind CSS libraries..." } else { "جاري تحميل مكتبات Tailwind CSS..." }
    Write-Log $msg
    $progressBar.Value = 40
    $mainForm.Refresh()
    npm install -D tailwindcss @tailwindcss/cli
    # محطة 3: بناء الهيكل والمجلدات
    $msg = if ($script:isEnglish) { "Building project structure..." } else { "جاري بناء هيكل المشروع..." }
    Write-Log $msg
    $progressBar.Value = 70
    $mainForm.Refresh()
    $vscodeDir = ".\.vscode"
    if (-not (Test-Path $vscodeDir)) { New-Item -ItemType Directory -Path $vscodeDir | Out-Null }
    $tasksJsonContent = @'
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "Autoplay Tailwind_css",
      "type": "shell",
      "command": "npm run watch",
      "runOptions": { "runOn": "folderOpen" },
      "presentation": { "reveal": "always", "panel": "new", "focus": true },
      "group": "build"
    }
  ]
}
'@
    Set-Content -Path "$vscodeDir\tasks.json" -Value $tasksJsonContent -Encoding UTF8
    $packageJsonContent = @'
{
  "name": "SUALIMAN-SHO-Tailwind_Css",
  "version": "1.0.0",
  "scripts": {
    "build": "npx @tailwindcss/cli -i ./src/input.css -o ./dist/assets/css/style.css",
    "watch": "npx @tailwindcss/cli -i ./src/input.css -o ./dist/assets/css/style.css --watch"
  }
}
'@
    Set-Content -Path ".\package_scripts_Start.json" -Value $packageJsonContent -Encoding UTF8
    # محطة 4: إعداد ملفات CSS و JavaScript
    $msg = if ($script:isEnglish) { "Configuring CSS and JS files..." } else { "جاري إعداد ملفات التنسيق والبرمجة..." }
    Write-Log $msg
    $progressBar.Value = 85
    $mainForm.Refresh()
    New-Item -ItemType File -Path ".\tailwind.config.js" -Force | Out-Null
    New-Item -ItemType File -Path ".\.gitignore" -Force | Out-Null
    $srcDir = ".\src"
    if (-not (Test-Path $srcDir)) {
        New-Item -ItemType Directory -Path $srcDir | Out-Null
    }
    $inputContent = @'
@import "tailwindcss";
@custom-variant dark (&:where(.dark, .dark *));
@theme {
  --breakpoint-*: initial;
  --breakpoint-xs: 400px;
  --breakpoint-sm: 550px;
  --breakpoint-md: 750px;
  --breakpoint-lg: 992px;
  --breakpoint-xl: 1200px;
  --breakpoint-2xl: 1536px;
  --breakpoint-3xl: 1792px;
  --breakpoint-4xl: 2036px;
  --breakpoint-5xl: 2300px;
}
'@
    Set-Content -Path "$srcDir\input.css" -Value $inputContent  -Encoding UTF8
    $assetsBase = ".\dist\assets"
    $assetDirs = @("$assetsBase\js", "$assetsBase\css", "$assetsBase\images", "$assetsBase\svg")
    foreach ($dir in $assetDirs) {
        if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    }
    $scriptJsContent = @'
if (localStorage.getItem('color-theme') === 'dark' || (!('color-theme' in localStorage) && window.matchMedia('(prefers-color-scheme: dark)').matches)) {
    document.documentElement.classList.add('dark');
} else {
    document.documentElement.classList.remove('dark')
}
var themeToggleDarkIcon = document.getElementById('theme-toggle-dark-icon');
var themeToggleLightIcon = document.getElementById('theme-toggle-light-icon');
if (localStorage.getItem('color-theme') === 'dark' || (!('color-theme' in localStorage) && window.matchMedia('(prefers-color-scheme: dark)').matches)) {
    themeToggleLightIcon.classList.remove('hidden');
} else {
    themeToggleDarkIcon.classList.remove('hidden');
}
var themeToggleBtn = document.getElementById('theme-toggle');
themeToggleBtn.addEventListener('click', function () {
    themeToggleDarkIcon.classList.toggle('hidden');
    themeToggleLightIcon.classList.toggle('hidden');
    if (localStorage.getItem('color-theme')) {
        if (localStorage.getItem('color-theme') === 'light') {
            document.documentElement.classList.add('dark');
            localStorage.setItem('color-theme', 'dark');
        } else {
            document.documentElement.classList.remove('dark');
            localStorage.setItem('color-theme', 'light');
        }
    } else {
        if (document.documentElement.classList.contains('dark')) {
            document.documentElement.classList.remove('dark');
            localStorage.setItem('color-theme', 'light');
        } else {
            document.documentElement.classList.add('dark');
            localStorage.setItem('color-theme', 'dark');
        }
    }
});
'@
    Set-Content -Path "$assetsBase\js\script.js" -Value $scriptJsContent -Encoding UTF8
    New-Item -ItemType File -Path "$assetsBase\css\style.css" -Force | Out-Null
    # التحقق من اختيار إضافة مكتبة Font Awesome لمشروع Tailwind
    $faLink = ""
    if ($chkFontAwesome.Checked) {
        $faLink = '<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">'
    }
    $indexHtmlContent = @"
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <!-- Page language -->
    <meta http-equiv="Content-Language" content="ar" />
    <!-- Keywords for search engines -->
    <meta name="keywords" content="Sulaiman, Web Developer, Programming, JavaScript, HTML, CSS, Sass" />
    <!-- Author name -->
    <meta name="author" content="Sulaiman Sho" />
    <!-- Open Graph: title -->
    <meta property="og:title" content="Sulaiman Website" />
    <!-- Open Graph: description -->
    <meta property="og:description" content="Personal website for a creative web developer." />
    <!-- Open Graph: site URL -->
    <meta property="og:url" content="https://sulaiman.com" />
    <!-- Open Graph: type of content -->
    <meta property="og:type" content="website" />
    <!-- Open Graph: image -->
    <meta property="og:image" content="https://sulaiman.com/assets/images/logo.webp" />
    <title>SULAIMAN SHO - New Project</title>
    <link rel="icon" href="assets/images/logo.png">
    $faLink
    <link href="https://cdn.jsdelivr.net/npm/flowbite@4.0.1/dist/flowbite.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="assets/css/style.css">
</head>

<body class="bg-white dark:bg-gray-900 text-gray-900 dark:text-white transition-colors duration-200">
    <div class="p-8">
        <h3 class="mb-4 text-xl font-bold">Welcome This tool was created by SULAIMAN SHO - enjoy your new project</h3>
        <button id="theme-toggle" type="button"
            class="text-gray-500 dark:text-gray-400 hover:bg-gray-100 dark:hover:bg-gray-700 focus:outline-none focus:ring-4 focus:ring-gray-200 dark:focus:ring-gray-700 rounded-lg text-sm p-2.5">
            <svg id="theme-toggle-dark-icon" class="hidden w-5 h-5" fill="currentColor" viewBox="0 0 20 20"
                xmlns="http://www.w3.org/2000/svg">
                <path d="M17.293 13.293A8 8 0 016.707 2.707a8.001 8.001 0 1010.586 10.586z"></path>
            </svg>
            <svg id="theme-toggle-light-icon" class="hidden w-5 h-5" fill="currentColor" viewBox="0 0 20 20"
                xmlns="http://www.w3.org/2000/svg">
                <path
                    d="M10 2a1 1 0 011 1v1a1 1 0 11-2 0V3a1 1 0 011-1zm4 8a4 4 0 11-8 0 4 4 0 018 0zm-.464 4.95l.707.707a1 1 0 001.414-1.414l-.707-.707a1 1 0 00-1.414 1.414zm2.12-10.607a1 1 0 010 1.414l-.706.707a1 1 0 11-1.414-1.414l.707-.707a1 1 0 011.414 0zM17 11a1 1 0 100-2h-1a1 1 0 100 2h1zm-7 4a1 1 0 011 1v1a1 1 0 11-2 0v-1a1 1 0 011-1zM5.05 6.464A1 1 0 106.465 5.05l-.708-.707a1 1 0 00-1.414 1.414l.707.707zm1.414 8.486l-.707.707a1 1 0 01-1.414-1.414l.707-.707a1 1 0 011.414 1.414zM4 11a1 1 0 100-2H3a1 1 0 000 2h1z"
                    fill-rule="evenodd" clip-rule="evenodd"></path>
            </svg>
        </button>
    </div>
    <!-- JavaScript Link -->
    <script src="https://cdn.jsdelivr.net/npm/flowbite@4.0.1/dist/flowbite.min.js"></script>
    <script src="assets/js/script.js"></script>
</body>

</html>
"@
    Set-Content -Path ".\dist\index.html" -Value $indexHtmlContent -Encoding UTF8
    # أضف الكود الجديد هنا: تحميل أداة GitSync لمشروع Tailwind
    if ($chkGitTool.Checked) {
        $lblStatus.Text = if ($script:isEnglish) { "Downloading GitSync Tool..." } else { "جاري تحميل أداة GitSync..." }
        $mainForm.Refresh()
        $url = "https://github.com/SULAIMAN-SHO/Git-Github-Push/releases/download/v1.0.0.2/GitSyns.exe"
        try {
            # تحميل الملف من الرابط وحفظه في مجلد dist ليكون جاهزاً مع المشروع
            Invoke-WebRequest -Uri $url -OutFile ".\dist\GitSync.exe" -ErrorAction Stop | Out-Null
        }
        catch {
            [System.Windows.Forms.MessageBox]::Show("فشل تحميل أداة GitSync. تأكد من اتصال الإنترنت.", "Error", "OK", "Error")
        }
    }
    # نهاية الكود الجديد
    # محطة 5: اكتمال العملية
    $msg = if ($script:isEnglish) { "Tailwind Environment Ready!" } else { "بيئة Tailwind جاهزة الآن!" }
    Write-Log $msg
    $progressBar.Value = 100
    $mainForm.Refresh()
    Start-Sleep -Seconds 1 # انتظار بسيط ليرى المستخدم اكتمال الشريط
    $successMsgTailwind = if ($script:isEnglish) { "SULAIMAN SHO | Tailwind environment is ready. Happy coding!" } else { "بيئة تالويند جاهزة الآن. برمجة ممتعة | SULAIMAN SHO" }

    Show-SuccessDialog $successMsgTailwind
    if (Get-Command code -ErrorAction SilentlyContinue) {
        Start-Process code -ArgumentList "." -WindowStyle Hidden
    }
}
$btnStart.Add_Click({
        # التحقق من وجود Node.js
        if (-not (Test-NodeJS)) {
            Show-NodeJsDialog
            return
        }
        $btnStart.Enabled = $false 
        $btnStart.Text = if ($script:isEnglish) { "Installing..." } else { "جاري التثبيت..." }
        # إخفاء زر البدء وإظهار شريط التحميل
        $btnStart.Visible = $true
        $progressBar.Visible = $true
        $lblStatus.Visible = $true
        $txtLog.Visible = $true
        $msg = if ($script:isEnglish) { "Starting installation process..." } else { "بدء عملية التثبيت..." }
        Write-Log $msg
        $mainForm.Refresh() # تحديث واجهة البرنامج فوراً
        if ($rdoScss.Checked) {
            Start-ScssSetup
        }
        elseif ($rdoTailwind.Checked) {
            Start-TailwindSetup
        }
        $mainForm.Close()
    })

$btnLangToggle.Add_Click({
        # أضف الكود الجديد هنا (تغيير اتجاه النصوص فقط بدلاً من النافذة بأكملها)
        if ($script:isEnglish -eq $false) {
            # استبدل محتوى زر تغيير اللغة بالكامل بهذا الكود ليتضمن النصوص الجديدة
            $script:isEnglish = $true
            $btnLangToggle.Text = "AR"
            $lblBodyTitle.Text = "Choose the environment you want to create:"
            $rdoScss.Text = "SCSS Workspace"
            $rdoTailwind.Text = "Tailwind CSS Workspace"
            $chkFontAwesome.Text = "Install Font Awesome (Icons Library)"
            $chkGitTool.Text = "Download GitSync Tool (for GitHub upload)"
            $btnStart.Text = "Install Workspace"
        
            # ترجمة الكلمات الجديدة للإنجليزية
            $lblLogTitle.Text = " System Log "
            $lblFooter.Text = "- Remember Allah -"
            $btnSelectFolder.Text = "Change Path"
            $toolTip.SetToolTip($btnCloseApp, "Close App")
            $toolTip.SetToolTip($btnMinimizeApp, "Minimize Window")
            $toolTip.SetToolTip($btnLangToggle, "Change Language")
            # توجيه النصوص لليسار (للغة الإنجليزية)
            $lblBodyTitle.RightToLeft = "No"
            $pnlOptions.RightToLeft = "No"
            $chkFontAwesome.RightToLeft = "No"
            $chkGitTool.RightToLeft = "No"
            $lblLogTitle.RightToLeft = "No"
            # أضف الكود الجديد هنا (لجعل محاذاة عنوان السجل لليسار في الإنجليزية)
            $lblLogTitle.TextAlign = "MiddleLeft"
        }
        else {
            $script:isEnglish = $false
            $btnLangToggle.Text = "EN"
            $lblBodyTitle.Text = "اختر بيئة العمل التي تريد إنشاءها:"
            $rdoScss.Text = "بيئة عمل SCSS"
            $rdoTailwind.Text = "بيئة عمل Tailwind CSS"
            $chkFontAwesome.Text = "تثبيت مكتبة Font Awesome (للأيقونات)"
            $chkGitTool.Text = "تحميل أداة GitSync (لرفع المشروع على Github)"
            $btnStart.Text = "تثبيت بيئة العمل"
        
            # إعادة الكلمات الجديدة للعربية (كما كتبتها أنت)
            $lblLogTitle.Text = "LOG سجل العمليات"
            $lblFooter.Text = "- اذكر الله يذكرك -"
            $btnSelectFolder.Text = "تغيير المجلد"
            $toolTip.SetToolTip($btnCloseApp, "إغلاق البرنامج")
            $toolTip.SetToolTip($btnMinimizeApp, "تصغير النافذة")
            $toolTip.SetToolTip($btnLangToggle, "تغيير لغة الواجهة")
            # توجيه النصوص لليمين (للغة العربية)
            $lblBodyTitle.RightToLeft = "Yes"
            $pnlOptions.RightToLeft = "Yes"
            $chkFontAwesome.RightToLeft = "Yes"
            $chkGitTool.RightToLeft = "Yes"
            $lblLogTitle.RightToLeft = "No"
            # أضف الكود الجديد هنا (لإعادة محاذاة عنوان السجل لليمين في العربية)
            $lblLogTitle.TextAlign = "MiddleRight"
        }
        $mainForm.Refresh()
        $mainForm.PerformLayout()
    })
$mainForm.Add_Load({
        $WS_MINIMIZEBOX = 0x20000
        $GWL_STYLE = -16
        $currentStyle = [Win32]::GetWindowLong($mainForm.Handle, $GWL_STYLE)
        [Win32]::SetWindowLong($mainForm.Handle, $GWL_STYLE, ($currentStyle -bor $WS_MINIMIZEBOX))
    })
$script:isEnglish = $false
$btnLangToggle.Text = "EN"
$lblBodyTitle.Text = "اختر بيئة العمل التي تريد إنشاءها:"
$rdoScss.Text = "بيئة عمل SCSS"
$rdoTailwind.Text = "بيئة عمل Tailwind CSS"
$chkFontAwesome.Text = "تثبيت مكتبة Font Awesome (للأيقونات)"
$chkGitTool.Text = "تحميل أداة GitSync (لرفع المشروع على Github)"
$btnStart.Text = "تثبيت بيئة العمل"
$lblBodyTitle.RightToLeft = "Yes"
$pnlOptions.RightToLeft = "Yes"
$chkFontAwesome.RightToLeft = "Yes"
$chkGitTool.RightToLeft = "Yes"
$lblLogTitle.RightToLeft = "No"
$mainForm.ShowDialog() | Out-Null