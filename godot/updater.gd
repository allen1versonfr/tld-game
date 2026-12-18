extends Node
## Release updater: compressed package, verified binary, explicit install handoff.
signal changed
const VERSION="0.10.0"
const REPO="allen1versonfr/tld-game"
const ASSET="The_Last_Doctrine.exe"
const PACKAGE="The_Last_Doctrine_Windows.zip"
const MANIFEST="tld-update.json"
const BASE="https://github.com/"+REPO+"/releases/"
const API="https://api.github.com/repos/"+REPO+"/releases/latest"
const MAX_BYTES=250*1024*1024
const CHECK_TIMEOUT=12.0
const STALL_TIMEOUT=40.0
const DOWNLOAD_TIMEOUT=900.0
var state="idle"
var message="Check for the latest stable game update."
var remote_tag=""
var remote_url=""
var remote_digest=""
var remote_size=0
var binary_digest=""
var binary_size=0
var compressed=false
var request:HTTPRequest
var downloaded_path=""
var transfer_path=""
var phase=""
var progress=0.0
var progress_detail=""
var elapsed_transfer=0.0
var since_progress=0.0
var last_bytes=0
var last_sample_bytes=0
var sample_elapsed=0.0
var speed_bps=0.0
var handoff_path=""
var handoff_elapsed=0.0
var installer_pid=0
var log_path=""
var status_path=""
func _ready():
 request=HTTPRequest.new()
 request.use_threads=true;request.timeout=CHECK_TIMEOUT;request.max_redirects=8
 add_child(request);request.request_completed.connect(completed)
 log_path=ProjectSettings.globalize_path("user://update.log")
 status_path=ProjectSettings.globalize_path("user://updates/last-install-state.txt")
 if FileAccess.file_exists(status_path):
  var prior=FileAccess.get_file_as_string(status_path).strip_edges()
  if prior=="failed":message="Previous installation failed. Open the update log for details, then retry."
  elif prior=="success":message="Previous update installed successfully."
func update_status(s:String,m:String):
 state=s;message=m;changed.emit()
func stable_version(value:String)->Array:
 var parts=value.trim_prefix("v").split(".")
 if parts.size()!=3:return []
 var out=[]
 for p in parts:
  if p.is_empty() or not p.is_valid_int() or int(p)<0 or str(int(p))!=p:return []
  out.append(int(p))
 return out
func newer(tag:String)->bool:
 var a=stable_version(tag);var b=stable_version(VERSION)
 if a.size()!=3:return false
 for i in range(3):
  if a[i]!=b[i]:return a[i]>b[i]
 return false
func valid_digest(value:String)->bool:
 var re=RegEx.new();re.compile("^[a-f0-9]{64}$")
 return re.search(value.to_lower())!=null
func entry_valid(item:Variant,name_text:String)->bool:
 if not item is Dictionary:return false
 var size=int(item.get("size",0))
 return item.get("name","")==name_text and size>0 and size<=MAX_BYTES and valid_digest(str(item.get("sha256","")))
func clear_remote():
 remote_tag="";remote_url="";remote_digest="";remote_size=0;binary_digest="";binary_size=0;compressed=false
func parse_manifest(data:Variant)->bool:
 if not data is Dictionary or int(data.get("schema",0))!=1:return false
 var tag=str(data.get("tag",""))
 if not tag.begins_with("v") or not newer(tag):return false
 var pkg=data.get("package",{});var exe=data.get("executable",{})
 if not entry_valid(pkg,PACKAGE) or not entry_valid(exe,ASSET):return false
 remote_tag=tag;remote_url=BASE+"download/"+tag+"/"+PACKAGE
 remote_digest=str(pkg.sha256).to_lower();remote_size=int(pkg.size)
 binary_digest=str(exe.sha256).to_lower();binary_size=int(exe.size);compressed=true
 return true
func parse_release(data:Variant)->bool:
 if not data is Dictionary or data.get("draft",false) or data.get("prerelease",false):return false
 var tag=str(data.get("tag_name",""))
 if not tag.begins_with("v") or not newer(tag):return false
 for a in data.get("assets",[]):
  if not a is Dictionary or a.get("name","")!=ASSET:continue
  var digest=str(a.get("digest","")).to_lower()
  var size=int(a.get("size",0));var url=str(a.get("browser_download_url",""))
  if url!=BASE+"download/"+tag+"/"+ASSET or not digest.begins_with("sha256:") or not valid_digest(digest.trim_prefix("sha256:")) or size<=0 or size>MAX_BYTES:continue
  remote_tag=tag;remote_url=url;remote_digest=digest.trim_prefix("sha256:");remote_size=size
  binary_digest=remote_digest;binary_size=size;compressed=false
  return true
 return false
func start_request(url:String,which:String,headers:PackedStringArray)->bool:
 phase=which
 elapsed_transfer=0;since_progress=0;last_bytes=0;last_sample_bytes=0;sample_elapsed=0;speed_bps=0
 var rc=request.request(url,headers)
 if rc!=OK:
  phase="";return false
 return true
func check():
 if DisplayServer.get_name()=="headless" or request==null or state in ["checking","downloading","installing"]:return
 clear_remote();progress=0;progress_detail=""
 request.download_file="";request.body_size_limit=1024*1024;request.timeout=CHECK_TIMEOUT
 update_status("checking","Checking the release manifest…")
 if not start_request(BASE+"latest/download/"+MANIFEST,"manifest",PackedStringArray(["User-Agent: The-Last-Doctrine/"+VERSION,"Accept: application/json"])):
  check_api()
func check_api():
 request.download_file="";request.body_size_limit=1024*1024;request.timeout=CHECK_TIMEOUT
 update_status("checking","Checking GitHub's release API…")
 if not start_request(API,"api",PackedStringArray(["Accept: application/vnd.github+json","User-Agent: The-Last-Doctrine/"+VERSION])):
  update_status("error","Could not start the release check. Open Releases to download manually.")
func offered():
 progress=0;progress_detail=""
 update_status("available","Version "+remote_tag+" is available. "+("%.1f MB" % (remote_size/1048576.0))+(" compressed download." if compressed else " full download."))
func download():
 if state not in ["available","error"] or remote_tag.is_empty():return
 if OS.get_name()!="Windows" or OS.has_feature("editor"):
  update_status("error","Automatic installation requires the exported Windows build.");return
 var folder=ProjectSettings.globalize_path("user://updates/"+remote_tag)
 if DirAccess.make_dir_recursive_absolute(folder)!=OK:
  update_status("error","Could not create the update cache. Check disk access.");return
 downloaded_path=folder+"/"+ASSET
 if valid_binary(downloaded_path,binary_size,binary_digest):
  progress=1;progress_detail="Already downloaded and verified";update_status("ready","The verified update is ready to install.");return
 transfer_path=folder+"/download.part"
 if FileAccess.file_exists(transfer_path):DirAccess.remove_absolute(transfer_path)
 request.download_file=transfer_path;request.body_size_limit=MAX_BYTES;request.timeout=0.0
 progress=0;progress_detail="Connecting…"
 update_status("downloading","Downloading "+remote_tag+"…")
 if not start_request(remote_url,"download",PackedStringArray(["User-Agent: The-Last-Doctrine/"+VERSION,"Accept: application/octet-stream"])):
  request.download_file="";update_status("error","Could not start the download. Retry or open Releases.")
func cancel():
 if request==null or state=="installing":return
 phase="";request.cancel_request();request.download_file=""
 cleanup_transfer();progress=0;progress_detail=""
 update_status("available" if not remote_tag.is_empty() else "idle","Update canceled. No game files changed.")
func cleanup_transfer():
 if not transfer_path.is_empty() and FileAccess.file_exists(transfer_path):DirAccess.remove_absolute(transfer_path)
func valid_file(path:String,expected_size:int,digest:String)->bool:
 if expected_size<=0 or expected_size>MAX_BYTES or not valid_digest(digest) or not FileAccess.file_exists(path):return false
 var f=FileAccess.open(path,FileAccess.READ)
 if f==null:return false
 var same=f.get_length()==expected_size;f.close()
 return same and FileAccess.get_sha256(path).to_lower()==digest.to_lower()
func valid_binary(path:String,expected_size:int,digest:String)->bool:
 if not valid_file(path,expected_size,digest):return false
 var f=FileAccess.open(path,FileAccess.READ)
 if f==null:return false
 var ok=f.get_length()>=2 and f.get_8()==0x4d and f.get_8()==0x5a
 f.close()
 return ok
func extract_package(path:String,out_path:String,expected_size:int,digest:String)->bool:
 var reader=ZIPReader.new()
 if reader.open(path)!=OK:return false
 var files=reader.get_files()
 if files.size()!=1 or files[0]!=ASSET:
  reader.close();return false
 # Only extract the single fixed filename; never trust arbitrary ZIP paths.
 var bytes=reader.read_file(ASSET);reader.close()
 if bytes.size()!=expected_size or bytes.size()>MAX_BYTES:return false
 var f=FileAccess.open(out_path,FileAccess.WRITE)
 if f==null:return false
 f.store_buffer(bytes);f.close()
 if not valid_binary(out_path,expected_size,digest):
  DirAccess.remove_absolute(out_path);return false
 return true
func completed(result:int,code:int,_headers:PackedStringArray,body:PackedByteArray):
 var p=phase;phase="";request.download_file=""
 if p=="manifest":
  var data=JSON.parse_string(body.get_string_from_utf8()) if result==HTTPRequest.RESULT_SUCCESS and code==200 else null
  if parse_manifest(data):offered()
  elif data is Dictionary and int(data.get("schema",0))==1 and stable_version(str(data.get("tag",""))).size()==3 and not newer(str(data.tag)):
   update_status("idle","You're up to date.")
  else:check_api()
 elif p=="api":
  if result!=HTTPRequest.RESULT_SUCCESS:
   update_status("error","GitHub check failed (network result %d). Try again or open Releases." % result);return
  if code!=200:
   update_status("error","GitHub returned HTTP %d. Try again or open Releases." % code);return
  var data=JSON.parse_string(body.get_string_from_utf8())
  if parse_release(data):offered()
  elif data is Dictionary and stable_version(str(data.get("tag_name",""))).size()==3 and not newer(str(data.tag_name)):update_status("idle","You're up to date.")
  else:update_status("error","Release metadata was invalid or missing a verified Windows asset. Open Releases.")
 elif p=="download":
  if result!=HTTPRequest.RESULT_SUCCESS or code!=200:
   cleanup_transfer();update_status("error","Download did not finish (HTTP %d, network result %d). Retry download." % [code,result]);return
  update_status("verifying","Verifying the package and executable…")
  if not valid_file(transfer_path,remote_size,remote_digest):
   cleanup_transfer();update_status("error","Download integrity check failed. No game files were changed.");return
  var ok=false
  if compressed:
   ok=extract_package(transfer_path,downloaded_path,binary_size,binary_digest)
  else:
   if FileAccess.file_exists(downloaded_path):DirAccess.remove_absolute(downloaded_path)
   ok=DirAccess.rename_absolute(transfer_path,downloaded_path)==OK and valid_binary(downloaded_path,binary_size,binary_digest)
  cleanup_transfer()
  if not ok:
   if FileAccess.file_exists(downloaded_path):DirAccess.remove_absolute(downloaded_path)
   update_status("error","Could not extract or verify the executable. No game files were changed.");return
  progress=1;progress_detail="Download complete · verified"
  update_status("ready","Ready to install. Your save and previous executable will be kept.")
func _process(delta:float):
 if state=="downloading":
  elapsed_transfer+=delta;sample_elapsed+=delta
  var n=request.get_downloaded_bytes()
  if n>last_bytes:since_progress=0;last_bytes=n
  else:since_progress+=delta
  if sample_elapsed>=0.5:
   var instant=float(n-last_sample_bytes)/sample_elapsed
   speed_bps=instant if speed_bps<=0 else lerpf(speed_bps,instant,0.28)
   last_sample_bytes=n;sample_elapsed=0
   progress=clampf(float(n)/maxi(1,remote_size),0,1)
   var remaining=maxi(0,remote_size-n)
   progress_detail="%.1f / %.1f MB  ·  %.1f%%" % [n/1048576.0,remote_size/1048576.0,progress*100]
   if speed_bps>16384:
    progress_detail+="  ·  %.2f MB/s  ·  ~%ds" % [speed_bps/1048576.0,ceili(remaining/speed_bps)]
   elif since_progress>5:progress_detail+="  ·  waiting for data"
   changed.emit()
  if since_progress>STALL_TIMEOUT or elapsed_transfer>DOWNLOAD_TIMEOUT:
   phase="";request.cancel_request();request.download_file="";cleanup_transfer()
   update_status("error","Download stalled or exceeded its time limit. Retry, or use the Releases button.")
 elif state=="installing":
  handoff_elapsed+=delta
  if FileAccess.file_exists(handoff_path):
   var status=FileAccess.get_file_as_string(handoff_path).strip_edges()
   if status=="ready":
    # The helper has already verified and staged the replacement. Quit only now.
    set_process(false);get_tree().quit()
   elif status=="failed":
    update_status("error","Installer could not stage the update. Open the update log; the current game is unchanged.")
  if state=="installing" and handoff_elapsed>45:
   # Terminate only the helper we launched; the original game has not exited.
   if installer_pid>0:OS.kill(installer_pid)
   update_status("error","Installer did not acknowledge staging. The current game is unchanged. Open the log or retry.")
func quote_ps(value:String)->String:
 return "'"+value.replace("'","''")+"'"
func installer_command(game_path:String,new_path:String,digest:String,game_pid:int,log:String,status:String)->String:
 var source=FileAccess.get_file_as_string("res://updater/install.ps1")
 if source.is_empty():return ""
 return "& {\n"+source+"\n} -Game "+quote_ps(game_path)+" -New "+quote_ps(new_path)+" -Digest "+quote_ps(digest)+" -GamePid "+str(game_pid)+" -Log "+quote_ps(log)+" -Status "+quote_ps(status)
func install()->bool:
 if state not in ["ready","error"] or OS.get_name()!="Windows" or OS.has_feature("editor"):return false
 if not valid_binary(downloaded_path,binary_size,binary_digest):
  update_status("error","Verified download is unavailable. Retry the download.");return false
 var game=OS.get_executable_path()
 var folder=ProjectSettings.globalize_path("user://updates")
 if DirAccess.make_dir_recursive_absolute(folder)!=OK:
  update_status("error","Cannot create the installer directory.");return false
 handoff_path=status_path
 if FileAccess.file_exists(handoff_path) and DirAccess.remove_absolute(handoff_path)!=OK:
  update_status("error","Cannot clear the previous install status. Open the update folder.");return false
 var command=installer_command(game,downloaded_path,binary_digest,OS.get_process_id(),log_path,handoff_path)
 var powershell=OS.get_environment("SystemRoot").path_join("System32/WindowsPowerShell/v1.0/powershell.exe")
 if command.is_empty() or not FileAccess.file_exists(powershell):
  update_status("error","Windows PowerShell or the installer resource is missing. Open the verified executable instead.");return false
 var encoded=Marshalls.raw_to_base64(command.to_utf16_buffer())
 installer_pid=OS.create_process(powershell,PackedStringArray(["-NoProfile","-NonInteractive","-WindowStyle","Hidden","-EncodedCommand",encoded]),false)
 if installer_pid<=0:
  update_status("error","Could not launch the installer. The existing game is unchanged.");return false
 handoff_elapsed=0;update_status("installing","Preparing and verifying the replacement. The game will close only once Windows confirms staging.")
 return true
func has_verified_download()->bool:
 return not downloaded_path.is_empty() and FileAccess.file_exists(downloaded_path) and binary_size>0
func open_releases():
 OS.shell_open(BASE)
func open_update_folder():
 var path=ProjectSettings.globalize_path("user://updates")
 DirAccess.make_dir_recursive_absolute(path);OS.shell_open(path)
func open_log():
 if FileAccess.file_exists(log_path):OS.shell_open(log_path)
 else:OS.shell_open(ProjectSettings.globalize_path("user://"))
