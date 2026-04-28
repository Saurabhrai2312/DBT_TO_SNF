$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$venvDbtExe = Join-Path $projectRoot '.venv\Scripts\dbt.exe'
$globalDbtExe = Get-Command dbt -ErrorAction SilentlyContinue
$profilesDir = if ($env:DBT_PROFILES_DIR) { $env:DBT_PROFILES_DIR } else { Join-Path $HOME '.dbt' }

if (Test-Path $venvDbtExe) {
    $dbtExe = $venvDbtExe
} elseif ($globalDbtExe) {
    $dbtExe = $globalDbtExe.Source
} else {
    throw "dbt executable not found. Install dbt-snowflake or create a local .venv."
}

$env:DBT_PROFILES_DIR = $profilesDir

& $dbtExe @args --project-dir $projectRoot
