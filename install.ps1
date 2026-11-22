# Instala los skills de Claude Code y las instrucciones globales de Codex de
# este repositorio en el usuario actual de Windows.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
#
# - Cada carpeta de skills\ se enlaza (junction) en %USERPROFILE%\.claude\skills,
#   así un `git pull` actualiza el skill sin reinstalar.
# - Cada carpeta de codex\skills\ se enlaza igual en %USERPROFILE%\.codex\skills.
# - codex\AGENTS.md se copia en %USERPROFILE%\.codex\AGENTS.md (vuelve a ejecutar
#   este script después de cada `git pull` para actualizarlo).
# - Si ya existe una carpeta o archivo distinto, se respalda (los skills en
#   %USERPROFILE%\.claude\skills-respaldos y %USERPROFILE%\.codex\skills-respaldos,
#   fuera de las carpetas que cargan Claude y Codex).
# - Instala Context7: plugin en Claude y servidor MCP en Codex (solo agrega esa
#   entrada a config.toml, con respaldo; el resto de config.toml y auth.json
#   no se tocan porque son propios de cada equipo).
$ErrorActionPreference = 'Stop'
$repo = $PSScriptRoot
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$skillsHome = Join-Path $env:USERPROFILE '.claude\skills'
$codexHome = Join-Path $env:USERPROFILE '.codex'
New-Item -ItemType Directory -Force $skillsHome, $codexHome | Out-Null

function Install-SkillLinks($source, $destination, $backupDir, $label) {
    if (-not (Test-Path -LiteralPath $source)) { return }
    New-Item -ItemType Directory -Force $destination | Out-Null
    foreach ($skill in Get-ChildItem $source -Directory) {
        $target = Join-Path $destination $skill.Name
        if (Test-Path -LiteralPath $target) {
            $item = Get-Item -LiteralPath $target -Force
            if ($item.LinkType -eq 'Junction' -or $item.LinkType -eq 'SymbolicLink') {
                # rmdir elimina solo el enlace, nunca el contenido del repositorio.
                cmd /c rmdir "$target" | Out-Null
            } else {
                New-Item -ItemType Directory -Force $backupDir | Out-Null
                $backup = Join-Path $backupDir "$($skill.Name).respaldo-$stamp"
                Move-Item -LiteralPath $target -Destination $backup
                Write-Output "Respaldo de la versión anterior: $backup"
            }
        }
        New-Item -ItemType Junction -Path $target -Target $skill.FullName | Out-Null
        Write-Output "Skill de $label instalado: $($skill.Name) -> $($skill.FullName)"
    }
}

Install-SkillLinks (Join-Path $repo 'skills') $skillsHome `
    (Join-Path $env:USERPROFILE '.claude\skills-respaldos') 'Claude'
Install-SkillLinks (Join-Path $repo 'codex\skills') (Join-Path $codexHome 'skills') `
    (Join-Path $codexHome 'skills-respaldos') 'Codex'

$agentsSource = Join-Path $repo 'codex\AGENTS.md'
$agentsTarget = Join-Path $codexHome 'AGENTS.md'
if (Test-Path -LiteralPath $agentsTarget) {
    if ((Get-FileHash $agentsTarget).Hash -ne (Get-FileHash $agentsSource).Hash) {
        Copy-Item -LiteralPath $agentsTarget -Destination "$agentsTarget.respaldo-$stamp"
        Write-Output "Respaldo de AGENTS.md de Codex: $agentsTarget.respaldo-$stamp"
    }
}
Copy-Item -LiteralPath $agentsSource -Destination $agentsTarget -Force
Write-Output "Instrucciones globales de Codex: $agentsTarget"

# Context7 (documentación actual de librerías), en modo anónimo.
if (Get-Command claude -ErrorAction SilentlyContinue) {
    if (-not ((claude plugin list | Out-String) -match 'context7')) {
        claude plugin install context7@claude-plugins-official | Out-Null
    }
    Write-Output "Context7 en Claude: plugin context7@claude-plugins-official"
}
# En Codex se escribe la entrada directamente: `codex mcp add` abre un inicio de
# sesión OAuth y deja esperando al instalador.
$codexConfig = Join-Path $codexHome 'config.toml'
$hasContext7 = (Test-Path -LiteralPath $codexConfig) -and
    (Select-String -LiteralPath $codexConfig -Pattern '^\[mcp_servers\.context7\]' -Quiet)
if (-not $hasContext7) {
    if (Test-Path -LiteralPath $codexConfig) {
        Copy-Item -LiteralPath $codexConfig -Destination "$codexConfig.respaldo-$stamp"
        Write-Output "Respaldo de config.toml de Codex: $codexConfig.respaldo-$stamp"
    }
    $entry = "`r`n[mcp_servers.context7]`r`nurl = `"https://mcp.context7.com/mcp`"`r`n"
    [System.IO.File]::AppendAllText($codexConfig, $entry, (New-Object System.Text.UTF8Encoding $false))
}
Write-Output "Context7 en Codex: [mcp_servers.context7] en $codexConfig"

# Requisitos: solo avisa, no instala nada.
$missing = @()
foreach ($tool in 'git', 'claude', 'codex') {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) { $missing += $tool }
}
$bash = @("$env:ProgramFiles\Git\bin\bash.exe", "${env:ProgramFiles(x86)}\Git\bin\bash.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $bash -and -not (Get-Command bash -ErrorAction SilentlyContinue)) { $missing += 'Git Bash' }
if ($missing.Count -gt 0) {
    Write-Warning ("Falta en este equipo: " + ($missing -join ', ') + ". Revisa la sección Requisitos del README.")
} else {
    Write-Output "Requisitos encontrados: git, claude, codex y Git Bash."
    Write-Output "Si Codex no tiene sesión iniciada, ejecuta: codex login"
}
Write-Output "Listo. Abre una sesión nueva de Claude Code para que cargue el skill."
