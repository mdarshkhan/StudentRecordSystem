<#
Run and verify StudentRecordSystem SQL files.

This script will:
- Locate a mysql client (or prompt for path)
- Prompt for DB connection details
- Execute schema.sql, seed_data.sql, procs.sql, views.sql in order
- Run verification queries and save logs under ./logs

Usage: run the script in PowerShell. It will prompt for credentials.
#>

Set-StrictMode -Version Latest

$baseDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$logsDir = Join-Path $baseDir 'logs'
If (-Not (Test-Path $logsDir)) { New-Item -ItemType Directory -Path $logsDir | Out-Null }

Write-Host "Searching for mysql client on this machine..."
$mysqlCmd = Get-Command mysql -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty Source -ErrorAction SilentlyContinue
if (-not $mysqlCmd) {
  $common = @(
    'C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe',
    'C:\Program Files (x86)\MySQL\MySQL Server 8.0\bin\mysql.exe',
    'C:\Program Files\MySQL\MySQL Shell 8.0\mysqlsh.exe'
  )
  foreach ($p in $common) {
    if (Test-Path $p) { $mysqlCmd = $p; break }
  }
}

if (-not $mysqlCmd) {
  $mysqlCmd = Read-Host "mysql client not found automatically. Enter full path to mysql.exe or press Enter to abort"
  if ([string]::IsNullOrWhiteSpace($mysqlCmd)) { Write-Error "mysql client not available. Aborting."; exit 1 }
}

Write-Host "Using mysql client: $mysqlCmd"

$dbHost = Read-Host "DB Host (default: localhost)"; if ([string]::IsNullOrWhiteSpace($dbHost)) { $dbHost = 'localhost' }
$dbPort = Read-Host "DB Port (default: 3306)"; if ([string]::IsNullOrWhiteSpace($dbPort)) { $dbPort = '3306' }
$dbUser = Read-Host "DB User (default: root)"; if ([string]::IsNullOrWhiteSpace($dbUser)) { $dbUser = 'root' }
$secure = Read-Host -AsSecureString "DB Password (input hidden)"

# Convert SecureString to plain (used only for this invocation)
$bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
$plain = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
[System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)

function Run-SqlFile {
  param( [string]$file )
  $full = Join-Path $baseDir $file
  if (-not (Test-Path $full)) { Write-Error "File not found: $full"; return $false }
  $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
  # sanitize file name for log
  $sanitized = ($file -replace '\.', '_')
  $log = Join-Path $logsDir ("$sanitized-$timestamp.log")
  Write-Host "Running $file -> $log"
  # Run mysql client and capture both stdout and stderr. Use Get-Content and pipe to avoid PowerShell '<' parsing.
  $out = Get-Content -Raw -Path $full | & $mysqlCmd --user=$dbUser --password=$plain --host=$dbHost --port=$dbPort 2>&1
  # Save raw output to log and echo to console
  $out | Tee-Object -FilePath $log
  return $true
}

$files = @('schema.sql','seed_data.sql','procs.sql','views.sql')
foreach ($f in $files) {
  $ok = Run-SqlFile -file $f
  if (-not $ok) { Write-Error "Execution failed at $f. Check logs in $logsDir"; break }
}

Write-Host "Running verification queries..."

function QueryScalar($query, $label) {
  $raw = & $mysqlCmd --user=$dbUser --password=$plain --host=$dbHost --port=$dbPort -N -B -e $query 2>&1
  $logFile = Join-Path $logsDir ("verify-$($label)-$(Get-Date -Format yyyyMMdd-HHmmss).txt")
  $raw | Out-File -FilePath $logFile -Encoding utf8
  # filter out mysql warnings/errors and return the first non-empty data line
  $lines = $raw -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -and ($_ -notmatch '^mysql:') -and ($_ -notmatch '^ERROR') }
  if ($lines.Count -gt 0) { return $lines[0] } else { return $raw -join " `n " }
}

$qStudents = QueryScalar "USE student_record_system; SELECT COUNT(*) FROM students;" students
$qCourses = QueryScalar "USE student_record_system; SELECT COUNT(*) FROM courses;" courses
$qEnroll = QueryScalar "USE student_record_system; SELECT COUNT(*) FROM enrollments;" enrollments
$qMarks = QueryScalar "USE student_record_system; SELECT COUNT(*) FROM marks;" marks

Write-Host "students: $qStudents, courses: $qCourses, enrollments: $qEnroll, marks: $qMarks"

# Basic expectations
$expectedStudents = 50
$expectedCourses = 8
$expectedEnrollments = 50 * 3
$expectedMarksMin = $expectedEnrollments * 3

$pass = $true
if ([int]$qStudents -ne $expectedStudents) { Write-Warning "Unexpected student count: $qStudents (expected $expectedStudents)"; $pass = $false }
if ([int]$qCourses -ne $expectedCourses) { Write-Warning "Unexpected course count: $qCourses (expected $expectedCourses)"; $pass = $false }
if ([int]$qEnroll -lt $expectedEnrollments) { Write-Warning "Unexpected enrollments: $qEnroll (expected >= $expectedEnrollments)"; $pass = $false }
if ([int]$qMarks -lt $expectedMarksMin) { Write-Warning "Unexpected marks: $qMarks (expected >= $expectedMarksMin)"; $pass = $false }

Write-Host "Sample procedure outputs (saved to logs):"
# Run stored proc calls and save outputs
& $mysqlCmd --user=$dbUser --password=$plain --host=$dbHost --port=$dbPort -e "USE student_record_system; CALL sp_get_student_report(1, 'Fall', 2025);" 2>&1 | Tee-Object -FilePath (Join-Path $logsDir "sp_get_student_report-1-$(Get-Date -Format yyyyMMdd-HHmmss).log")
& $mysqlCmd --user=$dbUser --password=$plain --host=$dbHost --port=$dbPort -e "USE student_record_system; CALL sp_get_top_performers('Fall', 2025, 5);" 2>&1 | Tee-Object -FilePath (Join-Path $logsDir "sp_get_top_performers-$(Get-Date -Format yyyyMMdd-HHmmss).log")

if ($pass) { Write-Host "VERIFICATION PASSED"; exit 0 } else { Write-Error "VERIFICATION FAILED - check logs in $logsDir"; exit 2 }
