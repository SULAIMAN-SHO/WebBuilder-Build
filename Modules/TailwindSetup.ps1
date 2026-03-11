function Start-TailwindSetup {
    $confirmMsg = if ($script:isEnglish) { "Installing Tailwind workspace... Click OK to continue. Fill the waiting time with the remembrance of Allah." } else { "جاري تثبيت بيئة العمل… اضغط موافق للمتابعة، واملأ وقت الانتظار بذكر الله واستغفر الله، ففيهما أجر عظيم" }
    $msgResult = Show-ConfirmDialog $confirmMsg
    if ($msgResult -ne "OK") {
        $cancelMsg = if ($script:isEnglish) { "Process cancelled as requested.`nGreetings, SULAIMAN SHO" } else { "تم إلغاء العملية بناء على طلبك`nتحياتي لك SULAIMAN SHO" }
        Show-InfoDialog $cancelMsg
        return
    }
    Set-ExecutionPolicy Unrestricted -Scope CurrentUser
    npm init -y | Out-Null
    $msg = if ($script:isEnglish) { "Initializing Tailwind project..." } else { "جاري تهيئة مشروع Tailwind..." }
    Write-Log $msg
    $progressBar.Value = 10
    $mainForm.Refresh()
    npm pkg delete scripts.test | Out-Null
    npm pkg set scripts.build="npx @tailwindcss/cli -i ./src/input.css -o ./dist/assets/css/style.css" | Out-Null
    npm pkg set scripts.watch="npx @tailwindcss/cli -i ./src/input.css -o ./dist/assets/css/style.css --watch" | Out-Null
    $msg = if ($script:isEnglish) { "Downloading Tailwind CSS libraries..." } else { "جاري تحميل مكتبات Tailwind CSS..." }
    Write-Log $msg
    $progressBar.Value = 40
    $mainForm.Refresh()
    npm install -D tailwindcss @tailwindcss/cli --silent --no-fund --no-audit | Out-Null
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
    $msg = if ($script:isEnglish) { "Tailwind Environment Ready!" } else { "بيئة Tailwind جاهزة الآن!" }
    Write-Log $msg
    $progressBar.Value = 100
    $mainForm.Refresh()
    Start-Sleep -Seconds 1 
    $successMsgTailwind = if ($script:isEnglish) { "SULAIMAN SHO | Tailwind environment is ready. Happy coding!" } else { "SULAIMAN SHO | بيئة تالويند جاهزة الآن. برمجة ممتعة!" }

    Show-SuccessDialog $successMsgTailwind
    if (Get-Command code -ErrorAction SilentlyContinue) {
        Start-Process code -ArgumentList "."
    }
}