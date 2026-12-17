param(
 [Parameter(Mandatory=$true)][string]$Game,
 [Parameter(Mandatory=$true)][string]$New,
 [Parameter(Mandatory=$true)][string]$Digest,
 [Parameter(Mandatory=$true)][int]$GamePid,
 [Parameter(Mandatory=$true)][string]$Log,
 [Parameter(Mandatory=$true)][string]$Status,
 [switch]$NoRestart
)
$ErrorActionPreference = 'Stop'
$stage = $null
$backup = $null
$replaced = $false
$parentExited = $false
function Write-UpdateLog([string]$Message) {
 try { Add-Content -LiteralPath $Log -Value ("{0:o} {1}" -f (Get-Date),$Message) -Encoding UTF8 } catch {}
}
function Write-State([string]$State) {
 $temporary=$Status+'.tmp.'+[Guid]::NewGuid().ToString('N')
 [IO.File]::WriteAllText($temporary,$State,[Text.Encoding]::ASCII)
 if (Test-Path -LiteralPath $Status) { [IO.File]::Replace($temporary,$Status,$null,$true) } else { [IO.File]::Move($temporary,$Status) }
}
function Test-Digest([string]$Path,[string]$Expected) {
 return (Test-Path -LiteralPath $Path -PathType Leaf) -and ((Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant() -eq $Expected.ToLowerInvariant())
}
function Restart-Game {
 if (-not $NoRestart) {
  Start-Process -FilePath $Game -WorkingDirectory ([IO.Path]::GetDirectoryName($Game)) -ErrorAction Stop | Out-Null
 }
}
try {
 $Game = [IO.Path]::GetFullPath($Game)
 $New = [IO.Path]::GetFullPath($New)
 if ($Game -eq $New -or $Digest -notmatch '^[0-9a-fA-F]{64}$' -or -not (Test-Path -LiteralPath $Game -PathType Leaf) -or -not (Test-Digest $New $Digest)) {
  throw 'Invalid paths or verified executable digest mismatch.'
 }
 $suffix = [Guid]::NewGuid().ToString('N')
 $stage = $Game+'.stage.'+$suffix
 $backup = $Game+'.previous.'+(Get-Date -Format 'yyyyMMddHHmmssfff')+'.exe'
 Write-UpdateLog 'Staging new executable beside current game.'
 Copy-Item -LiteralPath $New -Destination $stage
 if (-not (Test-Digest $stage $Digest)) { throw 'Staged executable digest mismatch.' }
 # The game exits only after reading this acknowledgment.
 Write-State 'ready'
 $deadline = (Get-Date).AddSeconds(75)
 while ($GamePid -gt 0 -and (Get-Process -Id $GamePid -ErrorAction SilentlyContinue)) {
  if ((Get-Date) -ge $deadline) { throw 'The old game process did not exit.' }
  Start-Sleep -Milliseconds 250
 }
 $parentExited = $true
 Write-UpdateLog 'Old game closed. Replacing executable.'
 # Same-directory replacement and backup, with retries for temporary antivirus locks.
 $lastError = $null
 for ($i=0; $i -lt 25; $i++) {
  try {
   [IO.File]::Replace($stage,$Game,$backup,$true)
   $replaced=$true
   break
  } catch {
   $lastError=$_
   if (-not (Test-Path -LiteralPath $stage) -or -not (Test-Path -LiteralPath $Game)) { break }
   Start-Sleep -Milliseconds 400
  }
 }
 if (-not $replaced) { throw "Could not replace the executable: $lastError" }
 if (-not (Test-Digest $Game $Digest)) { throw 'Installed executable digest mismatch.' }
 Restart-Game
 Write-UpdateLog ('Update successful. Previous version: '+$backup)
 Write-State 'success'
 try { Remove-Item -LiteralPath $New -Force -ErrorAction SilentlyContinue } catch {}
 exit 0
} catch {
 Write-UpdateLog ('Update failed: '+($_ | Out-String))
 try {
  if ($replaced -and (Test-Path -LiteralPath $backup)) {
   $failed = $Game+'.failed.'+[Guid]::NewGuid().ToString('N')
   [IO.File]::Replace($backup,$Game,$failed,$true)
   Write-UpdateLog 'Restored previous executable.'
  } elseif (-not (Test-Path -LiteralPath $Game) -and $backup -and (Test-Path -LiteralPath $backup)) {
   Move-Item -LiteralPath $backup -Destination $Game
   Write-UpdateLog 'Restored previous executable from backup.'
  }
 } catch { Write-UpdateLog ('Rollback failed: '+($_ | Out-String)) }
 if ($stage -and (Test-Path -LiteralPath $stage)) { Remove-Item -LiteralPath $stage -ErrorAction SilentlyContinue }
 try { Write-State 'failed' } catch {}
 if ($parentExited -and (Test-Path -LiteralPath $Game)) {
  try { Restart-Game } catch { Write-UpdateLog 'Could not restart; start the game manually.' }
 }
 exit 1
}
