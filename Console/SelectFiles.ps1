param($folder,$files)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$assembly=[Reflection.Assembly]::Load([IO.File]::ReadAllBytes("$folder\MiiShell22.dll"))
$load=$assembly.GetType('Portrait').GetMethod('Load')
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class MiiFileUpdate {
 [DllImport("shell32.dll",CharSet=CharSet.Unicode)]
 public static extern void SHChangeNotify(int change,uint flags,string path,IntPtr other);
}
"@
$ok=0
$failed=0
foreach($file in $files){
 try{
  $item=Get-Item -LiteralPath $file
  if($item.Length -notin 72,74,76,88,92,96){throw 'Formato sconosciuto'}
  $key=[Appearance]::Key([IO.File]::ReadAllBytes($item.FullName))
  $image=$load.Invoke($null,@($folder,$key))
  $image.Dispose()
  [MiiFileUpdate]::SHChangeNotify(0x2000,5,$item.FullName,[IntPtr]::Zero)
  $ok++
 }catch{$failed++;$reason=$_.Exception.GetBaseException().Message}
}
"Miniature pronte: $ok su $($files.Count)."
if($failed){"File non elaborati: $failed. $reason"}
