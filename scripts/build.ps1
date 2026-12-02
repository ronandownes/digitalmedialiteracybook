[CmdletBinding()]
param(
    [ValidateSet('web', 'print', 'all')]
    [string]$Target = 'all',
    [switch]$Install
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if (Test-Path variable:PSNativeCommandUseErrorActionPreference) {
    $PSNativeCommandUseErrorActionPreference = $false
}

$BookRoot = Split-Path -Parent $PSScriptRoot
$BuildReport = [System.Collections.Generic.List[string]]::new()
$OriginalLocation = Get-Location
$BuildSucceeded = $false

function Write-Report([string]$Message) {
    $BuildReport.Add($Message)
    Write-Host $Message
}

function Invoke-Checked([string]$Executable, [string[]]$Arguments) {
    Write-Report ('> ' + $Executable + ' ' + ($Arguments -join ' '))
    & $Executable @Arguments 2>&1 | ForEach-Object {
        Write-Report ($_.ToString() -replace '\x1b\[[0-9;]*m', '')
    }
    if ($LASTEXITCODE -ne 0) {
        throw "Command failed with exit code $LASTEXITCODE. See the report above."
    }
}

try {
    Set-Location -LiteralPath $BookRoot
    foreach ($RequiredFile in @('project.ptx', 'source/main.ptx', 'publication/publication.ptx', 'requirements.txt', 'book.json')) {
        if (-not (Test-Path -LiteralPath (Join-Path $BookRoot $RequiredFile))) {
            throw "Missing required project file: $RequiredFile"
        }
    }
    $BookConfiguration = Get-Content -LiteralPath (Join-Path $BookRoot 'book.json') -Raw | ConvertFrom-Json
    $BookPdfName = [string]$BookConfiguration.pdf
    if ([System.IO.Path]::GetFileName($BookPdfName) -ne $BookPdfName -or -not $BookPdfName.EndsWith('.pdf')) {
        throw 'The PDF filename in book.json must be a plain .pdf filename.'
    }
    Write-Report "Book project: $BookRoot"
    Write-Report "Started: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"

    $VenvPython = Join-Path $BookRoot '.venv/Scripts/python.exe'
    if ($Install -and -not (Test-Path -LiteralPath $VenvPython)) {
        $PythonLauncher = Get-Command py -ErrorAction SilentlyContinue
        $PythonCommand = Get-Command python -ErrorAction SilentlyContinue
        if ($PythonLauncher) {
            Invoke-Checked $PythonLauncher.Source @('-3', '-m', 'venv', '.venv')
        } elseif ($PythonCommand) {
            Invoke-Checked $PythonCommand.Source @('-m', 'venv', '.venv')
        } else {
            throw 'Python was not found. Install Python 3.12 or later, then rerun this script.'
        }
    }

    if (Test-Path -LiteralPath $VenvPython) {
        $BookPython = $VenvPython
    } else {
        $PythonCommand = Get-Command python -ErrorAction SilentlyContinue
        if (-not $PythonCommand) {
            throw 'No project Python environment was found. Rerun with -Install after installing Python.'
        }
        $BookPython = $PythonCommand.Source
    }

    if ($Install) {
        Invoke-Checked $BookPython @('-m', 'pip', 'install', '-r', 'requirements.txt')
    }
    Invoke-Checked $BookPython @('-m', 'pretext', '--version')

    if ($Target -eq 'web' -or $Target -eq 'all') {
        Invoke-Checked $BookPython @('-m', 'pretext', 'build', 'web')
        Write-Report "Web output: $(Join-Path $BookRoot 'output/web')"
    }

    if ($Target -eq 'print' -or $Target -eq 'all') {
        if (-not (Get-Command xelatex -ErrorAction SilentlyContinue)) {
            throw 'XeLaTeX was not found. Install a LaTeX distribution with XeLaTeX, or build only -Target web.'
        }
        Invoke-Checked $BookPython @('scripts/prepare_cover.py')
        Invoke-Checked $BookPython @('-m', 'pretext', 'build', 'print')
        $PdfPath = Join-Path $BookRoot ("output/print/$BookPdfName")
        if (-not (Test-Path -LiteralPath $PdfPath)) {
            throw 'The print build did not produce the expected PDF.'
        }
        $DownloadDirectory = Join-Path $BookRoot 'downloads'
        New-Item -ItemType Directory -Force -Path $DownloadDirectory | Out-Null
        Copy-Item -LiteralPath $PdfPath -Destination $DownloadDirectory -Force
        Write-Report "PDF output: $(Join-Path $BookRoot 'output/print')"
        Write-Report 'Updated the reproducible PDF download from the successful print build.'
    }

    if ($Target -eq 'web' -or $Target -eq 'all') {
        Invoke-Checked $BookPython @('scripts/build_site.py')
        Write-Report "Complete site: $(Join-Path $BookRoot 'output/site')"
    }

    $BuildSucceeded = $true
    Write-Report 'Build completed successfully.'
} catch {
    Write-Report ('BUILD FAILED: ' + $_.Exception.Message)
} finally {
    $ReportText = $BuildReport -join [Environment]::NewLine
    $ReportDirectory = Join-Path $BookRoot 'output/build-reports'
    New-Item -ItemType Directory -Force -Path $ReportDirectory | Out-Null
    $ReportPath = Join-Path $ReportDirectory ('build-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff') + '.txt')
    $ReportText | Set-Content -LiteralPath $ReportPath -Encoding utf8
    Write-Host "Report saved: $ReportPath"
    if (Get-Command Set-Clipboard -ErrorAction SilentlyContinue) {
        try {
            Set-Clipboard -Value $ReportText
            Write-Host 'The complete build report has also been copied to the clipboard.'
        } catch {
            Write-Host 'The clipboard could not be updated; the complete report is displayed above and saved to the report file.'
        }
    }
    Set-Location -LiteralPath $OriginalLocation
}

if (-not $BuildSucceeded) { exit 1 }
