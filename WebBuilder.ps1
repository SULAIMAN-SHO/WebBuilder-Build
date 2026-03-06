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
function Start-ScssSetup {
    $msgResult = [System.Windows.Forms.MessageBox]::Show("جاري تثبيت بيئة العمل… اضغط موافق للمتابعة، واملأ وقت الانتظار بذكر الله واستغفر الله، ففيهما أجر عظيم", "SULAIMAN SHO | WebDev Builder", "OKCancel", "Information", "Button1", "RightAlign")
    if ($msgResult -ne "OK") {
        return # نستخدم return بدلاً من exit لكي لا يغلق البرنامج الأساسي
    }

    npm init -y | Out-Null
    npm pkg delete scripts.test | Out-Null
    npm pkg set scripts.sass="sass --watch scss/style.scss:assets/css/style.css" | Out-Null
    npm install sass --silent --no-fund --no-audit | Out-Null
    $vscodeDir = ".\.vscode"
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
    New-Item -ItemType File -Path "$assetsBase\js\script.js" -Force | Out-Null
    
    $indexHtmlContent = @'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<meta http-equiv="Content-Language" content="ar"/>
<meta name="keywords" content="Sulaiman, Web Developer, Programming, JavaScript, HTML, CSS, Sass"/>
<meta name="author" content="Sulaiman Sho"/>
<meta property="og:title" content="Sulaiman Website"/>
<meta property="og:description" content="Personal website for a creative web developer."/>
<meta property="og:url" content="https://sulaiman.com"/>
<meta property="og:type" content="website"/>
<meta property="og:image" content="https://sulaiman.com/assets/imges/logo.webp"/>
<title>SULAIMAN SHO - New Project</title>
<link rel="icon" href="assets/images/logo.png">
<link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
<h3>Welcome This tool was created by SULAIMAN SHO - enjoy your new project</h3>
<script src="assets/js/script.js"></script>
</body>
</html>
'@
    Set-Content -Path ".\index.html" -Value $indexHtmlContent -Encoding UTF8
    
    $variablesContent = @'
$dark-color:
$light-color: white;
$mincolor:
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
    
    # إظهار رسالة النجاح الاحترافية عند الانتهاء
    Show-SuccessDialog "`nSULAIMAN SHO تم تجهيز بيئة العمل تحياتي لكم"
}


function Start-TailwindSetup {
    $msgResult = [System.Windows.Forms.MessageBox]::Show("جاري تثبيت بيئة العمل… اضغط موافق للمتابعة، واملأ وقت الانتظار بذكر الله واستغفر الله، ففيهما أجر عظيم", "SULAIMAN SHO | WebDev Builder", "OKCancel", "Information", "Button1", "RightAlign")

    if ($msgResult -ne "OK") { 
        Write-Host " SULAIMAN SHO تم إلغاء العملية بناء على طلبك تحياتي لك " -ForegroundColor Yellow
        return 
    }

    npm init -y
    npm pkg delete scripts.test
    npm pkg set scripts.build="npx @tailwindcss/cli -i ./src/input.css -o ./dist/assets/css/style.css"
    npm pkg set scripts.watch="npx @tailwindcss/cli -i ./src/input.css -o ./dist/assets/css/style.css --watch"
    npm install -D tailwindcss @tailwindcss/cli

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
  --breakpoint-xs:400px;
  --breakpoint-sm:550px;
  --breakpoint-md:750px;
  --breakpoint-lg:992px;
  --breakpoint-xl:1200px;
  --breakpoint-2xl:1536px;
  --breakpoint-3xl:1792px;
  --breakpoint-4xl:2036px;
  --breakpoint-5xl:2300px;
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

    themeToggleBtn.addEventListener('click', function() {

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

    $indexHtmlContent = @'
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
    <meta property="og:image" content="https://sulaiman.com/assets/imges/logo.webp"/>
    <title>SULAIMAN SHO - New Project</title>
    <link rel="icon" href="assets/images/logo.png">
    <link href="https://cdn.jsdelivr.net/npm/flowbite@4.0.1/dist/flowbite.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body class="bg-white dark:bg-gray-900 text-gray-900 dark:text-white transition-colors duration-200">

    <div class="p-8">
        <h3 class="mb-4 text-xl font-bold">Welcome This tool was created by SULAIMAN SHO - enjoy your new project</h3>

        <button id="theme-toggle" type="button" class="text-gray-500 dark:text-gray-400 hover:bg-gray-100 dark:hover:bg-gray-700 focus:outline-none focus:ring-4 focus:ring-gray-200 dark:focus:ring-gray-700 rounded-lg text-sm p-2.5">
            <svg id="theme-toggle-dark-icon" class="hidden w-5 h-5" fill="currentColor" viewBox="0 0 20 20" xmlns="http://www.w3.org/2000/svg"><path d="M17.293 13.293A8 8 0 016.707 2.707a8.001 8.001 0 1010.586 10.586z"></path></svg>
            <svg id="theme-toggle-light-icon" class="hidden w-5 h-5" fill="currentColor" viewBox="0 0 20 20" xmlns="http://www.w3.org/2000/svg"><path d="M10 2a1 1 0 011 1v1a1 1 0 11-2 0V3a1 1 0 011-1zm4 8a4 4 0 11-8 0 4 4 0 018 0zm-.464 4.95l.707.707a1 1 0 001.414-1.414l-.707-.707a1 1 0 00-1.414 1.414zm2.12-10.607a1 1 0 010 1.414l-.706.707a1 1 0 11-1.414-1.414l.707-.707a1 1 0 011.414 0zM17 11a1 1 0 100-2h-1a1 1 0 100 2h1zm-7 4a1 1 0 011 1v1a1 1 0 11-2 0v-1a1 1 0 011-1zM5.05 6.464A1 1 0 106.465 5.05l-.708-.707a1 1 0 00-1.414 1.414l.707.707zm1.414 8.486l-.707.707a1 1 0 01-1.414-1.414l.707-.707a1 1 0 011.414 1.414zM4 11a1 1 0 100-2H3a1 1 0 000 2h1z" fill-rule="evenodd" clip-rule="evenodd"></path></svg>
        </button>
    </div>

    <!-- JavaScript Link -->
    <script src="https://cdn.jsdelivr.net/npm/flowbite@4.0.1/dist/flowbite.min.js"></script>
    <script src="assets/js/script.js"></script>
</body>
</html>
'@
    Set-Content -Path ".\dist\index.html" -Value $indexHtmlContent -Encoding UTF8
    Show-SuccessDialog "`nSULAIMAN SHO تم تجهيز بيئة العمل تحياتي لكم"
}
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