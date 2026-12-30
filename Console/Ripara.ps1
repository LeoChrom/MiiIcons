. "$PSScriptRoot\Common.ps1"
if(!(ConfirmMii 'Riparazione' "Ripristinare la DLL e le associazioni incomplete per questo account? I Mii e i PNG esistenti resteranno sul PC. Se manca la scelta online, l'app partirà offline. Potrai scegliere Attiva online nella console.")){return}
& "$PSScriptRoot\RepairCore.ps1"
