extends Node
## Release-only updater. HTTPS + GitHub asset digest + pinned repository/name.
signal changed
const VERSION="0.3.0"
const REPO="allen1versonfr/tld-game"
const ASSET="The_Last_Doctrine.exe"
const API="https://api.github.com/repos/"+REPO+"/releases/latest"
const MAX_BYTES=250*1024*1024
var state="idle"
var message="Checking for updates is optional. No file is replaced without approval."
var remote_tag=""
var remote_url=""
var remote_digest=""
var remote_size=0
var request:HTTPRequest
var downloaded_path=""
var phase=""
func _ready():
 request=HTTPRequest.new()
 request.use_threads=true
 request.timeout=20
 request.max_redirects=5
 add_child(request)
 request.request_completed.connect(completed)
func update_status(s:String,m:String):
 state=s;message=m;changed.emit()
func stable_version(value:String)->Array:
 var text=value.trim_prefix("v")
 var parts=text.split(".")
 if parts.size()!=3:return []
 var out=[]
 for p in parts:
  if p.is_empty() or not p.is_valid_int() or int(p)<0 or str(int(p))!=p:return []
  out.append(int(p))
 return out
func newer(tag:String)->bool:
 var a=stable_version(tag)
 var b=stable_version(VERSION)
 if a.size()!=3:return false
 for i in range(3):
  if a[i]!=b[i]:return a[i]>b[i]
 return false
func parse_release(data:Variant)->bool:
 if not data is Dictionary or data.get("draft",false) or data.get("prerelease",false):return false
 var tag=str(data.get("tag_name",""))
 if not newer(tag):return false
 for a in data.get("assets",[]):
  if not a is Dictionary or a.get("name","")!=ASSET:continue
  var digest=str(a.get("digest","")).to_lower()
  var size=int(a.get("size",0))
  var url=str(a.get("browser_download_url",""))
  var expected="https://github.com/"+REPO+"/releases/download/"+tag+"/"+ASSET
  var re=RegEx.new();re.compile("^sha256:[a-f0-9]{64}$")
  if url!=expected or re.search(digest)==null or size<=0 or size>MAX_BYTES:continue
  remote_tag=tag;remote_url=url;remote_digest=digest.trim_prefix("sha256:");remote_size=size
  return true
 return false
func check():
 if DisplayServer.get_name()=="headless":return
 if request==null or state in ["checking","downloading"]:return
 remote_tag="";remote_url="";remote_digest="";remote_size=0;phase="check"
 request.download_file=""
 request.body_size_limit=1024*1024;request.timeout=20
 update_status("checking","Checking GitHub for a new stable release…")
 var rc=request.request(API,PackedStringArray(["Accept: application/vnd.github+json","User-Agent: The-Last-Doctrine/"+VERSION]))
 if rc!=OK:update_status("error","Could not start the update check.")
func download():
 if state!="available":return
 if OS.get_name()!="Windows" or OS.has_feature("editor"):
  update_status("error","Automatic installation is supported in the exported Windows build.");return
 downloaded_path=ProjectSettings.globalize_path("user://tld_update_"+remote_tag+".exe")
 phase="download"
 request.download_file=downloaded_path
 request.body_size_limit=MAX_BYTES;request.timeout=180
 update_status("downloading","Downloading "+remote_tag+" ("+str(roundi(remote_size/1048576.0))+" MB)…")
 var rc=request.request(remote_url,PackedStringArray(["User-Agent: The-Last-Doctrine/"+VERSION,"Accept: application/octet-stream"]))
 if rc!=OK:update_status("error","Could not start the download.")
func cancel():
 if request==null:return
 request.cancel_request()
 if phase=="download" and not downloaded_path.is_empty() and FileAccess.file_exists(downloaded_path):DirAccess.remove_absolute(downloaded_path)
 phase="";request.download_file="";update_status("idle","Update canceled. No game files changed.")
func valid_binary(path:String,expected_size:int,digest:String)->bool:
 if not FileAccess.file_exists(path):return false
 var f=FileAccess.open(path,FileAccess.READ)
 if f==null:return false
 if f.get_length()!=expected_size or f.get_8()!=0x4d or f.get_8()!=0x5a:return false
 f.close()
 return FileAccess.get_sha256(path).to_lower()==digest
func completed(result:int,code:int,_headers:PackedStringArray,body:PackedByteArray):
 var p=phase;phase="";request.download_file=""
 if p=="check":
  if result!=HTTPRequest.RESULT_SUCCESS:
   update_status("error","Unable to contact GitHub. You can keep playing offline.");return
  if code==404:
   update_status("idle","No published stable game release is available yet.");return
  if code!=200:
   update_status("error","GitHub returned HTTP "+str(code)+". Try again later.");return
  var data=JSON.parse_string(body.get_string_from_utf8())
  if parse_release(data):
   update_status("available","Version "+remote_tag+" is ready to download. Your save is kept separate.")
  elif data is Dictionary and newer(str(data.get("tag_name",""))):
   update_status("error","A newer release exists but its Windows asset or integrity digest is missing.")
  else:update_status("idle","You're up to date.")
 elif p=="download":
  if result!=HTTPRequest.RESULT_SUCCESS or code!=200 or not valid_binary(downloaded_path,remote_size,remote_digest):
   if FileAccess.file_exists(downloaded_path):DirAccess.remove_absolute(downloaded_path)
   update_status("error","Download failed or integrity verification did not match. No game files changed.");return
  update_status("ready","Downloaded and SHA-256 verified. Install will close the game, back up the current executable, replace it, and restart.")
func quote_ps(value:String)->String:
 return "'"+value.replace("'","''")+"'"
func installer_script(game_path:String,new_path:String,digest:String,game_pid:int,log_path:String)->String:
 # Fixed PowerShell commands; paths are escaped as literal strings, not interpolated commands.
 return """
$ErrorActionPreference='Stop'
$game=%s
$new=%s
$digest=%s
$log=%s
$stage=$game+'.update'
$backup=$game+'.previous.'+(Get-Date -Format 'yyyyMMddHHmmssfff')
try {
  Wait-Process -Id %d -Timeout 30 -ErrorAction SilentlyContinue
  if ((Get-FileHash -LiteralPath $new -Algorithm SHA256).Hash.ToLowerInvariant() -ne $digest) { throw 'Digest mismatch' }
  Copy-Item -LiteralPath $new -Destination $stage -Force
  if ((Get-FileHash -LiteralPath $stage -Algorithm SHA256).Hash.ToLowerInvariant() -ne $digest) { throw 'Staged digest mismatch' }
  Move-Item -LiteralPath $game -Destination $backup
  try { Move-Item -LiteralPath $stage -Destination $game; Start-Process -FilePath $game -WorkingDirectory (Split-Path -Parent $game) }
  catch { if (-not (Test-Path -LiteralPath $game)) { Move-Item -LiteralPath $backup -Destination $game }; throw }
  'Update installed; previous version retained at '+$backup | Set-Content -LiteralPath $log
  Remove-Item -LiteralPath $new -ErrorAction SilentlyContinue
} catch {
  $_ | Out-String | Set-Content -LiteralPath $log
  if (-not (Test-Path -LiteralPath $game) -and (Test-Path -LiteralPath $backup)) { Move-Item -LiteralPath $backup -Destination $game }
  if (Test-Path -LiteralPath $game) { Start-Process -FilePath $game -WorkingDirectory (Split-Path -Parent $game) }
}
""" % [quote_ps(game_path),quote_ps(new_path),quote_ps(digest),quote_ps(log_path),game_pid]
func install()->bool:
 if state!="ready" or OS.get_name()!="Windows" or OS.has_feature("editor") or not valid_binary(downloaded_path,remote_size,remote_digest):return false
 var script=installer_script(OS.get_executable_path(),downloaded_path,remote_digest,OS.get_process_id(),ProjectSettings.globalize_path("user://update.log"))
 var pid=OS.create_process("powershell.exe",PackedStringArray(["-NoProfile","-NonInteractive","-WindowStyle","Hidden","-Command",script]),false)
 if pid<=0:update_status("error","Could not start the installer. Your current game is unchanged.");return false
 return true
