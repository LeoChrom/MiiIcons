# MiiIcons

Anteprime dei file Mii in Esplora file per Windows, con console di gestione.

**Proof of Concept (PoC)** sviluppato con l'assistenza di strumenti AI. Il progetto è sperimentale e può contenere bug.

## Funzionalità

- Miniature trasparenti generate su richiesta da Esplora file.
- Console per installazione, riparazione, modalità online/offline e disinstallazione.
- Cache locale dei ritratti PNG.
- Supporto per singoli Mii nei formati compatibili RCD, RSD, FFSD, CFSD e CHARINFO.

## Avvio

Richiede Windows 10/11, Windows PowerShell 5.1 e .NET Framework 4.8.

Apri `Avvia.cmd` e scegli Installa. In Esplora file seleziona Icone grandi o molto grandi.

## Privacy

In modalità online, quando manca un ritratto, i parametri dell'aspetto del Mii vengono inviati a studio.mii.nintendo.com. Il servizio riceve anche l'indirizzo IP. Nomi, identificativi e percorsi restano locali. La modalità offline usa solo la cache.

Il componente è compilato localmente dai sorgenti C# e registrato per l'utente corrente. La console PowerShell può essere chiusa dopo l'uso.

## Note

Progetto indipendente, non affiliato a Nintendo. Il formato CHD non è supportato.

Riferimento per la conversione: [MiiToStudio di Arian Kordi](https://github.com/ariankordi/mii-fusion-experiments/tree/main/MiiToStudio).
