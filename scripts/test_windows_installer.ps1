$ErrorActionPreference='Stop'
$installer=Join-Path $PSScriptRoot '../godot/updater/install.ps1'
$root=Join-Path $env:TEMP ('TLD Update Test '+[Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $root | Out-Null
$game=Join-Path $root 'Game test.exe'
$new=Join-Path $root 'Candidate.exe'
$log=Join-Path $root 'update.log'
$status=Join-Path $root 'status.txt'
$ps=Join-Path $env:SystemRoot 'System32/WindowsPowerShell/v1.0/powershell.exe'
$old=$null
$worker=$null
try {
 # Use genuine tiny .NET executables so we can reliably hold an image lock and
 # verify that the replacement actually restarted, rather than rely on shell tools.
 $csc=Join-Path $env:SystemRoot 'Microsoft.NET/Framework64/v4.0.30319/csc.exe'
 if (-not (Test-Path -LiteralPath $csc)) {throw 'Windows C# compiler unavailable.'}
 $oldCs=Join-Path $root 'old.cs'
 $newCs=Join-Path $root 'new.cs'
 Set-Content -LiteralPath $oldCs -Value 'class Program { static void Main() { System.Threading.Thread.Sleep(120000); } }' -Encoding ASCII
 Set-Content -LiteralPath $newCs -Value 'class Program { static void Main() { System.IO.File.WriteAllText(System.IO.Path.Combine(System.AppDomain.CurrentDomain.BaseDirectory, "restart-ok.txt"), "ok"); } }' -Encoding ASCII
 & $csc /nologo /target:exe ("/out:"+$game) $oldCs
 if ($LASTEXITCODE -ne 0) {throw 'Failed to compile old game fixture.'}
 & $csc /nologo /target:exe ("/out:"+$new) $newCs
 if ($LASTEXITCODE -ne 0) {throw 'Failed to compile replacement fixture.'}
 $oldHash=(Get-FileHash -LiteralPath $game).Hash
 $newHash=(Get-FileHash -LiteralPath $new).Hash
 $obsolete=$game+'.previous.20261217000000000.exe'
 Copy-Item -LiteralPath $game -Destination $obsolete
 $unrelated=Join-Path $root 'Other tool.exe'
 Copy-Item -LiteralPath $game -Destination $unrelated
 & $ps -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $installer -Game $game -New $new -Digest ('0'*64) -GamePid 0 -Log $log -Status $status -NoRestart
 if ($LASTEXITCODE -eq 0 -or (Get-FileHash -LiteralPath $game).Hash -ne $oldHash -or (Get-Content -LiteralPath $status) -ne 'failed') {throw 'Wrong digest was not rejected.'}
 Remove-Item -LiteralPath $status
 $old=Start-Process -FilePath $game -PassThru -WindowStyle Hidden
 Start-Sleep -Milliseconds 500
 if ($old.HasExited) {throw 'Old executable fixture exited prematurely.'}
 $source=Get-Content -LiteralPath $installer -Raw
 $command="& {`n"+$source+"`n} -Game '"+$game.Replace("'","''")+"' -New '"+$new.Replace("'","''")+"' -Digest '"+$newHash+"' -GamePid "+$old.Id+" -Log '"+$log.Replace("'","''")+"' -Status '"+$status.Replace("'","''")+"'"
 $encoded=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($command))
 $worker=Start-Process -FilePath $ps -ArgumentList '-NoProfile','-NonInteractive','-EncodedCommand',$encoded -PassThru -WindowStyle Hidden
 $until=(Get-Date).AddSeconds(30)
 $actual=''
 while ((Get-Date) -lt $until -and $actual -notin @('ready','failed','success')) {
  Start-Sleep -Milliseconds 200
  if (Test-Path -LiteralPath $status) {$actual=(Get-Content -LiteralPath $status -Raw).Trim()}
 }
 if ($actual -ne 'ready') {throw "Installer handoff expected ready, got [$actual]."}
 if ($old.HasExited -or (Get-FileHash -LiteralPath $game).Hash -ne $oldHash) {throw 'Executable was replaced while original process still running.'}
 Stop-Process -Id $old.Id -Force
 if (-not $worker.WaitForExit(45000)) {throw 'Installer did not finish.'}
 if ($worker.ExitCode -ne 0 -or (Get-Content -LiteralPath $status) -ne 'success') {throw 'Installer failed.'}
 if ((Get-FileHash -LiteralPath $game).Hash -ne $newHash) {throw 'Replacement has wrong digest.'}
 $backups=@(Get-ChildItem -LiteralPath $root -Filter '*.previous.*.exe')
 if ($backups.Count -ne 0) {throw 'Obsolete updater backup executable was retained after successful launch.'}
 if (-not (Test-Path -LiteralPath $unrelated)) {throw 'Unrelated executable was removed.'}
 if (Test-Path -LiteralPath $new) {throw 'Downloaded executable was not cleaned up.'}
 $until=(Get-Date).AddSeconds(10)
 $marker=Join-Path $root 'restart-ok.txt'
 while (-not (Test-Path -LiteralPath $marker) -and (Get-Date) -lt $until) {Start-Sleep -Milliseconds 200}
 if (-not (Test-Path -LiteralPath $marker)) {throw 'Replacement did not restart.'}
 # A verified candidate that exits with a nonzero code must roll back.
 $bad=Join-Path $root 'BadCandidate.exe'
 $badCs=Join-Path $root 'bad.cs'
 Set-Content -LiteralPath $badCs -Value 'class Program { static void Main() { System.Environment.Exit(13); } }' -Encoding ASCII
 & $csc /nologo /target:exe ("/out:"+$bad) $badCs
 if ($LASTEXITCODE -ne 0) {throw 'Failed to compile crash fixture.'}
 $badHash=(Get-FileHash -LiteralPath $bad).Hash
 & $ps -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $installer -Game $game -New $bad -Digest $badHash -GamePid 0 -Log $log -Status $status
 if ($LASTEXITCODE -eq 0 -or (Get-Content -LiteralPath $status) -ne 'failed' -or (Get-FileHash -LiteralPath $game).Hash -ne $newHash) {throw 'Failed replacement was not rolled back.'}
 Write-Host 'Windows installer smoke test: PASS (digest, process wait, replacement, cleanup, restart, rollback).'

} catch {
 if (Test-Path -LiteralPath $log) {Get-Content -LiteralPath $log}
 if (Test-Path -LiteralPath $status) {Write-Host ('State: '+(Get-Content -LiteralPath $status -Raw))}
 throw
} finally {
 if ($old -and -not $old.HasExited) {Stop-Process -Id $old.Id -Force -ErrorAction SilentlyContinue}
 if ($worker -and -not $worker.HasExited) {Stop-Process -Id $worker.Id -Force -ErrorAction SilentlyContinue}
 Start-Sleep -Milliseconds 500
 Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue
}

# The negative digest fixture intentionally exits nonzero; report suite success.
exit 0
