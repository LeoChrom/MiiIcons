. "$PSScriptRoot\Common.ps1"
if(!(Test-Path $marker)){throw 'Installazione mancante'}
if(!(ConfirmMii 'Generazione online' $privacy)){return}
New-Item "$folder\online-v2.enabled" -ItemType File -Force | Out-Null
NotifyShell