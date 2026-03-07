Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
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
$mainForm = New-Object System.Windows.Forms.Form
$mainForm.Text = "SULAIMAN SHO | WebDev Builder"
$mainForm.Size = New-Object System.Drawing.Size(450, 350)
$mainForm.StartPosition = "CenterScreen"
$mainForm.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#282828")
$mainForm.RightToLeft = "Yes"
$mainForm.FormBorderStyle = "None"
try {
    $exePath = [System.Diagnostics.Process]::GetCurrentProcess().MainModule.FileName
    $mainForm.Icon = [System.Drawing.Icon]::ExtractAssociatedIcon($exePath)
}
catch { }
$mainForm.add_Paint({
        param($sender, $e)
        $rect = $sender.ClientRectangle
        $rect.Width -= 1; $rect.Height -= 1
        $customPen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml("#3E3E3E"), 1)
        $e.Graphics.DrawRectangle($customPen, $rect)
    })
$pnlMainHeader = New-Object System.Windows.Forms.Panel
$pnlMainHeader.SetBounds(1, 1, 448, 35)
$pnlMainHeader.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#2D2D2D")
$mainForm.Controls.Add($pnlMainHeader)
$lblMainTitle = New-Object System.Windows.Forms.Label
$lblMainTitle.Text = "SULAIMAN SHO | WebDev Builder"
$lblMainTitle.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#d4d4d4")
$lblMainTitle.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
$lblMainTitle.TextAlign = "MiddleCenter"
$lblMainTitle.Dock = "Fill"
$pnlMainHeader.Controls.Add($lblMainTitle)
$btnCloseApp = New-Object System.Windows.Forms.Label
$btnCloseApp.Text = "✕"
$btnCloseApp.SetBounds(415, 5, 25, 25)
$btnCloseApp.ForeColor = [System.Drawing.Color]::White
$btnCloseApp.Cursor = "Hand"
$btnCloseApp.TextAlign = "MiddleCenter"
$btnCloseApp.Add_Click({
        for ($i = 1; $i -ge 0; $i -= 0.05) {
            $mainForm.Opacity = $i
            Start-Sleep -Milliseconds 10
        }
        $mainForm.Close()
    })
$btnCloseApp.Add_MouseEnter({ $btnCloseApp.ForeColor = [System.Drawing.Color]::Red })
$btnCloseApp.Add_MouseLeave({ $btnCloseApp.ForeColor = [System.Drawing.Color]::White })
$pnlMainHeader.Controls.Add($btnCloseApp)
$btnCloseApp.BringToFront()
$btnMinimizeApp = New-Object System.Windows.Forms.Label
$btnMinimizeApp.Text = "—"
$btnMinimizeApp.SetBounds(385, 5, 25, 25)
$btnMinimizeApp.ForeColor = [System.Drawing.Color]::White
$btnMinimizeApp.Cursor = "Hand"
$btnMinimizeApp.TextAlign = "MiddleCenter"
$btnMinimizeApp.Add_Click({ $mainForm.WindowState = 'Minimized' })
$btnMinimizeApp.Add_MouseEnter({ $btnMinimizeApp.ForeColor = [System.Drawing.Color]::LightGray })
$btnMinimizeApp.Add_MouseLeave({ $btnMinimizeApp.ForeColor = [System.Drawing.Color]::White })
$pnlMainHeader.Controls.Add($btnMinimizeApp)
$btnMinimizeApp.BringToFront()
$script:mouseDown = $false
$script:dragOffset = New-Object System.Drawing.Point
$OnMouseDown = {
    param($sender, $e)
    $script:mouseDown = $true
    $globalMousePos = [System.Windows.Forms.Cursor]::Position
    $script:dragOffset = New-Object System.Drawing.Point(($globalMousePos.X - $mainForm.Location.X), ($globalMousePos.Y - $mainForm.Location.Y))
}
$OnMouseMove = {
    param($sender, $e)
    if ($script:mouseDown) {
        $currentMousePos = [System.Windows.Forms.Cursor]::Position
        $mainForm.Location = New-Object System.Drawing.Point(($currentMousePos.X - $script:dragOffset.X), ($currentMousePos.Y - $script:dragOffset.Y))
    }
}
$OnMouseUp = { $script:mouseDown = $false }
$pnlMainHeader.Add_MouseDown($OnMouseDown); $pnlMainHeader.Add_MouseMove($OnMouseMove); $pnlMainHeader.Add_MouseUp($OnMouseUp)
$lblMainTitle.Add_MouseDown($OnMouseDown); $lblMainTitle.Add_MouseMove($OnMouseMove); $lblMainTitle.Add_MouseUp($OnMouseUp)
$picIcon = New-Object System.Windows.Forms.PictureBox
$picIcon.SetBounds(10, 7, 20, 20)
$picIcon.SizeMode = "Zoom"
try {
    $picIcon.Image = [System.Drawing.Icon]::ExtractAssociatedIcon($exePath).ToBitmap()
}
catch { }
$pnlMainHeader.Controls.Add($picIcon)
$picIcon.BringToFront()
$picIcon.Add_MouseDown($OnMouseDown)
$picIcon.Add_MouseMove($OnMouseMove)
$picIcon.Add_MouseUp($OnMouseUp)
$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Text = "اختر بيئة العمل التي تريد إنشاءها:"
$lblTitle.ForeColor = [System.Drawing.Color]::White
$lblTitle.Font = New-Object System.Drawing.Font("Segoe UI", 12, [System.Drawing.FontStyle]::Bold)
$lblTitle.SetBounds(20, 50, 400, 30)
$mainForm.Controls.Add($lblTitle)
$pnlOptions = New-Object System.Windows.Forms.Panel
$pnlOptions.SetBounds(20, 80, 400, 100)
$mainForm.Controls.Add($pnlOptions)
$rdoScss = New-Object System.Windows.Forms.RadioButton
$rdoScss.Text = "بيئة عمل SCSS"
$rdoScss.ForeColor = [System.Drawing.Color]::White
$rdoScss.Font = New-Object System.Drawing.Font("Segoe UI", 11)
$rdoScss.SetBounds(10, 10, 380, 30)
$rdoScss.Checked = $true
$pnlOptions.Controls.Add($rdoScss)
$rdoTailwind = New-Object System.Windows.Forms.RadioButton
$rdoTailwind.Text = "بيئة عمل Tailwind CSS"
$rdoTailwind.ForeColor = [System.Drawing.Color]::White
$rdoTailwind.Font = New-Object System.Drawing.Font("Segoe UI", 11)
$rdoTailwind.SetBounds(10, 50, 380, 30)
$pnlOptions.Controls.Add($rdoTailwind)
$btnStart = New-Object System.Windows.Forms.Button
$btnStart.Text = "تثبيت بيئة العمل"
$btnStart.SetBounds(125, 220, 200, 45)
$btnStart.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#4CAF50")
$btnStart.ForeColor = [System.Drawing.Color]::White
$btnStart.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
$btnStart.FlatStyle = "Flat"
$btnStart.Cursor = "Hand"
function Show-SuccessDialog {
    param([string]$Message)
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.FormBorderStyle = "None"
    $dlg.Size = New-Object System.Drawing.Size(400, 260)
    $dlg.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#222222")
    $dlg.StartPosition = "CenterScreen"
    try {
        $exe = [System.Diagnostics.Process]::GetCurrentProcess().MainModule.FileName
        $dlg.Icon = [System.Drawing.Icon]::ExtractAssociatedIcon($exe)
    }
    catch { }
    $pnlHeader = New-Object System.Windows.Forms.Panel
    $pnlHeader.SetBounds(0, 0, 400, 35)
    $pnlHeader.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#2D2D2D")
    $dlg.Controls.Add($pnlHeader)
    $lblTitle = New-Object System.Windows.Forms.Label
    $lblTitle.Text = "SULAIMAN SHO | WebDev Builder"
    $lblTitle.ForeColor = [System.Drawing.Color]::White
    $lblTitle.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $lblTitle.TextAlign = "MiddleCenter"
    $lblTitle.Dock = "Fill"
    $pnlHeader.Controls.Add($lblTitle)
    $script:dlgMouseDown = $false
    $script:dlgDragOffset = New-Object System.Drawing.Point
    $dlgOnMouseDown = {
        param($sender, $e)
        $script:dlgMouseDown = $true
        $globalMousePos = [System.Windows.Forms.Cursor]::Position
        $script:dlgDragOffset = New-Object System.Drawing.Point(($globalMousePos.X - $dlg.Location.X), ($globalMousePos.Y - $dlg.Location.Y))
    }
    $dlgOnMouseMove = {
        param($sender, $e)
        if ($script:dlgMouseDown) {
            $currentMousePos = [System.Windows.Forms.Cursor]::Position
            $dlg.Location = New-Object System.Drawing.Point(($currentMousePos.X - $script:dlgDragOffset.X), ($currentMousePos.Y - $script:dlgDragOffset.Y))
        }
    }
    $dlgOnMouseUp = { $script:dlgMouseDown = $false }
    $pnlHeader.Add_MouseDown($dlgOnMouseDown)
    $pnlHeader.Add_MouseMove($dlgOnMouseMove)
    $pnlHeader.Add_MouseUp($dlgOnMouseUp)
    $lblTitle.Add_MouseDown($dlgOnMouseDown)
    $lblTitle.Add_MouseMove($dlgOnMouseMove)
    $lblTitle.Add_MouseUp($dlgOnMouseUp)
    $dlg.add_Paint({
            param($sender, $e)
            $rect = $sender.ClientRectangle
            $rect.Width -= 1; $rect.Height -= 1
            $e.Graphics.DrawRectangle([System.Drawing.Pens]::DimGray, $rect)
        })
    $lblIcon = New-Object System.Windows.Forms.Label
    $lblIcon.Text = "✅"
    $lblIcon.ForeColor = [System.Drawing.Color]::LimeGreen
    $lblIcon.Font = New-Object System.Drawing.Font("Segoe UI", 60)
    $lblIcon.SetBounds(0, 45, 400, 90)
    $lblIcon.TextAlign = "MiddleCenter"
    $dlg.Controls.Add($lblIcon)
    $lblMsg = New-Object System.Windows.Forms.Label
    $lblMsg.Text = $Message
    $lblMsg.ForeColor = [System.Drawing.Color]::White
    $lblMsg.Font = New-Object System.Drawing.Font("Segoe UI", 11, [System.Drawing.FontStyle]::Bold)
    $lblMsg.SetBounds(10, 140, 380, 50)
    $lblMsg.TextAlign = "MiddleCenter"
    $dlg.Controls.Add($lblMsg)
    $btnOk = New-Object System.Windows.Forms.Button
    $btnOk.Text = "موافق"
    $btnOk.SetBounds(140, 200, 120, 35)
    $btnOk.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#4CAF50")
    $btnOk.ForeColor = [System.Drawing.Color]::White
    $btnOk.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $btnOk.FlatStyle = "Flat"
    $btnOk.FlatAppearance.BorderSize = 0
    $btnOk.Cursor = "Hand"
    $btnOk.Add_Click({ $dlg.Close() })
    $dlg.Controls.Add($btnOk)
    $dlg.ShowDialog() | Out-Null
}

. ".\Modules\ScssSetup.ps1"

. ".\Modules\TailwindSetup.ps1"






$btnStart.Add_Click({
        $mainForm.Hide()
        if ($rdoScss.Checked) {
            Start-ScssSetup
        }
        elseif ($rdoTailwind.Checked) {
            Start-TailwindSetup
        }
        $mainForm.Close()
    })
$mainForm.Controls.Add($btnStart)
$mainForm.Add_Load({
        $WS_MINIMIZEBOX = 0x20000
        $GWL_STYLE = -16
        $currentStyle = [Win32]::GetWindowLong($mainForm.Handle, $GWL_STYLE)
        [Win32]::SetWindowLong($mainForm.Handle, $GWL_STYLE, ($currentStyle -bor $WS_MINIMIZEBOX))
    })
$mainForm.ShowDialog() | Out-Null