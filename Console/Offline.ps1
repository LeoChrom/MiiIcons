. "$PSScriptRoot\Common.ps1"
if(!(ConfirmMii 'Modalità offline' "Interrompere le nuove richieste a Nintendo? Le richieste già partite possono terminare. Rimarranno disponibili i ritratti locali. Per riattivare usa Online.ps1.")){return}
if(Test-Path "$folder\online-v2.enabled"){Remove-Item -LiteralPath "$folder\online-v2.enabled"}