. "$PSScriptRoot\Common.ps1"
try {
 if(!(Test-Path $marker)){throw 'Installazione di questo pacchetto assente.'}
 $message=@"
Vuoi disinstallare Mii Icons per il tuo account?

Verranno disabilitate le richieste online del gestore. Una richiesta a Nintendo già iniziata può terminare. Lo script rimuoverà le registrazioni del componente dal registro del tuo utente, la DLL e i ritratti generati in
$folder

I file Mii originali resteranno al loro posto. Windows potrebbe mostrare ancora qualche icona salvata nella propria cache.
"@
 if(!(ConfirmMii 'Disinstallazione' $message)){return}
 if(Test-Path "$folder\online-v2.enabled"){Remove-Item "$folder\online-v2.enabled"}
 StopMiiWatch
 foreach($ext in $extensions){
  $key="$root\$ext\ShellEx\$slot"
  if((Test-Path $key) -and (Get-Item $key).GetValue('') -eq $guid){Remove-Item -LiteralPath $key}
 }
 if((Test-Path $server) -and ((Get-Item $server).GetValue('CodeBase') -eq ([uri]"$folder\MiiShell22.dll").AbsoluteUri)){
  Remove-Item -LiteralPath $server
  if((Get-Item "$root\CLSID\$guid").SubKeyCount -eq 0){Remove-Item -LiteralPath "$root\CLSID\$guid"}
 }
 NotifyShell
 Get-ChildItem $folder -File | Where-Object {$_.Name -match '^[a-f0-9]{94}\.png$'} | Remove-Item
 if(Test-Path "$folder\MiiShell22.dll"){Remove-Item -LiteralPath "$folder\MiiShell22.dll"}
 Remove-Item -LiteralPath $marker
 Write-Host 'Disinstallazione completata.'
} catch {if($global:MiiWindow){throw};Write-Warning $_.Exception.Message; Write-Host 'Se la DLL e in uso, riavvia e riprova.'}
if(!$global:MiiWindow){Read-Host 'Premi Invio per chiudere'}
