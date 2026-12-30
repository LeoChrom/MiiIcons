param([switch]$Preview)
$ErrorActionPreference='Stop'
$base=$PSScriptRoot
. "$base\Common.ps1"
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase,System.Windows.Forms
[xml]$layout=Get-Content -LiteralPath "$base\Console.xaml" -Raw -Encoding UTF8
$global:MiiWindow=[Windows.Markup.XamlReader]::Load([Xml.XmlNodeReader]::new($layout))
$ui=@{}
foreach($node in $layout.SelectNodes("//*")){
 $name=$node.GetAttribute('Name','http://schemas.microsoft.com/winfx/2006/xaml')
 if(!$name){continue}
 $ui[$name]=$global:MiiWindow.FindName($name)
}
function ReportError($problem){
 $ui.Status.Text=$problem.Exception.GetBaseException().Message
 [void][Windows.MessageBox]::Show($global:MiiWindow,$ui.Status.Text,'Mii Icons','OK','Warning')
}
function RefreshPanel {
 $state=GetMiiState
 $active=$state -eq "Attivo"

 $online=Test-Path "$folder\online-v2.enabled"
 $ui.Open.IsEnabled=Test-Path $folder
 $ui.Choose.IsEnabled=$active
 $ui.Refresh.IsEnabled=$active
 $ui.Manage.Visibility='Visible'
 if($active){
  $ui.Manage.Content='Gestisci'
  $ui.State.Text='ESPLORA FILE   /   ATTIVO'
  if($online){
   $ui.Heading.Text='Anteprime automatiche'
   $ui.Explain.Text='Apri una cartella con icone grandi. Per i ritratti mancanti Windows invia i dati del personaggio a Nintendo e salva il PNG sul PC.'
   $ui.Mode.Content='Passa offline'
  }else{
   $ui.Heading.Text='Modalità offline'
   $ui.Explain.Text='Windows mostra i ritratti già salvati sul PC. Per creare nuove miniature serve la connessione a Nintendo.'
   $ui.Mode.Content='Attiva online'
  }
 }else{
  $ui.Manage.Visibility='Collapsed'
  $ui.State.Text='ESPLORA FILE   /   CONFIGURAZIONE'
  $ui.Heading.Text='Porta i Mii in Esplora file'
  $ui.Explain.Text='Il componente crea miniature trasparenti quando Windows le richiede, anche per i file già presenti in altre cartelle.'
  $ui.Mode.Content='Installa'
  $ui.Mode.Content=$state
  if($state -eq 'Ripara'){
   $ui.Heading.Text='Installazione incompleta'
   $ui.Explain.Text='Windows conserva solo parte del componente. Ripara ripristina le miniature e conserva i PNG locali.'
  }
 }
 $ui.Gallery.Children.Clear()
 $images=@(Get-ChildItem -LiteralPath $folder -File -Filter *.png -ErrorAction SilentlyContinue | Where-Object Name -Match '^[a-f0-9]{94}\.png$' | Sort-Object LastWriteTime -Descending)
 $ui.CountLabel.Text="Ritratti salvati   |   $($images.Count)"
 $ui.Empty.Text=''
 if(!$images.Count){$ui.Empty.Text='Qui vedrai i ritratti quando Windows richiederà le prime miniature.'}
 foreach($file in $images | Select-Object -First 60){
  try{
   $pic=[Windows.Media.Imaging.BitmapImage]::new()
   $pic.BeginInit()
   $pic.CacheOption='OnLoad'
   $pic.CreateOptions='IgnoreImageCache'
   $pic.DecodePixelWidth=160
   $pic.UriSource=[uri]$file.FullName
   $pic.EndInit()
   $pic.Freeze()
   $image=[Windows.Controls.Image]::new()
   $image.Source=$pic
   $image.Height=124
   $image.Width=116
   $tile=[Windows.Controls.Button]::new()
   $tile.Content=$image
   $tile.Margin='5'
   $tile.Padding='10,6'
   $tile.Background='#EDF4F7'
   $tile.Tag=$file.FullName
   $tile.ToolTip='Mostra il PNG nella cartella locale'
   $tile.Add_Click({param($sender,$eventArgs) Start-Process explorer.exe -ArgumentList ('/select,"'+$sender.Tag+'"')})
   [void]$ui.Gallery.Children.Add($tile)
  }catch{continue}
 }
 if($images.Count -gt 60){$ui.CountLabel.Text+='  (ultimi 60)'}
}
function DoAction($action){
 try{
  $global:MiiWindow.Cursor='Wait'
  & "$base\$action.ps1" | Out-Null
  RefreshPanel
  $ui.Status.Text='Stato aggiornato. Se restano icone vecchie, premi F5 nella cartella.'
 }catch{ReportError $_}finally{$global:MiiWindow.Cursor=$null}
}
$ui.Mode.Add_Click({
 switch($ui.Mode.Content){
  'Ripara'{DoAction 'Ripara'}
  'Installa'{DoAction 'Installa'}
  'Aggiorna'{DoAction 'Aggiorna'}
  'Passa offline'{DoAction 'Offline'}
  'Attiva online'{DoAction 'Online'}
 }
})
$menu=[Windows.Controls.ContextMenu]::new()
$uninstall=[Windows.Controls.MenuItem]::new()
$uninstall.Header='Disinstalla Mii Icons...'
$uninstall.Add_Click({DoAction 'Disinstalla'})
[void]$menu.Items.Add($uninstall)
$ui.Manage.Add_Click({$menu.PlacementTarget=$ui.Manage;$menu.Placement='Bottom';$menu.IsOpen=$true})
$ui.Open.Add_Click({Start-Process explorer.exe -ArgumentList ('"'+$folder+'"')})
$ui.Reload.Add_Click({RefreshPanel})
$ui.Refresh.Add_Click({
 try{NotifyShell;RefreshPanel;$ui.Status.Text='Aggiornamento richiesto a Windows. Premi F5 nella cartella per rivedere le icone.'}catch{ReportError $_}
})
$ui.Info.Add_Click({
 [void][Windows.MessageBox]::Show($global:MiiWindow,"Scegli Icone grandi o molto grandi in Esplora file. Puoi anche selezionare più Mii con Scegli file Mii. Clicca su un ritratto per trovare il suo PNG sul PC.

$privacy

Puoi chiudere questa finestra. Per sospendere gli invii seleziona Passa offline.",'Mii Icons · Privacy e guida','OK','Information')
})
$timer=[Windows.Threading.DispatcherTimer]::new()
$timer.Interval=[timespan]::FromMilliseconds(300)
$script:task=$null
$timer.Add_Tick({
 if(!$script:task.handle.IsCompleted){return}
 $timer.Stop()
 try{
  $result=$script:task.ps.EndInvoke($script:task.handle)
  $ui.Status.Text=($result -join ' ')
  RefreshPanel
 }catch{ReportError $_}finally{
  $script:task.ps.Dispose()
  $script:task=$null
  $ui.Choose.IsEnabled=$true
  $ui.Manage.IsEnabled=$true
 }
})
$ui.Choose.Add_Click({
 try{
  $dialog=New-Object Windows.Forms.OpenFileDialog
  $dialog.AutoUpgradeEnabled=$false
  $dialog.Multiselect=$true
  $dialog.Filter='Mii|'+(($extensions | ForEach-Object {"*$_"}) -join ';')
  if($dialog.ShowDialog() -ne 'OK'){return}
  $files=$dialog.FileNames
  if((Test-Path "$folder\online-v2.enabled") -and !(ConfirmMii 'Genera miniature' "Elaborare $($files.Count) file selezionati? $privacy")){return}
  $ps=[PowerShell]::Create()
  [void]$ps.AddScript([IO.File]::ReadAllText("$base\SelectFiles.ps1")).AddArgument($folder).AddArgument($files)
  $script:task=@{ps=$ps;handle=$ps.BeginInvoke()}
  $ui.Choose.IsEnabled=$false
  $ui.Manage.IsEnabled=$false
  $ui.Status.Text="Elaborazione di $($files.Count) file in corso..."
  $timer.Start()
 }catch{ReportError $_}
})
$global:MiiWindow.Add_Closing({param($sender,$eventArgs)
 if($script:task){$eventArgs.Cancel=$true;$ui.Status.Text='Attendi la fine della generazione prima di chiudere.'}
})
$ui.Status.Text='Le miniature funzionano anche quando chiudi questa finestra.'
RefreshPanel
if($Preview){
 $global:MiiWindow.Show()
 $global:MiiWindow.UpdateLayout()
 $bmp=[Windows.Media.Imaging.RenderTargetBitmap]::new([int]$global:MiiWindow.ActualWidth,[int]$global:MiiWindow.ActualHeight,96,96,[Windows.Media.PixelFormats]::Pbgra32)
 $bmp.Render($global:MiiWindow)
 $encoder=[Windows.Media.Imaging.PngBitmapEncoder]::new()
 $encoder.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bmp))
 $stream=[IO.File]::Create("$base\..\ui-test.png")
 $encoder.Save($stream)
 $stream.Dispose()
 $ui.CountLabel.Text
 $ui.Gallery.Children.Count
 $global:MiiWindow.Close()
}else{[void]$global:MiiWindow.ShowDialog()}


