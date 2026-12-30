. "$PSScriptRoot\Common.ps1"
if(!(Test-Path $marker)){throw 'Esegui prima Installa.ps1'}
if((Test-Path $server) -and (Get-Item $server).GetValue('CodeBase') -ne ([uri]"$folder\MiiShell22.dll").AbsoluteUri){throw 'Percorso DLL inatteso'}
if(Test-Path "$root\CLSID\$v21\InprocServer32"){
 if(!(ConfirmMii 'Miniature trasparenti' "Installare la versione 2.2 per correggere lo sfondo nero dopo uno spostamento? La cache PNG e la scelta online o offline saranno conservate.")){return}
}elseif(!(ConfirmMii 'Miniature su richiesta' "Vuoi aggiornare il componente di Esplora file? Il vecchio controllo di Download verrà fermato e il suo collegamento di avvio sarà rimosso. I Mii e i PNG esistenti resteranno sul PC.

$privacy")){return}
& "$PSScriptRoot\UpdateCore.ps1"
if(!$global:MiiWindow){Read-Host 'Invio per chiudere'}