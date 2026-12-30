. "$PSScriptRoot\Common.ps1"
if((GetMiiState) -ne 'Ripara'){throw 'Aggiorna la vista della console prima di continuare.'}
$dll=Join-Path $folder 'MiiShell22.dll'
if(Test-Path $server){
 $code=(Get-Item $server).GetValue('CodeBase')
 if($code -and ($code -ne ([uri]$dll).AbsoluteUri)){throw 'Componente in un percorso diverso.'}
}
$available=@(foreach($ext in $extensions){
 $k="Registry::HKEY_CLASSES_ROOT\$ext\ShellEx\$slot"
 if(!(Test-Path $k) -or (Get-Item $k).GetValue('') -eq $guid){$ext}
})
if(!$available.Count){throw 'Tutte le estensioni hanno un altro gestore.'}
if(!(Test-Path $dll)){
 $compiler=Join-Path ([Runtime.InteropServices.RuntimeEnvironment]::GetRuntimeDirectory()) 'csc.exe'
 $stage=New-Item -ItemType Directory -Path (Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString()))
 try{
  & $compiler /nologo /target:library /platform:anycpu "/out:$stage\MiiShell22.dll" "$PSScriptRoot\Appearance.cs" "$PSScriptRoot\Thumb.cs" "$PSScriptRoot\Background.cs" "$PSScriptRoot\Portrait.cs"
  if($LASTEXITCODE -ne 0){throw 'Compilazione fallita'}
  New-Item -ItemType Directory -Path $folder -Force | Out-Null
  Move-Item "$stage\MiiShell22.dll" $dll
 }finally{if(!(Get-ChildItem $stage.FullName -Force)){Remove-Item -LiteralPath $stage.FullName}}
}
$identity=[Reflection.AssemblyName]::GetAssemblyName($dll)
if($identity.Name -ne 'MiiShell22'){throw 'DLL inattesa'}
if(!(Test-Path $server)){New-Item $server -Force | Out-Null}
Set-Item $server -Value 'mscoree.dll'
Set-ItemProperty $server ThreadingModel Both
Set-ItemProperty $server Class MiiThumb
Set-ItemProperty $server RuntimeVersion v4.0.30319
Set-ItemProperty $server Assembly $identity.FullName
Set-ItemProperty $server CodeBase ([uri]$dll).AbsoluteUri
$null=[Activator]::CreateInstance([type]::GetTypeFromCLSID([guid]$guid))
foreach($ext in $available){
 $k="$root\$ext\ShellEx\$slot"
 if(!(Test-Path $k)){New-Item $k -Force | Out-Null}
 Set-Item $k -Value $guid
}
$available | Set-Content $marker
NotifyShell
GetMiiState
