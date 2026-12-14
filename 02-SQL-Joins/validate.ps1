param([string]$Server = '.\SQLEXPRESS')

$ErrorActionPreference = 'Stop'
$connection = [System.Data.SqlClient.SqlConnection]::new(
    "Server=$Server;Initial Catalog=master;Integrated Security=True;TrustServerCertificate=True"
)
$culture = [System.Globalization.CultureInfo]::InvariantCulture

function Get-Batches([string]$FileName) {
    $sql = Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot $FileName)
    $sql -split '(?im)^GO[ \t]*\r?$' | Where-Object { $_.Trim() }
}

try {
    $connection.Open()
    $command = $connection.CreateCommand()
    $command.CommandText = "SELECT CONCAT(CONVERT(nvarchar(128), SERVERPROPERTY('Edition')), ' / ', CONVERT(nvarchar(128), SERVERPROPERTY('ProductVersion')));"
    $edition = $command.ExecuteScalar()
    if ($edition -notlike 'Express Edition*') { throw "Expected SQL Server Express. Connected to $edition." }
    $expected = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'expected_results.txt') -Raw |
        ConvertFrom-StringData
    $report = [System.Collections.Generic.List[string]]::new()
    $report.Add('# SQL Server Express execution results')
    $report.Add('')
    $report.Add("Engine $edition. The fixture ran twice, with all worked queries checked against the expected rows after each setup. The tables below show the second run. NULL marks a missing value.")
    $report.Add('')
    foreach ($run in 1, 2) {
        $seen = @{}
        foreach ($batch in Get-Batches 'setup.sql') {
            $command.CommandText = $batch
            [void]$command.ExecuteNonQuery()
        }
        foreach ($file in 'examples.sql', 'solutions.sql', 'case_study.sql') {
            foreach ($batch in Get-Batches $file) {
                $command.CommandText = $batch
                if ($batch -notmatch '(?m)^-- (\w+) \| (.+?)\r?$') {
                    [void]$command.ExecuteNonQuery()
                    continue
                }
                $id = $Matches[1]
                $title = $Matches[2]
                if (!$expected.ContainsKey($id) -or $seen.ContainsKey($id)) {
                    throw "Missing or duplicate query ID $id."
                }
                $seen[$id] = $true
                $reader = $command.ExecuteReader()
                try {
                    $headers = for ($column = 0; $column -lt $reader.FieldCount; $column++) {
                        $reader.GetName($column)
                    }
                    $rows = @(while ($reader.Read()) {
                        $values = for ($column = 0; $column -lt $reader.FieldCount; $column++) {
                            $value = $reader.GetValue($column)
                            if ($value -is [DBNull]) { 'NULL' }
                            elseif ($value -is [datetime]) { $value.ToString('yyyy-MM-dd', $culture) }
                            else { [Convert]::ToString($value, $culture) }
                        }
                        $values -join '|'
                    })
                    if ($reader.NextResult()) { throw "Unexpected extra result set for $id." }
                }
                finally { $reader.Dispose() }
                if (($rows -join ';') -cne $expected[$id]) {
                    throw "$id expected [$($expected[$id])] and returned [$($rows -join ';')]."
                }
                if ($run -eq 2) {
                    $report.Add("## $id - $title")
                    $report.Add('')
                    $report.Add('| ' + ($headers -join ' | ') + ' |')
                    $report.Add('| ' + (($headers | ForEach-Object { '---' }) -join ' | ') + ' |')
                    foreach ($row in $rows) {
                        $report.Add('| ' + $row.Replace('|', ' | ') + ' |')
                    }
                    $report.Add('')
                }
            }
        }
        if ($seen.Count -ne $expected.Count) { throw 'Some expected results were never checked.' }
        Write-Host "Setup pass $run matched all $($seen.Count) expected result sets."
    }
    $report | Set-Content -Encoding ASCII -LiteralPath (Join-Path $PSScriptRoot 'verified_outputs.md')
}
finally { $connection.Dispose() }
