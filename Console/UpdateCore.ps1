. "$PSScriptRoot\Common.ps1"
if(!(Test-Path $marker)){throw 'Installazione mancante'}
$upgradingShell=Test-Path "$root\CLSID\$v21\InprocServer32"
$oldFile='Thumb.dll'
if($upgradingShell){$legacy=$v21;$oldFile='MiiShell.dll'}
$legacyServer="$root\CLSID\$legacy\InprocServer32"
if(Test-Path $server){throw 'Versione nativa presente. Usa Online.ps1 o Offline.ps1.'}
if((Get-Item $legacyServer).GetValue('CodeBase') -ne ([uri]"$folder\$oldFile").AbsoluteUri){throw 'Registrazione inattesa'}
$compiler=Join-Path ([Runtime.InteropServices.RuntimeEnvironment]::GetRuntimeDirectory()) 'csc.exe'
$stage=New-Item -ItemType Directory -Path (Join-Path $folder ([guid]::NewGuid().ToString()))
& $compiler /nologo /target:library /platform:anycpu "/out:$stage\MiiShell22.dll" "$PSScriptRoot\Appearance.cs" "$PSScriptRoot\Thumb.cs" "$PSScriptRoot\Background.cs" "$PSScriptRoot\Portrait.cs"
if($LASTEXITCODE -ne 0){throw 'Compilazione fallita'}
$version=[Reflection.AssemblyName]::GetAssemblyName("$stage\MiiShell22.dll").FullName
$owned=@(foreach($ext in $extensions){
 $k="$root\$ext\ShellEx\$slot"
 if((Test-Path $k) -and (Get-Item $k).GetValue('') -eq $legacy){$k}
})
if(!$owned.Count){throw 'Nessuna estensione Mii registrata'}
if(!$upgradingShell){StopMiiWatch}
if(!$upgradingShell -and (Test-Path "$folder\watch.lock")){throw 'Monitoraggio occupato. Riprova tra 30 secondi.'}
Move-Item "$stage\MiiShell22.dll" "$folder\MiiShell22.dll"
try{
 New-Item $server -Force | Out-Null
 Set-Item $server -Value 'mscoree.dll'
 Set-ItemProperty $server ThreadingModel Both
 Set-ItemProperty $server Class MiiThumb
 Set-ItemProperty $server RuntimeVersion v4.0.30319
 Set-ItemProperty $server Assembly $version
 Set-ItemProperty $server CodeBase ([uri]"$folder\MiiShell22.dll").AbsoluteUri
 $null=[Activator]::CreateInstance([type]::GetTypeFromCLSID([guid]$guid))
 if(!$upgradingShell){New-Item "$folder\online-v2.enabled" -ItemType File -Force | Out-Null}
 foreach($k in $owned){Set-Item $k -Value $guid}
 NotifyShell
}catch{
 foreach($k in $owned){if((Get-Item $k).GetValue('') -eq $guid){Set-Item $k -Value $legacy}}
 if(Test-Path $server){Remove-Item -LiteralPath $server}
 throw
}
Remove-Item -LiteralPath $legacyServer
if((Get-Item "$root\CLSID\$legacy").SubKeyCount -eq 0){Remove-Item -LiteralPath "$root\CLSID\$legacy"}
Remove-Item -LiteralPath "$folder\$oldFile" -ErrorAction SilentlyContinue
Remove-Item -LiteralPath $stage.FullName
Write-Host 'Aggiornamento completato. Apri una cartella con icone grandi.'