$ErrorActionPreference='Stop'
$installer=Join-Path $PSScriptRoot '../godot/updater/install.ps1'
$root=Join-Path $env:TEMP ('TLD Update Test '+[Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $root | Out-Null
$game=Join-Path $root 'Game test.exe'
$new=Join-Path $root 'Candidate.exe'
$log=Join-Path $root 'update.log'
$status=Join-Path $root 'status.txt'
$ps=Join-Path $env:SystemRoot 'System32/WindowsPowerShell/v1.0/powershell.exe'
try {
 Copy-Item (Join-Path $env:SystemRoot 'System32/ping.exe') $game
 Copy-Item (Join-Path $env:SystemRoot 'System32/hostname.exe') $new
 $oldHash=(Get-FileHash -LiteralPath $game).Hash
 $newHash=(Get-FileHash -LiteralPath $new).Hash
 # Wrong digest must leave current executable untouched.
 & $ps -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $installer -Game $game -New $new -Digest ('0'*64) -GamePid 0 -Log $log -Status $status -NoRestart
 if ($LASTEXITCODE -eq 0 -or (Get-FileHash -LiteralPath $game).Hash -ne $oldHash -or (Get-Content -LiteralPath $status) -ne 'failed') {throw 'Wrong digest was not rejected.'}
 Remove-Item -LiteralPath $status
 # Exercise real Windows process locks and the handoff acknowledgment.
 $old=Start-Process -FilePath $game -ArgumentList '-t','127.0.0.1' -PassThru -WindowStyle Hidden
 $source=Get-Content -LiteralPath $installer -Raw
 $command="& {`n"+$source+"`n} -Game '"+$game.Replace("'","''")+"' -New '"+$new.Replace("'","''")+"' -Digest '"+$newHash+"' -GamePid "+$old.Id+" -Log '"+$log.Replace("'","''")+"' -Status '"+$status.Replace("'","''")+"'"
 $encoded=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($command))
 $worker=Start-Process -FilePath $ps -ArgumentList '-NoProfile','-NonInteractive','-EncodedCommand',$encoded -PassThru -WindowStyle Hidden
 $until=(Get-Date).AddSeconds(30)
 while (-not (Test-Path -LiteralPath $status) -and (Get-Date) -lt $until) {Start-Sleep -Milliseconds 200}
 if (-not (Test-Path -LiteralPath $status) -or (Get-Content -LiteralPath $status) -ne 'ready') {throw 'Installer never acknowledged staging.'}
 if ((Get-FileHash -LiteralPath $game).Hash -ne $oldHash) {throw 'Executable was replaced while original process still running.'}
 Stop-Process -Id $old.Id -Force
 if (-not $worker.WaitForExit(45000)) {throw 'Installer did not finish.'}
 if ($worker.ExitCode -ne 0 -or (Get-Content -LiteralPath $status) -ne 'success') {Get-Content $log;throw 'Installer failed.'}
 if ((Get-FileHash -LiteralPath $game).Hash -ne $newHash) {throw 'Replacement has wrong digest.'}
 $backups=@(Get-ChildItem -LiteralPath $root -Filter '*.previous.*.exe')
 if ($backups.Count -ne 1 -or (Get-FileHash -LiteralPath $backups[0].FullName).Hash -ne $oldHash) {throw 'Previous executable was not backed up.'}
 if (Test-Path -LiteralPath $new) {throw 'Downloaded executable was not cleaned up.'}
 Write-Host 'Windows installer smoke test: PASS (wrong digest, real process wait, replacement, backup, restart).'
} finally {
 if ($old -and -not $old.HasExited) {Stop-Process -Id $old.Id -Force -ErrorAction SilentlyContinue}
 if ($worker -and -not $worker.HasExited) {Stop-Process -Id $worker.Id -Force -ErrorAction SilentlyContinue}
 Start-Sleep -Milliseconds 500
 Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue
}
