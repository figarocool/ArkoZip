# ARKOZIP - Libreria DLL per Compressione ZIP

## 📋 Panoramica

ARKOZIP è una libreria DLL sviluppata in Delphi che fornisce funzionalità avanzate di compressione ZIP per applicazioni esterne. La libreria supporta due modalità principali di compressione e include un'interfaccia utente per il monitoraggio del progresso.

## ✨ Caratteristiche Principali

- **Compressione di cartelle complete**: Comprime intere cartelle mantenendo la struttura delle directory
- **Compressione di liste di file**: Comprime file specifici tramite lista CSV
- **Interfaccia utente integrata**: Progress bar e label per monitorare l'operazione
- **Supporto per interruzione**: Possibilità di interrompere l'operazione in corso
- **Gestione memoria ottimizzata**: Gestione corretta della memoria per applicazioni DLL
- **Compatibilità Windows**: Supporta Windows 32-bit e 64-bit

## 🏗️ Architettura del Progetto

### File Principali

- **`arkozip.dpr`** - File principale della DLL con le procedure esportate
- **`unit1.pas`** - Form principale per la gestione dell'interfaccia utente
- **`System.Zipper.pas`** - Libreria ZIP personalizzata con funzionalità aggiuntive
- **`arkozip.dproj`** - File di progetto Delphi

### Struttura Directory

```
DelphiZipXojo/
├── arkozip.dpr              # File principale DLL
├── arkozip.dproj            # File progetto Delphi
├── unit1.pas                # Form principale
├── unit1.fmx                # Form design file
├── System.Zipper.pas        # Libreria ZIP personalizzata
├── Win32/                   # Build 32-bit
│   ├── Debug/
│   └── Release/
├── Win64/                   # Build 64-bit
│   └── Release/
└── __history/               # File di backup
```

## 🚀 Funzionalità

### Procedure Esportate

#### `zipfolder(cartella, nomefile)`
Comprime un'intera cartella in un file ZIP.

**Parametri:**
- `cartella`: PAnsiChar - Percorso della cartella da comprimere
- `nomefile`: PAnsiChar - Nome del file ZIP di destinazione

**Esempio di utilizzo:**
```pascal
zipfolder('C:\MiaCartella', 'C:\Output\archivio.zip');
```

#### `zipfilelist(entratacsv, delimitator, nomefile)`
Comprime una lista di file specificata tramite CSV.

**Parametri:**
- `entratacsv`: PAnsiChar - Stringa CSV con i percorsi dei file
- `delimitator`: PAnsiChar - Carattere delimitatore (es. ';', ',')
- `nomefile`: PAnsiChar - Nome del file ZIP di destinazione

**Esempio di utilizzo:**
```pascal
zipfilelist('C:\file1.txt;C:\file2.txt;C:\cartella', ';', 'C:\Output\archivio.zip');
```

## 🛠️ Installazione e Configurazione

### Prerequisiti

- Delphi 10.3 Rio o superiore
- Windows 7 o superiore
- .NET Framework 4.0 o superiore (per alcune funzionalità)

### Compilazione

1. Aprire il progetto `arkozip.dproj` in Delphi
2. Selezionare la configurazione desiderata (Debug/Release)
3. Selezionare la piattaforma (Win32/Win64)
4. Compilare il progetto (F9 o Build)

### Output

La compilazione genera:
- `arkozip.dll` - Libreria principale
- File di supporto nella directory di output

## 📖 Utilizzo

### Integrazione in Applicazioni

La DLL può essere utilizzata da qualsiasi linguaggio di programmazione che supporti l'interfaccia DLL standard:

#### C/C++
```c
// Dichiarazione delle funzioni
extern "C" __declspec(dllimport) void __stdcall zipfolder(const char* cartella, const char* nomefile);
extern "C" __declspec(dllimport) void __stdcall zipfilelist(const char* entratacsv, const char* delimitator, const char* nomefile);

// Utilizzo
zipfolder("C:\\MiaCartella", "C:\\Output\\archivio.zip");
```

#### C#
```csharp
[DllImport("arkozip.dll", CallingConvention = CallingConvention.StdCall)]
public static extern void zipfolder(string cartella, string nomefile);

[DllImport("arkozip.dll", CallingConvention = CallingConvention.StdCall)]
public static extern void zipfilelist(string entratacsv, string delimitator, string nomefile);

// Utilizzo
zipfolder(@"C:\MiaCartella", @"C:\Output\archivio.zip");
```

#### Python
```python
import ctypes

# Carica la DLL
arkozip = ctypes.CDLL('arkozip.dll')

# Definisce i tipi di parametri
arkozip.zipfolder.argtypes = [ctypes.c_char_p, ctypes.c_char_p]
arkozip.zipfilelist.argtypes = [ctypes.c_char_p, ctypes.c_char_p, ctypes.c_char_p]

# Utilizzo
arkozip.zipfolder(b'C:\\MiaCartella', b'C:\\Output\\archivio.zip')
```

## 🔧 Configurazione Avanzata

### Gestione della Memoria

La DLL utilizza la gestione memoria condivisa di Delphi. Per applicazioni che non utilizzano Delphi, è necessario:

1. Distribuire `BORLNDMM.DLL` insieme alla libreria
2. Utilizzare parametri `PChar` invece di stringhe per evitare problemi di memoria

### Interruzione delle Operazioni

La libreria supporta l'interruzione delle operazioni di compressione:

- **Interfaccia utente**: Pulsante "Stop" nel form
- **Programmatica**: Chiamata alla procedura `stopALL()`

## 📊 Monitoraggio del Progresso

La libreria include un'interfaccia utente integrata che mostra:

- **Progress Bar**: Indicatore di avanzamento dell'operazione
- **File corrente**: Nome del file in elaborazione
- **Nome archivio**: Nome del file ZIP di destinazione

## 🐛 Risoluzione Problemi

### Problemi Comuni

1. **Errore di memoria**: Assicurarsi che `BORLNDMM.DLL` sia presente
2. **File non trovato**: Verificare i percorsi dei file e cartelle
3. **Accesso negato**: Verificare i permessi di scrittura nella directory di destinazione

### Log e Debug

La libreria include funzionalità di debug integrate:
- Messaggi di stato nell'interfaccia utente
- Gestione degli errori con try-catch
- Log delle operazioni di compressione

## 📝 Changelog

### Versione 1.0 (2024)
- Rilascio iniziale
- Supporto per compressione di cartelle
- Supporto per compressione di liste di file
- Interfaccia utente integrata
- Gestione dell'interruzione delle operazioni

## 👨‍💻 Autore

**Stefano Basile**
- Sviluppo della libreria principale
- Modifiche alla libreria System.Zipper
- Implementazione delle funzionalità di interruzione

## 📄 Licenza

Questo progetto è rilasciato sotto licenza proprietaria. Per informazioni sulla licenza, contattare l'autore.

## 🤝 Contributi

Per contribuire al progetto:

1. Fork del repository
2. Creazione di un branch per la feature
3. Commit delle modifiche
4. Push al branch
5. Creazione di una Pull Request

## 📞 Supporto

Per supporto tecnico o domande:

- Creare un issue nel repository
- Contattare l'autore direttamente
- Consultare la documentazione tecnica

## 🔗 Link Utili

- [Documentazione Delphi](https://docwiki.embarcadero.com/)
- [Specifica formato ZIP](https://pkware.cachefly.net/webdocs/casestudies/APPNOTE.TXT)
- [Guida alle DLL in Delphi](https://docwiki.embarcadero.com/RADStudio/en/Creating_DLLs)

---

*Ultima modifica: 2024*
