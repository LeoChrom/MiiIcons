$ErrorActionPreference='Stop'
$folder=Join-Path $env:LOCALAPPDATA MiiIcons
$guid='{C779DA9F-73BC-41A1-B430-2D15E3794693}'
$v21='{6BCC4FE2-043C-43A5-B728-066549220857}'
$legacy='{59DDE213-12BA-44BA-A214-726A70F68351}'
$root='HKCU:\Software\Classes'
$slot='{e357fccd-a995-4576-b01f-234630154e96}'
$extensions='.ffsd','.cfsd','.ffcd','.cfcd','.rcd','.rsd','.miigx','.mii','.charinfo'
$server="$root\CLSID\$guid\InprocServer32"
$marker=Join-Path $folder 'installed-v1.txt'
function ConfirmMii([string]$title,[string]$message){
 Add-Type -AssemblyName System.Windows.Forms
 $answer=[Windows.Forms.MessageBox]::Show($message,"Mii Icons - $title",
  [Windows.Forms.MessageBoxButtons]::YesNo,[Windows.Forms.MessageBoxIcon]::Question,
  [Windows.Forms.MessageBoxDefaultButton]::Button2)
 return ($answer -eq [Windows.Forms.DialogResult]::Yes)
}
function NotifyShell {
 Add-Type @"
using System;
using System.Runtime.InteropServices;
public class MiiNotice {
 [DllImport("shell32.dll")]
 public static extern void SHChangeNotify(int change,uint flags,IntPtr first,IntPtr second);
}
"@
 [MiiNotice]::SHChangeNotify(0x8000000,0,[IntPtr]::Zero,[IntPtr]::Zero)
}

function StopMiiWatch {
$link=[IO.Path]::Combine([Environment]::GetFolderPath('Startup'),'MiiIcons-Auto.lnk')
foreach($file in @("$folder\auto.enabled",$link)){
 if(Test-Path -LiteralPath $file){Remove-Item -LiteralPath $file}
}
for($i=0;$i -lt 30 -and (Test-Path "$folder\watch.lock");$i++){
 try{Remove-Item -LiteralPath "$folder\watch.lock" -ErrorAction Stop}catch{Start-Sleep 1}
}
foreach($name in 'Common.ps1','Watch.ps1','Render.ps1','Appearance.cs','Background.cs'){
 $path="$folder\Auto\$name"
 if(Test-Path $path){Remove-Item -LiteralPath $path}
}
if((Test-Path "$folder\Auto") -and !(Get-ChildItem "$folder\Auto" -Force)){Remove-Item -LiteralPath "$folder\Auto"}

}

$privacy=@"
Quando Windows richiede una miniatura mancante, anche per Mii già presenti in qualsiasi cartella, il componente invia automaticamente a studio.mii.nintendo.com i dati del viso, i colori, la corporatura e il genere. Nintendo vede il tuo IP e può ricostruire il personaggio. Nome, autore, ID e percorso restano sul PC.

Anche altre applicazioni che chiedono miniature a Windows possono attivare l'invio. I PNG in $folder vengono riutilizzati offline. Per fermare gli invii usa Offline.ps1. Nessun monitoraggio periodico o PowerShell residente.
"@
function GetMiiState {
 $registered=Test-Path $server
 $present=Test-Path $marker
 if($registered -and $present -and (Test-Path "$folder\MiiShell22.dll")){
  $entry=Get-Item $server
  if($entry.GetValue('CodeBase') -eq ([uri]"$folder\MiiShell22.dll").AbsoluteUri){
   foreach($ext in $extensions){
    $key="$root\$ext\ShellEx\$slot"
    if((Test-Path $key) -and (Get-Item $key).GetValue('') -eq $guid){return 'Attivo'}
   }
  }
 }
 if(Test-Path "$root\CLSID\$guid"){return 'Ripara'}
 if((Test-Path "$root\CLSID\$v21\InprocServer32") -or (Test-Path "$root\CLSID\$legacy\InprocServer32")){return 'Aggiorna'}
 if($present){return 'Ripara'}
 return 'Installa'
}
