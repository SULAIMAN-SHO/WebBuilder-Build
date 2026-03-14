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