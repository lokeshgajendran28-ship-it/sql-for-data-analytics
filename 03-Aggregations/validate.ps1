param(
    [string]$Server = 'lpc:.\SQLEXPRESS',
    [switch]$RefreshBaseline
)

$ErrorActionPreference = 'Stop'
$connection = [Data.SqlClient.SqlConnection]::new(
    "Server=$Server;Database=tempdb;Integrated Security=True;TrustServerCertificate=True;Connect Timeout=8")
$culture = [Globalization.CultureInfo]::InvariantCulture
$utf8 = [Text.UTF8Encoding]::new($false)
$markdown = [Collections.Generic.List[string]]::new()
$baseline = [Collections.Generic.List[string]]::new()

function Invoke-Batch([string]$Sql) {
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
    if ($Value -is [DBNull]) { return 'NULL' }
    if ($Value -is [datetime]) { return $Value.ToString('yyyy-MM-dd', $culture) }
    if ($Value -is [IFormattable]) { return $Value.ToString($null, $culture) }
    return [string]$Value
}

$assertions = @'
-- V01 - Retail data and reconciliation
IF (SELECT COUNT(*) FROM #raw) <> 17 OR (SELECT COUNT(*) FROM #sales) <> 16
    THROW 51000, 'Replay removal changed the canonical count.', 1;
IF (SELECT COUNT(*) FROM #sales WHERE OrderID = 105 AND Net = 25) <> 2
    OR (SELECT COUNT(*) FROM #sales WHERE LineID = 5 AND Net = 110) <> 1
    THROW 51000, 'Replay identity or equal-value legitimate lines handled incorrectly.', 1;
IF (SELECT COUNT(*) FROM #sales WHERE Discount IS NULL) <> 9
    OR NOT EXISTS (SELECT 1 FROM #sales WHERE LineID = 2 AND Net = 20)
    THROW 51000, 'NULL discount rule failed.', 1;
IF (SELECT COUNT(*) FROM #facts) <> 12
    OR (SELECT COUNT(*) FROM #facts WHERE CustomerID IS NULL AND Region IS NULL) <> 1
    OR (SELECT COUNT(*) FROM #facts WHERE Status = 'Completed') <> 7
    THROW 51000, 'Order counts or missing dimensions changed.', 1;
IF (SELECT COUNT(*) FROM #facts WHERE LineCount = 0 AND OrderNet IS NULL) <> 1
    OR EXISTS (SELECT 1 FROM #facts WHERE Status = 'Completed' AND OrderNet IS NULL)
    THROW 51000, 'Missing detail handled incorrectly.', 1;
IF EXISTS (SELECT 1 FROM #sales AS s LEFT JOIN #orders AS o ON o.OrderID = s.OrderID WHERE o.OrderID IS NULL)
    OR EXISTS (SELECT 1 FROM #raw AS r LEFT JOIN #products AS p ON p.ProductID = r.ProductID WHERE p.ProductID IS NULL)
    THROW 51000, 'Orphan detail found.', 1;
DECLARE @Header decimal(14,2) = (SELECT SUM(OrderNet) FROM #facts WHERE Status = 'Completed');
DECLARE @Detail decimal(14,2) = (SELECT SUM(s.Net) FROM #sales AS s JOIN #orders AS o ON o.OrderID = s.OrderID WHERE o.Status = 'Completed');
IF @Header IS NULL OR @Detail IS NULL OR @Header <> 655 OR @Detail <> @Header
    THROW 51000, 'Completed revenue did not reconcile.', 1;
IF (SELECT CAST(AVG(OrderNet) AS decimal(14,2)) FROM #facts WHERE Status = 'Completed') <> 93.57
    OR (SELECT SUM(OrderNet) FROM #facts WHERE Status = 'Completed' AND Region IS NULL) <> 20
    THROW 51000, 'AOV or unknown-region revenue changed.', 1;
SELECT 'PASS' AS DataAndReconciliation;
GO
-- V02 - Monthly boundaries, zero sales and zero baseline
DECLARE @Monthly TABLE (MonthStart date, Orders int, Completed int, Revenue decimal(14,2), AOV decimal(14,2));
INSERT @Monthly
SELECT m.MonthStart, COUNT(f.OrderID), COUNT(CASE WHEN f.Status = 'Completed' THEN 1 END),
       COALESCE(SUM(CASE WHEN f.Status = 'Completed' THEN f.OrderNet END), 0),
       SUM(CASE WHEN f.Status = 'Completed' THEN f.OrderNet END) /
           NULLIF(COUNT(CASE WHEN f.Status = 'Completed' THEN 1 END), 0)
FROM #months AS m LEFT JOIN #facts AS f ON f.MonthStart = m.MonthStart
GROUP BY m.MonthStart;
IF (SELECT COUNT(*) FROM @Monthly) <> 5 OR EXISTS (
    SELECT * FROM @Monthly
    EXCEPT
    SELECT CAST(d AS date), o, c, r, a FROM (VALUES
        ('20260101',3,2,145.00,72.50),('20260201',4,3,220.00,73.33),('20260301',1,0,0.00,NULL),
        ('20260401',4,2,290.00,145.00),('20260501',0,0,0.00,NULL)
    ) AS expected(d,o,c,r,a)
)
    THROW 51000, 'Monthly scorecard changed.', 1;
DECLARE @Growth TABLE (MonthStart date, GrowthPct decimal(10,2));
WITH Prior AS (
    SELECT MonthStart, Revenue, LAG(Revenue) OVER (ORDER BY MonthStart) AS PriorRevenue FROM @Monthly
)
INSERT @Growth
SELECT MonthStart, 100.0 * (Revenue - PriorRevenue) / NULLIF(PriorRevenue, 0) FROM Prior;
IF (SELECT COUNT(*) FROM @Growth) <> 5 OR EXISTS (
    SELECT * FROM @Growth
    EXCEPT
    SELECT CAST(d AS date), g FROM (VALUES
        ('20260101',NULL),('20260201',51.72),('20260301',-100.00),('20260401',NULL),('20260501',-100.00)
    ) AS expected(d,g)
)
    THROW 51000, 'Monthly growth changed.', 1;
SELECT 'PASS' AS MonthlyEdges;
'@

try {
    $connection.Open()
    $engine = Invoke-Batch "SELECT CAST(SERVERPROPERTY('Edition') AS nvarchar(128)) AS Edition, CAST(SERVERPROPERTY('ProductVersion') AS nvarchar(128)) AS Version"
    $edition = $engine.Rows[0]['Edition']
    if ($edition -notlike 'Express Edition*') { throw "Expected SQL Server Express. Connected to $edition." }
    $setup = Get-Content (Join-Path $PSScriptRoot 'setup.sql') -Raw -Encoding UTF8
    $null = Invoke-Batch $setup
    $null = Invoke-Batch $setup
    $markdown.AddRange([string[]]@('# SQL Server Express results', '',
        "Engine build $($engine.Rows[0]['Version']) ($edition). Setup ran twice in one session.",
        'Every row from each labelled batch is shown. NULL denotes a SQL NULL.', ''))
    $executed = 0
    foreach ($file in 'examples.sql', 'solutions.sql', 'case_study.sql', 'assertions') {
        $content = if ($file -eq 'assertions') { $assertions } else {
            Get-Content (Join-Path $PSScriptRoot $file) -Raw -Encoding UTF8
        }
        foreach ($batch in ($content -split '(?m)^GO[ \t]*\r?$' | Where-Object { $_.Trim() })) {
            $title = ($batch.TrimStart() -split '\r?\n')[0] -replace '^-- ', ''
            $id = ($title -split ' ')[0]
            $result = Invoke-Batch $batch
            $columns = $result.Columns | ForEach-Object ColumnName
            $baseline.Add("[$title]")
            $baseline.Add($columns -join '|')
            $markdown.AddRange([string[]]@("## $id", '', $title, '', "Rows returned **$($result.Rows.Count)**.", '',
                ('| ' + ($columns -join ' | ') + ' |'),
                ('| ' + (($columns | ForEach-Object { '---' }) -join ' | ') + ' |')))
            foreach ($row in $result.Rows) {
                $cells = $row.ItemArray | ForEach-Object { Format-Cell $_ }
                $baseline.Add($cells -join '|')
                $markdown.Add('| ' + ($cells -join ' | ') + ' |')
            }
            $baseline.Add('')
            $markdown.Add('')
            $executed++
        }
    }

    $baseline.RemoveAt($baseline.Count - 1)
    $markdown.RemoveAt($markdown.Count - 1)
    $expectedPath = Join-Path $PSScriptRoot 'expected_results.txt'
    $actual = ($baseline -join "`n") + "`n"
    if ($RefreshBaseline) {
        [IO.File]::WriteAllText($expectedPath, $actual, $utf8)
    } else {
        $expected = [IO.File]::ReadAllText($expectedPath).Replace("`r`n", "`n")
        if ($actual -cne $expected) { throw 'Output differs from expected_results.txt.' }
    }
    [IO.File]::WriteAllLines((Join-Path $PSScriptRoot 'verified_outputs.md'), $markdown, $utf8)
    Write-Output "Executed $executed labelled batches on $edition (16 examples, 30 solutions, 7 reports, 2 assertion batches)."
} finally { $connection.Dispose() }
