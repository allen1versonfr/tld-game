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
 try { [IO.File]::AppendAllText($Log,([DateTime]::Now.ToString('o')+' '+$Message+[Environment]::NewLine),[Text.Encoding]::UTF8) } catch {}
}
function Write-State([string]$State) {
 # The game ignores empty/transient states; retry briefly if a reader has the file open.
 for ($i=0;$i -lt 20;$i++) {
  try { [IO.File]::WriteAllText($Status,$State,[Text.Encoding]::ASCII);return }
  catch { [Threading.Thread]::Sleep(100) }
 }
 throw 'Could not write installer state.'
}
function Test-Digest([string]$Path,[string]$Expected) {
 if (-not [IO.File]::Exists($Path)) {return $false}
 $stream=$null
 $sha=$null
 try {
  $stream=[IO.File]::Open($Path,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::ReadWrite -bor [IO.FileShare]::Delete)
  $sha=[Security.Cryptography.SHA256]::Create()
  $hash=[BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-','').ToLowerInvariant()
  return $hash -eq $Expected.ToLowerInvariant()
 } finally {
  if ($stream) {$stream.Dispose()}
  if ($sha) {$sha.Dispose()}
 }
}
function Parent-Running {
 if ($GamePid -le 0) {return $false}
 $process=$null
 try {
  $process=[Diagnostics.Process]::GetProcessById($GamePid)
  return -not $process.HasExited
 } catch {return $false}
 finally {if ($process) {$process.Dispose()}}
}
function Restart-Game {
 if (-not $NoRestart) {
  $info=[Diagnostics.ProcessStartInfo]::new()
  $info.FileName=$Game
  $info.WorkingDirectory=[IO.Path]::GetDirectoryName($Game)
  $info.UseShellExecute=$true
  $process=[Diagnostics.Process]::Start($info)
  if (-not $process) {throw 'The new executable could not launch.'}
  try {
   # A game that exits immediately with an error has not launched successfully.
   if ($process.WaitForExit(1500) -and $process.ExitCode -ne 0) {throw "The new executable exited with code $($process.ExitCode)."}
  } finally {$process.Dispose()}
 }
}
function Remove-UpdateBackups {
 # Only remove our own precisely named backups after the replacement is verified
 # and the new process starts. Leave all unrelated executables and saves alone.
 $directory=[IO.Path]::GetDirectoryName($Game)
 $prefix=[regex]::Escape([IO.Path]::GetFileName($Game))
 $pattern='^'+$prefix+'\.previous\.\d{17}\.exe$'
 foreach ($file in [IO.Directory]::EnumerateFiles($directory)) {
  if ([IO.Path]::GetFileName($file) -match $pattern) {
   try {[IO.File]::Delete($file)} catch {Write-UpdateLog ('Could not remove obsolete updater backup: '+$file)}
  }
 }
}
try {
 $Game = [IO.Path]::GetFullPath($Game)
 $New = [IO.Path]::GetFullPath($New)
 if ($Game -eq $New -or $Digest -notmatch '^[0-9a-fA-F]{64}$' -or -not [IO.File]::Exists($Game) -or -not (Test-Digest $New $Digest)) {
  throw 'Invalid paths or verified executable digest mismatch.'
 }
 $suffix=[Guid]::NewGuid().ToString('N')
 $stage=$Game+'.stage.'+$suffix
 $backup=$Game+'.previous.'+[DateTime]::Now.ToString('yyyyMMddHHmmssfff')+'.exe'
 Write-UpdateLog 'Staging new executable beside current game.'
 [IO.File]::Copy($New,$stage,$false)
 if (-not (Test-Digest $stage $Digest)) {throw 'Staged executable digest mismatch.'}
 # The game exits only after reading this acknowledgment.
 Write-State 'ready'
 $deadline=[DateTime]::Now.AddSeconds(75)
 while (Parent-Running) {
  if ([DateTime]::Now -ge $deadline) {throw 'The old game process did not exit.'}
  [Threading.Thread]::Sleep(250)
 }
 $parentExited=$true
 Write-UpdateLog 'Old game closed. Replacing executable.'
 $lastError=$null
 for ($i=0;$i -lt 25;$i++) {
  try {
   [IO.File]::Replace($stage,$Game,$backup,$true)
   $replaced=$true
   break
  } catch {
   $lastError=$_
   if (-not [IO.File]::Exists($stage) -or -not [IO.File]::Exists($Game)) {break}
   [Threading.Thread]::Sleep(400)
  }
 }
 if (-not $replaced) {throw "Could not replace the executable: $lastError"}
 if (-not (Test-Digest $Game $Digest)) {throw 'Installed executable digest mismatch.'}
 Restart-Game
 Write-State 'success'
 if (-not $NoRestart) {
  try {Remove-UpdateBackups} catch {Write-UpdateLog 'Could not finish old backup cleanup.'}
 }
 Write-UpdateLog 'Update successful; verified replacement launched.'
 try {[IO.File]::Delete($New)} catch {}
 exit 0
} catch {
 Write-UpdateLog ('Update failed: '+$_.ToString())
 try {
  if ($replaced -and [IO.File]::Exists($backup)) {
   $failed=$Game+'.failed.'+[Guid]::NewGuid().ToString('N')
   [IO.File]::Replace($backup,$Game,$failed,$true)
   Write-UpdateLog 'Restored previous executable.'
  } elseif (-not [IO.File]::Exists($Game) -and $backup -and [IO.File]::Exists($backup)) {
   [IO.File]::Move($backup,$Game)
   Write-UpdateLog 'Restored previous executable from backup.'
  }
 } catch {Write-UpdateLog ('Rollback failed: '+$_.ToString())}
 if ($stage -and [IO.File]::Exists($stage)) {try {[IO.File]::Delete($stage)} catch {}}
 try {Write-State 'failed'} catch {}
 if ($parentExited -and [IO.File]::Exists($Game)) {
  try {Restart-Game} catch {Write-UpdateLog 'Could not restart; start the game manually.'}
 }
 exit 1
}
