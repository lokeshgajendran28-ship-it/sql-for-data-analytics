param([string]$Server = 'lpc:.\SQLEXPRESS')

$ErrorActionPreference = 'Stop'
$connection = [Data.SqlClient.SqlConnection]::new(
    "Server=$Server;Database=tempdb;Integrated Security=True;TrustServerCertificate=True;Connect Timeout=8")
$lines = [Collections.Generic.List[string]]::new()
$format = [Globalization.CultureInfo]::InvariantCulture

function Invoke-SqlTable([string]$Sql) {
    $command = $connection.CreateCommand()
    try {
        $command.CommandText = $Sql
        $reader = $command.ExecuteReader()
        try {
            $table = [Data.DataTable]::new()
            $table.Load($reader)
            return ,$table
        } finally { $reader.Dispose() }
    } finally { $command.Dispose() }
}

function Format-Cell($Value) {
    $formatted = switch ($Value) {
        { $_ -is [DBNull] } { 'NULL'; break }
        { $_ -is [datetime] } { $_.ToString('yyyy-MM-dd', $format); break }
        { $_ -is [IFormattable] } { $_.ToString($null, $format); break }
        default { [string]$_ }
    }
    $formatted.Replace('|', '\|')
}

try {
    $connection.Open()
    $engine = Invoke-SqlTable "SELECT CAST(SERVERPROPERTY('Edition') AS nvarchar(128)) AS Edition, CAST(SERVERPROPERTY('ProductVersion') AS nvarchar(128)) AS Version"
    $edition = $engine.Rows[0]['Edition']
    if ($edition -notlike 'Express Edition*') { throw "Expected SQL Server Express. Connected to $edition." }
    $base = Get-Content (Join-Path $PSScriptRoot '../03-Aggregations/setup.sql') -Raw
    $null = Invoke-SqlTable $base
    $setup = Get-Content (Join-Path $PSScriptRoot 'setup.sql') -Raw
    $null = Invoke-SqlTable $setup
    $null = Invoke-SqlTable $setup

    $lines.AddRange([string[]]@('# SQL Server Express results', '',
        "Engine build $($engine.Rows[0]['Version']) ($edition). Setup ran twice in one session.",
        'Every labelled batch executed in full. Tables show all rows up to 12 and the first six otherwise.', ''))
    $executed = 0
    foreach ($file in 'examples.sql', 'solutions.sql', 'case_study.sql', 'validation.sql') {
        $content = Get-Content (Join-Path $PSScriptRoot $file) -Raw -Encoding UTF8
        foreach ($batch in ($content -split '(?m)^GO\s*$' | Where-Object { $_.Trim() })) {
            $title = ($batch.TrimStart() -split '\r?\n')[0] -replace '^-- ', ''
            try {
                $result = Invoke-SqlTable $batch
            } catch {
                throw "$file ${title}: $($_.Exception.Message)"
            }
            $limit = if ($result.Rows.Count -le 12) { 12 } else { 6 }
            $lines.AddRange([string[]]@("## $title", '', "Rows returned **$($result.Rows.Count)**.", '',
                ('| ' + (($result.Columns | ForEach-Object ColumnName) -join ' | ') + ' |'),
                ('| ' + (($result.Columns | ForEach-Object { '---' }) -join ' | ') + ' |')))
            foreach ($row in ($result.Rows | Select-Object -First $limit)) {
                $lines.Add('| ' + (($row.ItemArray | ForEach-Object { Format-Cell $_ }) -join ' | ') + ' |')
            }
            $lines.Add('')
            $executed++
        }
    }
    $lines.RemoveAt($lines.Count - 1)
    [IO.File]::WriteAllLines((Join-Path $PSScriptRoot 'verified_outputs.md'), $lines, [Text.UTF8Encoding]::new($false))
    Write-Output "Executed $executed labelled batches on $edition."
} finally { $connection.Dispose() }
