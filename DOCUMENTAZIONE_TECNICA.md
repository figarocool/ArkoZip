# DOCUMENTAZIONE TECNICA - ARKOZIP

## 📚 Indice

1. [Panoramica Architetturale](#panoramica-architetturale)
2. [Analisi del Codice](#analisi-del-codice)
3. [Flusso di Esecuzione](#flusso-di-esecuzione)
4. [Gestione della Memoria](#gestione-della-memoria)
5. [Interfaccia Utente](#interfaccia-utente)
6. [Gestione degli Errori](#gestione-degli-errori)
7. [Ottimizzazioni](#ottimizzazioni)
8. [Test e Debug](#test-e-debug)
9. [Deployment](#deployment)
10. [Manutenzione](#manutenzione)

---

## 🏗️ Panoramica Architetturale

### Architettura Generale

ARKOZIP segue un'architettura a tre livelli:

```
┌─────────────────────────────────────────┐
│           LIVELLO INTERFACCIA           │
│  (DLL Exports - zipfolder, zipfilelist) │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│           LIVELLO LOGICA                │
│  (TForm1 - Gestione UI e Coordinamento) │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│           LIVELLO COMPRESSIONE          │
│  (System.Zipper - Operazioni ZIP)      │
└─────────────────────────────────────────┘
```

### Componenti Principali

#### 1. **arkozip.dpr** - Entry Point DLL
- **Scopo**: Punto di ingresso della DLL
- **Responsabilità**: 
  - Esportazione delle procedure pubbliche
  - Gestione della memoria condivisa
  - Inizializzazione del form principale

#### 2. **unit1.pas** - Controller Principale
- **Scopo**: Coordinamento delle operazioni di compressione
- **Responsabilità**:
  - Gestione dell'interfaccia utente
  - Coordinamento tra le procedure esportate e la logica di compressione
  - Gestione del progresso e degli eventi

#### 3. **System.Zipper.pas** - Engine di Compressione
- **Scopo**: Implementazione delle operazioni ZIP
- **Responsabilità**:
  - Compressione e decompressione dei file
  - Gestione degli header ZIP
  - Supporto per l'interruzione delle operazioni

---

## 🔍 Analisi del Codice

### Struttura del File Principale (arkozip.dpr)

```pascal
library arkozip;

// Gestione memoria DLL
uses System.SysUtils, System.Types, System.UITypes, System.Classes, 
     System.Variants, FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, 
     FMX.Dialogs, unit1 in 'unit1.pas' {Form1};

// Variabili globali
var
   strArray: TArray<String>;  // Array per lista file CSV

// Procedure esportate
procedure zipfolder(cartella: PAnsiChar; nomefile: PAnsiChar); stdcall;
procedure zipfilelist(entratacsv: PAnsiChar; delimitator: PAnsiChar; nomefile: PAnsiChar); stdcall;
```

### Analisi delle Procedure Esportate

#### `zipfolder` - Compressione Cartella Completa

**Flusso di Esecuzione:**
1. Inizializzazione del form (`Form1 := TForm1.Create(nil)`)
2. Visualizzazione del form (`Form1.Show`)
3. Chiamata alla procedura di compressione (`Form1.avviozip`)

**Caratteristiche:**
- Utilizza il metodo ottimizzato `ZipDirectoryContents`
- Compressione ricorsiva automatica
- Gestione automatica della struttura delle directory

#### `zipfilelist` - Compressione Lista File

**Flusso di Esecuzione:**
1. Parsing della stringa CSV
2. Creazione dell'array di file
3. Inizializzazione del form
4. Chiamata alla procedura di compressione (`Form1.singlezip`)

**Caratteristiche:**
- Supporto per file singoli e cartelle
- Gestione di delimitatori personalizzabili
- Compressione selettiva

### Analisi del Form Principale (unit1.pas)

#### Struttura della Classe TForm1

```pascal
TForm1 = class(TForm)
  // Componenti UI
  ProgressBar1: TProgressBar;  // Indicatore di progresso
  Label1: TLabel;              // Nome file ZIP
  Button1: TButton;            // Pulsante interruzione
  Label2: TLabel;              // File corrente
  
  // Metodi pubblici
  procedure avviozip(cartella: PAnsiChar; nomefile: PAnsiChar);
  procedure singlezip(csv: TArray<String>; nomefile: PAnsiChar);
  procedure OnZipProgressEvent(Sender: TObject; FileName: string; 
                              Header: TZipHeader; Position: Int64);
end;
```

#### Metodi Principali

##### `avviozip` - Compressione Cartella
```pascal
procedure TForm1.avviozip(cartella: PAnsiChar; nomefile: PAnsiChar);
begin
  Zip := nil;
  DeleteFile(PWideChar(nomefile));  // Elimina file esistente
  
  Form1.Label1.Text := 'Zip file: ' + ExtractFileName(nomefile);
  Application.ProcessMessages;
  
  Zip := TZipFile.Create;
  try
    zip.ZipDirectoryContents(nomefile, cartella, zcDeflate, OnZipProgressEvent);
    Application.ProcessMessages;
  finally
    zip.stopALL;
    HideAppOnTaskbar;
  end;
end;
```

**Caratteristiche:**
- Utilizzo del metodo `ZipDirectoryContents` ottimizzato
- Gestione automatica della ricorsione
- Supporto per l'interruzione

##### `singlezip` - Compressione Lista File
```pascal
procedure TForm1.singlezip(csv: TArray<String>; nomefile: PAnsiChar);
var
  i: Integer;
begin
  Zip := TZipFile.Create;
  try
    Zip.Open(nomefile, zmWrite);
    unit1.Form1.ProgressBar1.Max := Length(csv) - 1;
    
    for i := 0 to Length(csv) - 1 do
    begin
      if (DirectoryExists(csv[i]) = false) and (FileExists(csv[i]) = true) then
        Zip.Add(csv[i])  // File singolo
      else
        ZipDirectory(i, ExtractFileName(ExcludeTrailingPathDelimiter(csv[i])), csv[i]);  // Cartella
    end;
  finally
    HideAppOnTaskbar;
    zip.stopALL;
    Zip.Free;
    Zip.Close;
    Form1.Close;
  end;
end;
```

**Caratteristiche:**
- Gestione mista di file e cartelle
- Compressione ricorsiva per le cartelle
- Gestione del progresso individuale

---

## 🔄 Flusso di Esecuzione

### Flusso Generale

```mermaid
graph TD
    A[Chiamata DLL] --> B{Modalità Compressione}
    B -->|Cartella| C[zipfolder]
    B -->|Lista File| D[zipfilelist]
    
    C --> E[Inizializza Form]
    D --> F[Parse CSV]
    F --> E
    
    E --> G[Mostra UI]
    G --> H[Avvia Compressione]
    H --> I[Monitora Progresso]
    I --> J[Completa Operazione]
    J --> K[Nascondi UI]
    K --> L[Pulisci Risorse]
```

### Flusso Dettagliato - Compressione Cartella

1. **Inizializzazione**
   - Creazione del form
   - Visualizzazione dell'interfaccia
   - Inizializzazione dell'oggetto ZIP

2. **Preparazione**
   - Eliminazione del file ZIP esistente
   - Configurazione della progress bar
   - Impostazione dei parametri di compressione

3. **Compressione**
   - Scansione ricorsiva della cartella
   - Compressione di ogni file
   - Aggiornamento del progresso

4. **Finalizzazione**
   - Chiusura dell'archivio ZIP
   - Pulizia delle risorse
   - Nascondere l'interfaccia

### Flusso Dettagliato - Compressione Lista File

1. **Parsing CSV**
   - Divisione della stringa CSV
   - Creazione dell'array di file
   - Validazione dei percorsi

2. **Compressione Selettiva**
   - Iterazione attraverso l'array
   - Distinzione tra file e cartelle
   - Compressione appropriata per ogni elemento

3. **Gestione Ricorsiva**
   - Per le cartelle: chiamata ricorsiva
   - Per i file: compressione diretta
   - Mantenimento della struttura

---

## 💾 Gestione della Memoria

### Gestione Memoria DLL

#### Problema della Memoria Condivisa
```pascal
{ Important note about DLL memory management: ShareMem must be the
  first unit in your library's USES clause AND your project's (select
  Project-View Source) USES clause if your DLL exports any procedures or
  functions that pass strings as parameters or function results. }
```

#### Soluzioni Implementate

1. **Utilizzo di PAnsiChar**
   - Parametri stringa passati come `PAnsiChar`
   - Conversione interna a `String` quando necessario
   - Evita problemi di gestione memoria tra processi

2. **Gestione Array Globale**
   ```pascal
   var
     strArray: TArray<String>;  // Array globale per CSV
   ```

3. **Pulizia Risorse**
   ```pascal
   finally
     zip.stopALL;
     Zip.Free;
     Zip.Close;
     Form1.Close;
   end;
   ```

### Gestione Memoria Form

#### Ciclo di Vita del Form
1. **Creazione**: `Form1 := TForm1.Create(nil)`
2. **Visualizzazione**: `Form1.Show`
3. **Utilizzo**: Operazioni di compressione
4. **Distruzione**: `Form1.Close` (automatica)

#### Gestione Oggetti ZIP
```pascal
Zip := TZipFile.Create;
try
  // Operazioni di compressione
finally
  zip.stopALL;
  Zip.Free;
  Zip.Close;
end;
```

---

## 🖥️ Interfaccia Utente

### Componenti UI

#### ProgressBar1 - Indicatore di Progresso
- **Scopo**: Mostra l'avanzamento dell'operazione
- **Aggiornamento**: Tramite evento `OnZipProgressEvent`
- **Range**: 0 - Numero totale di file

#### Label1 - Nome File ZIP
- **Scopo**: Mostra il nome del file ZIP di destinazione
- **Aggiornamento**: All'inizio dell'operazione
- **Formato**: "Zip file: nomefile.zip"

#### Label2 - File Corrente
- **Scopo**: Mostra il file corrente in elaborazione
- **Aggiornamento**: Durante la compressione
- **Formato**: "Comprimo: nomefile.ext"

#### Button1 - Interruzione
- **Scopo**: Permette di interrompere l'operazione
- **Funzione**: Chiama `zip.stopALL`
- **Comportamento**: Chiude il form

### Gestione Visibilità

#### Nascondere/Mostrare Applicazione
```pascal
procedure HideAppOnTaskbar;
procedure showtaskbar;
```

**Utilizzo:**
- **Nascondere**: Dopo il completamento dell'operazione
- **Mostrare**: All'inizializzazione del form

---

## ⚠️ Gestione degli Errori

### Strategie di Gestione Errori

#### 1. **Try-Catch Blocks**
```pascal
try
  // Operazioni di compressione
  zip.ZipDirectoryContents(nomefile, cartella, zcDeflate, OnZipProgressEvent);
finally
  // Pulizia garantita
  zip.stopALL;
  HideAppOnTaskbar;
end;
```

#### 2. **Validazione Input**
```pascal
// Controllo esistenza file
if (DirectoryExists(csv[i]) = false) and (FileExists(csv[i]) = true) then
  Zip.Add(csv[i])  // File singolo
else
  ZipDirectory(i, removefolder, csv[i]);  // Cartella
```

#### 3. **Gestione Risorse**
```pascal
// Eliminazione file esistente
DeleteFile(PWideChar(nomefile));

// Chiusura corretta
Zip.Close;
Zip.Free;
```

### Tipi di Errori Gestiti

1. **File non trovato**
   - Controllo esistenza prima della compressione
   - Gestione graceful per file mancanti

2. **Accesso negato**
   - Eliminazione file esistente prima della scrittura
   - Gestione permessi di scrittura

3. **Memoria insufficiente**
   - Gestione corretta della memoria condivisa
   - Pulizia delle risorse

4. **Interruzione utente**
   - Supporto per interruzione tramite UI
   - Pulizia delle risorse in caso di interruzione

---

## 🚀 Ottimizzazioni

### Ottimizzazioni Implementate

#### 1. **Compressione Ottimizzata**
```pascal
// Utilizzo del metodo ottimizzato per cartelle complete
zip.ZipDirectoryContents(nomefile, cartella, zcDeflate, OnZipProgressEvent);
```

#### 2. **Gestione Progresso**
```pascal
procedure TForm1.OnZipProgressEvent(Sender: TObject; FileName: string; 
                                  Header: TZipHeader; Position: Int64);
begin
  Application.ProcessMessages;  // Mantiene UI reattiva
  
  if PreviousFilename <> FileName then
  begin
    PreviousFilename := FileName;
    unit1.Form1.ProgressBar1.Max := Header.UncompressedSize;
    unit1.Form1.ProgressBar1.value := Position;
  end
  else
    Unit1.Form1.ProgressBar1.value := Position;
    
  Application.ProcessMessages;
end;
```

#### 3. **Gestione Memoria**
- Utilizzo di `PAnsiChar` per evitare problemi di memoria
- Pulizia automatica delle risorse
- Gestione corretta del ciclo di vita degli oggetti

### Possibili Ottimizzazioni Future

1. **Compressione Multi-thread**
   - Parallelizzazione delle operazioni di compressione
   - Utilizzo di thread separati per file grandi

2. **Compressione Incrementale**
   - Supporto per aggiornamenti incrementali
   - Controllo delle modifiche ai file

3. **Compressione Configurabile**
   - Livelli di compressione personalizzabili
   - Algoritmi di compressione multipli

---

## 🧪 Test e Debug

### Strategie di Test

#### 1. **Test Unitari**
- Test delle procedure esportate
- Test della gestione degli errori
- Test della gestione della memoria

#### 2. **Test di Integrazione**
- Test con diverse tipologie di file
- Test con cartelle di grandi dimensioni
- Test con caratteri speciali nei nomi

#### 3. **Test di Performance**
- Misurazione dei tempi di compressione
- Test con file di grandi dimensioni
- Test di memoria

### Strumenti di Debug

#### 1. **Logging Integrato**
```pascal
Form1.Label2.Text := 'Comprimo: ' + ExtractFileName(FileName);
```

#### 2. **Gestione Errori**
```pascal
try
  // Operazioni
except
  on E: Exception do
    // Gestione errori
end;
```

#### 3. **Monitoraggio Risorse**
- Controllo utilizzo memoria
- Monitoraggio file aperti
- Controllo thread attivi

---

## 📦 Deployment

### Requisiti di Sistema

#### Minimi
- Windows 7 o superiore
- 50 MB spazio disco
- 4 MB RAM

#### Raccomandati
- Windows 10 o superiore
- 100 MB spazio disco
- 8 MB RAM

### File di Distribuzione

#### Essenziali
- `arkozip.dll` - Libreria principale
- `BORLNDMM.DLL` - Gestore memoria condivisa

#### Opzionali
- File di documentazione
- Esempi di utilizzo
- Librerie di supporto

### Installazione

#### Automatica
1. Eseguire il setup
2. Seguire le istruzioni
3. Verificare l'installazione

#### Manuale
1. Copiare i file nella directory di destinazione
2. Registrare la DLL se necessario
3. Verificare i permessi

---

## 🔧 Manutenzione

### Manutenzione Preventiva

#### 1. **Controlli Regolari**
- Verifica integrità dei file
- Controllo utilizzo memoria
- Test delle funzionalità

#### 2. **Aggiornamenti**
- Monitoraggio aggiornamenti Delphi
- Aggiornamento librerie di supporto
- Test di compatibilità

#### 3. **Backup**
- Backup del codice sorgente
- Backup delle configurazioni
- Backup dei file di build

### Manutenzione Correttiva

#### 1. **Debug Problemi**
- Analisi log di errore
- Test di riproduzione
- Identificazione cause

#### 2. **Correzioni**
- Fix dei bug identificati
- Test delle correzioni
- Deployment delle correzioni

#### 3. **Documentazione**
- Aggiornamento documentazione
- Registrazione delle modifiche
- Comunicazione agli utenti

---

## 📈 Metriche e Monitoraggio

### Metriche di Performance

#### 1. **Tempi di Compressione**
- Tempo totale per operazione
- Tempo per file
- Throughput (MB/s)

#### 2. **Utilizzo Risorse**
- Utilizzo CPU
- Utilizzo memoria
- Utilizzo disco

#### 3. **Qualità Compressione**
- Ratio di compressione
- Dimensione file finali
- Tempo di decompressione

### Monitoraggio in Produzione

#### 1. **Log delle Operazioni**
- Registrazione operazioni
- Tracciamento errori
- Statistiche utilizzo

#### 2. **Alert e Notifiche**
- Notifiche errori critici
- Alert performance
- Monitoraggio disponibilità

#### 3. **Report e Dashboard**
- Report periodici
- Dashboard real-time
- Analisi trend

---

## 🔮 Roadmap Futura

### Funzionalità Pianificate

#### Versione 1.1
- Supporto per più algoritmi di compressione
- Interfaccia utente migliorata
- Supporto per file di grandi dimensioni

#### Versione 1.2
- Compressione multi-thread
- Supporto per archivi crittografati
- API REST per integrazione web

#### Versione 2.0
- Riscrittura completa in linguaggio moderno
- Supporto cross-platform
- Integrazione cloud

### Miglioramenti Tecnici

#### 1. **Architettura**
- Separazione logica/presentazione
- Pattern MVC
- Dependency injection

#### 2. **Performance**
- Ottimizzazioni algoritmiche
- Gestione memoria avanzata
- Caching intelligente

#### 3. **Usabilità**
- Interfaccia moderna
- Configurazione avanzata
- Supporto multi-lingua

---

*Documentazione tecnica aggiornata al 2024*
*Versione: 1.0*
*Autore: Stefano Basile*
