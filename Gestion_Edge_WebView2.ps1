# ============================================================================
# Asistente de Gestión de Microsoft Edge y WebView2
# ============================================================================

# Script de autoelevación a modo administrador
If (!([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]'Administrator')) {
    Write-Host "No ejecutaste este script como administrador. Este script se autoelevará para ejecutarse como administrador y continuar."
    Start-Sleep 1
    Write-Host " Lanzando en modo administrador..." -f DarkRed
    $pwshexe = (Get-Command 'powershell.exe').Source
    Start-Process $pwshexe -ArgumentList ("-NoProfile -ExecutionPolicy Bypass -File `"{0}`"" -f $PSCommandPath) -Verb RunAs
    Exit
}

# Diccionarios de Idioma
$langES = @{
    "MenuTitle" = "=== SELECCIÓN DE IDIOMA / LANGUAGE SELECTION ==="
    "SelectLang" = "Seleccione idioma (1: Español, 2: English): "
    "Welcome" = "Bienvenido al Asistente de Gestión de Edge/WebView2"
    "Q_Edge" = "¿Desea desinstalar Microsoft Edge? (S/N): "
    "Q_WV2" = "¿Desea desinstalar WebView2? (S/N): "
    "W_WV2" = "ADVERTENCIA: WebView2 es crítico. Si lo desinstala, algunas aplicaciones fallarán. ¿Continuar? (S/N): "
    "Q_Clean" = "¿Desea limpiar tareas programadas, registro y archivos residuales? (S/N): "
    "Q_Reinstall" = "¿Desea REINSTALAR Edge o WebView2 en su lugar? (S/N): "
    "M_Reinstall" = "Seleccione qué reinstalar (1: Edge, 2: WebView2, 3: Ambos): "
    "Uninstalling" = "Desinstalando..."
    "Cleaning" = "Limpiando el sistema y erradicando rastros..."
    "Reinstalling" = "Reinstalando mediante winget..."
    "Done" = "Proceso finalizado."
    "RestartPrompt" = "¿Desea reiniciar el sistema ahora para aplicar los cambios? (S/N): "
}

$langEN = @{
    "MenuTitle" = "=== SELECCIÓN DE IDIOMA / LANGUAGE SELECTION ==="
    "SelectLang" = "Select language (1: Español, 2: English): "
    "Welcome" = "Welcome to the Edge/WebView2 Management Wizard"
    "Q_Edge" = "Do you want to uninstall Microsoft Edge? (Y/N): "
    "Q_WV2" = "Do you want to uninstall WebView2? (Y/N): "
    "W_WV2" = "WARNING: WebView2 is critical. Uninstalling it will break some apps. Continue? (Y/N): "
    "Q_Clean" = "Do you want to clean scheduled tasks, registry and residual files? (Y/N): "
    "Q_Reinstall" = "Do you want to REINSTALL Edge or WebView2 instead? (Y/N): "
    "M_Reinstall" = "Select what to reinstall (1: Edge, 2: WebView2, 3: Both): "
    "Uninstalling" = "Uninstalling..."
    "Cleaning" = "Cleaning the system and eradicating traces..."
    "Reinstalling" = "Reinstalling via winget..."
    "Done" = "Process finished."
    "RestartPrompt" = "Do you want to restart the system now to apply changes? (Y/N): "
}

# Selección de Idioma
Write-Host $langES["MenuTitle"] -ForegroundColor Cyan
$langChoice = Read-Host $langES["SelectLang"]

if ($langChoice -eq "1") { $T = $langES; $Y = "S" }
else { $T = $langEN; $Y = "Y" } # Por defecto en inglés si pulsa cualquier otra cosa

Clear-Host
Write-Host "=========================================" -ForegroundColor Green
Write-Host $T["Welcome"] -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""

# Funciones de Operación 
function Uninstall-Edge {
    Write-Host "$($T["Uninstalling"]) Microsoft Edge..." -ForegroundColor Yellow
    Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force
    $edgePath = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application"
    if (Test-Path $edgePath) {
        $version = Get-ChildItem $edgePath | Sort-Object Name -Descending | Select-Object -First 1
        if ($version) {
            $installer = Join-Path $version.FullName "Installer\setup.exe"
            if (Test-Path $installer) {
                Start-Process $installer -ArgumentList "--uninstall --system-level --verbose-logging --force-uninstall" -Wait
            }
        }
    }
}

function Uninstall-WebView2 {
    Write-Host "$($T["Uninstalling"]) WebView2..." -ForegroundColor Red
    $wv2 = "${env:ProgramFiles(x86)}\Microsoft\EdgeWebView\Application"
    if (Test-Path $wv2) {
        $version = Get-ChildItem $wv2 | Sort-Object Name -Descending | Select-Object -First 1
        if ($version) {
            $installer = Join-Path $version.FullName "Installer\setup.exe"
            if (Test-Path $installer) {
                Start-Process $installer -ArgumentList "--uninstall --system-level --force-uninstall" -Wait
            }
        }
    }
}

function Clear-System {
    Write-Host $T["Cleaning"] -ForegroundColor Yellow
    
    # Tareas y Servicios
    Get-ScheduledTask -TaskName "MicrosoftEdge*" -ErrorAction SilentlyContinue | Unregister-ScheduledTask -Confirm:$false
    Get-Service edgeupdate -ErrorAction SilentlyContinue | Stop-Service -Force
    sc.exe delete edgeupdate | Out-Null
    sc.exe delete edgeupdatem | Out-Null

    Get-Process -Name "MicrosoftEdge*", "msedge", "edgeupdate", "msedgewebview2" -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep -Seconds 2

    # Eliminación de Carpetas
    $rutasBasura = @(
        "${env:ProgramFiles(x86)}\Microsoft\Edge",
        "${env:ProgramFiles(x86)}\Microsoft\EdgeCore",
        "${env:ProgramFiles(x86)}\Microsoft\EdgeUpdate",
        "${env:ProgramFiles(x86)}\Microsoft\EdgeWebView",
        "${env:ProgramFiles(x86)}\Microsoft\Temp"
    )

    foreach ($ruta in $rutasBasura) {
        if (Test-Path $ruta) {
            Write-Host "  -> Erradicando restos en: $ruta" -ForegroundColor DarkYellow
            Remove-Item -Path $ruta -Recurse -Force -ErrorAction SilentlyContinue
        }
    }

    # Limpieza de Registro (Previene reinstalación fantasma)
    Write-Host "  -> Limpiando claves de registro..." -ForegroundColor DarkYellow
    Remove-Item -Path "HKLM:\SOFTWARE\Microsoft\EdgeUpdate" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -Path "HKLM:\SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate" -Recurse -Force -ErrorAction SilentlyContinue
}

function Install-Components($choice) {
    Write-Host $T["Reinstalling"] -ForegroundColor Cyan
    if ($choice -eq "1" -or $choice -eq "3") {
        Write-Host "Microsoft Edge..."
        winget install --id Microsoft.Edge -e --accept-source-agreements --accept-package-agreements
    }
    if ($choice -eq "2" -or $choice -eq "3") {
        Write-Host "WebView2..."
        winget install --id Microsoft.EdgeWebView2Runtime -e --accept-source-agreements --accept-package-agreements
    }
}

# Flujo del Asistente (Wizard)
$ansReinstall = Read-Host $T["Q_Reinstall"]
if ($ansReinstall -eq $Y) {
    $reinChoice = Read-Host $T["M_Reinstall"]
    Install-Components -choice $reinChoice
} else {
    $ansEdge = Read-Host $T["Q_Edge"]
    if ($ansEdge -eq $Y) { Uninstall-Edge }

    $ansWV2 = Read-Host $T["Q_WV2"]
    if ($ansWV2 -eq $Y) {
        Write-Host ""
        Write-Host $T["W_WV2"] -ForegroundColor Red -BackgroundColor Black
        $ansWV2Confirm = Read-Host "> "
        if ($ansWV2Confirm -eq $Y) { Uninstall-WebView2 }
    }

    $ansClean = Read-Host $T["Q_Clean"]
    if ($ansClean -eq $Y) { Clear-System }
}

# Finalización y Reinicio
Write-Host ""
Write-Host $T["Done"] -ForegroundColor Green
$ansRestart = Read-Host $T["RestartPrompt"]
if ($ansRestart -eq $Y) {
    Restart-Computer -Force
} else {
    Write-Host "Reinicio omitido. Recuerde reiniciar más tarde, caballero." -ForegroundColor Cyan
}