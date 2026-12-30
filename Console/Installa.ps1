. "$PSScriptRoot\Common.ps1"
try {
 $state=GetMiiState
 if($state -eq 'Ripara'){& "$PSScriptRoot\Ripara.ps1";return}
 if($state -eq 'Aggiorna'){& "$PSScriptRoot\Aggiorna.ps1";return}
 if($state -eq 'Attivo'){Write-Host 'Mii Icons è già attivo. Apri la console per gestirlo.';return}
 $available=@($extensions | Where-Object {!(Test-Path "Registry::HKEY_CLASSES_ROOT\$_\ShellEx\$slot")})
 if(!$available.Count){throw 'Tutte le estensioni hanno gia un gestore.'}
 $compiler=Join-Path ([Runtime.InteropServices.RuntimeEnvironment]::GetRuntimeDirectory()) 'csc.exe'
 if(!(Test-Path $compiler)){throw 'Serve Windows PowerShell 5.1 e .NET Framework 4.8.'}
 $message=@"
Vuoi installare le miniature in Esplora file per il tuo account?

Windows compilerà i sorgenti C# inclusi in MiiShell22.dll e registrerà la DLL nel registro del tuo utente (HKCU). Il componente leggerà i Mii per cercare le immagini locali in
$folder

Estensioni disponibili: $available

$privacy
Per rimuovere il componente conserva questa cartella ed esegui Disinstalla.ps1.
"@
 if(!(ConfirmMii 'Installazione' $message)){return}
 New-Item $folder -ItemType Directory -Force | Out-Null
 $available | Set-Content $marker
 & $compiler /nologo /target:library /platform:anycpu "/out:$folder\MiiShell22.dll" "$PSScriptRoot\Appearance.cs" "$PSScriptRoot\Thumb.cs" "$PSScriptRoot\Background.cs" "$PSScriptRoot\Portrait.cs"
 if($LASTEXITCODE -ne 0){throw 'Compilazione fallita'}
 New-Item "$folder\online-v2.enabled" -ItemType File | Out-Null
 New-Item $server -Force | Out-Null
 Set-Item $server -Value 'mscoree.dll'
 Set-ItemProperty $server ThreadingModel Both
 Set-ItemProperty $server Class MiiThumb
 Set-ItemProperty $server RuntimeVersion v4.0.30319
 Set-ItemProperty $server Assembly ([Reflection.AssemblyName]::GetAssemblyName("$folder\MiiShell22.dll").FullName)
 Set-ItemProperty $server CodeBase ([uri]"$folder\MiiShell22.dll").AbsoluteUri
 $null=[Activator]::CreateInstance([type]::GetTypeFromCLSID([guid]$guid))
 foreach($ext in $available){
  $key="$root\$ext\ShellEx\$slot"
  New-Item $key -Force | Out-Null
  Set-Item $key -Value $guid
 }
 NotifyShell
 Write-Host "Installato per $available. Apri una cartella con icone grandi."
} catch {if($global:MiiWindow){throw};Write-Warning $_.Exception.Message}
if(!$global:MiiWindow){Read-Host 'Premi Invio per chiudere'}
