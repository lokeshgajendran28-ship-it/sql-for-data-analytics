param([string]$Server = 'lpc:.\SQLEXPRESS')

Push-Location $PSScriptRoot
try {
    & sqlcmd -S $Server -E -C -b -W -f 65001 -i 'setup.sql,examples.sql,solutions.sql,case_study.sql,validation.sql'
    if ($LASTEXITCODE -ne 0) {
        throw "Day 6 SQL validation failed (sqlcmd exit code $LASTEXITCODE)."
    }
} finally {
    Pop-Location
}
