# ESEMPI DI UTILIZZO - ARKOZIP

## 📚 Indice

1. [Esempi Base](#esempi-base)
2. [Esempi Avanzati](#esempi-avanzati)
3. [Integrazione con Linguaggi](#integrazione-con-linguaggi)
4. [Casi d'Uso Reali](#casi-duso-reali)
5. [Troubleshooting](#troubleshooting)

---

## 🚀 Esempi Base

### Esempio 1: Compressione di una Cartella

#### C/C++
```c
#include <windows.h>

// Dichiarazione della funzione
typedef void (__stdcall *ZipFolderFunc)(const char* cartella, const char* nomefile);

int main() {
    // Carica la DLL
    HMODULE hDll = LoadLibrary(L"arkozip.dll");
    if (hDll == NULL) {
        printf("Errore nel caricamento della DLL\n");
        return 1;
    }
    
    // Ottieni l'indirizzo della funzione
    ZipFolderFunc zipfolder = (ZipFolderFunc)GetProcAddress(hDll, "zipfolder");
    if (zipfolder == NULL) {
        printf("Errore nel caricamento della funzione\n");
        FreeLibrary(hDll);
        return 1;
    }
    
    // Comprimi la cartella
    zipfolder("C:\\MiaCartella", "C:\\Output\\archivio.zip");
    
    // Libera la DLL
    FreeLibrary(hDll);
    return 0;
}
```

#### C#
```csharp
using System;
using System.Runtime.InteropServices;

class Program {
    [DllImport("arkozip.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern void zipfolder(string cartella, string nomefile);
    
    [DllImport("arkozip.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern void zipfilelist(string entratacsv, string delimitator, string nomefile);
    
    static void Main() {
        try {
            // Esempio 1: Compressione cartella
            Console.WriteLine("Comprimo la cartella...");
            zipfolder(@"C:\MiaCartella", @"C:\Output\archivio.zip");
            Console.WriteLine("Compressione completata!");
            
        } catch (Exception ex) {
            Console.WriteLine($"Errore: {ex.Message}");
        }
    }
}
```

#### Python
```python
import ctypes
import os

def compress_folder(folder_path, zip_path):
    """Comprime una cartella in un file ZIP"""
    try:
        # Carica la DLL
        arkozip = ctypes.CDLL('arkozip.dll')
        
        # Definisce i tipi di parametri
        arkozip.zipfolder.argtypes = [ctypes.c_char_p, ctypes.c_char_p]
        arkozip.zipfolder.restype = None
        
        # Converte i percorsi in bytes
        folder_bytes = folder_path.encode('utf-8')
        zip_bytes = zip_path.encode('utf-8')
        
        # Chiama la funzione
        arkozip.zipfolder(folder_bytes, zip_bytes)
        
        print(f"Cartella {folder_path} compressa in {zip_path}")
        
    except Exception as e:
        print(f"Errore durante la compressione: {e}")

# Utilizzo
if __name__ == "__main__":
    compress_folder(r"C:\MiaCartella", r"C:\Output\archivio.zip")
```

### Esempio 2: Compressione di una Lista di File

#### C#
```csharp
using System;
using System.Collections.Generic;

class Program {
    [DllImport("arkozip.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern void zipfilelist(string entratacsv, string delimitator, string nomefile);
    
    static void Main() {
        // Lista di file da comprimere
        List<string> files = new List<string> {
            @"C:\Documenti\file1.txt",
            @"C:\Documenti\file2.pdf",
            @"C:\Immagini\foto1.jpg",
            @"C:\Immagini\foto2.png"
        };
        
        // Crea la stringa CSV
        string csvFiles = string.Join(";", files);
        
        // Comprimi la lista
        zipfilelist(csvFiles, ";", @"C:\Output\archivio_file.zip");
        
        Console.WriteLine("Compressione completata!");
    }
}
```

#### Python
```python
import ctypes

def compress_file_list(file_list, zip_path, delimiter=";"):
    """Comprime una lista di file in un file ZIP"""
    try:
        # Carica la DLL
        arkozip = ctypes.CDLL('arkozip.dll')
        
        # Definisce i tipi di parametri
        arkozip.zipfilelist.argtypes = [ctypes.c_char_p, ctypes.c_char_p, ctypes.c_char_p]
        arkozip.zipfilelist.restype = None
        
        # Crea la stringa CSV
        csv_string = delimiter.join(file_list)
        
        # Converte in bytes
        csv_bytes = csv_string.encode('utf-8')
        delimiter_bytes = delimiter.encode('utf-8')
        zip_bytes = zip_path.encode('utf-8')
        
        # Chiama la funzione
        arkozip.zipfilelist(csv_bytes, delimiter_bytes, zip_bytes)
        
        print(f"Lista file compressa in {zip_path}")
        
    except Exception as e:
        print(f"Errore durante la compressione: {e}")

# Utilizzo
files = [
    r"C:\Documenti\file1.txt",
    r"C:\Documenti\file2.pdf",
    r"C:\Immagini\foto1.jpg"
]

compress_file_list(files, r"C:\Output\archivio_file.zip")
```

---

## 🔧 Esempi Avanzati

### Esempio 3: Compressione con Gestione Errori

#### C#
```csharp
using System;
using System.IO;

class AdvancedZipExample {
    [DllImport("arkozip.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern void zipfolder(string cartella, string nomefile);
    
    [DllImport("arkozip.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern void zipfilelist(string entratacsv, string delimitator, string nomefile);
    
    public static bool CompressFolderWithValidation(string sourceFolder, string zipPath) {
        try {
            // Validazione input
            if (!Directory.Exists(sourceFolder)) {
                Console.WriteLine($"Cartella sorgente non trovata: {sourceFolder}");
                return false;
            }
            
            // Crea la directory di destinazione se non esiste
            string destDir = Path.GetDirectoryName(zipPath);
            if (!Directory.Exists(destDir)) {
                Directory.CreateDirectory(destDir);
            }
            
            // Elimina il file ZIP esistente se presente
            if (File.Exists(zipPath)) {
                File.Delete(zipPath);
                Console.WriteLine($"File esistente eliminato: {zipPath}");
            }
            
            // Comprimi la cartella
            Console.WriteLine($"Comprimo {sourceFolder} in {zipPath}...");
            zipfolder(sourceFolder, zipPath);
            
            // Verifica che il file sia stato creato
            if (File.Exists(zipPath)) {
                FileInfo zipInfo = new FileInfo(zipPath);
                Console.WriteLine($"Compressione completata! Dimensione: {zipInfo.Length} bytes");
                return true;
            } else {
                Console.WriteLine("Errore: File ZIP non creato");
                return false;
            }
            
        } catch (Exception ex) {
            Console.WriteLine($"Errore durante la compressione: {ex.Message}");
            return false;
        }
    }
    
    static void Main() {
        string sourceFolder = @"C:\MiaCartella";
        string zipPath = @"C:\Output\archivio.zip";
        
        if (CompressFolderWithValidation(sourceFolder, zipPath)) {
            Console.WriteLine("Operazione completata con successo!");
        } else {
            Console.WriteLine("Operazione fallita!");
        }
    }
}
```

### Esempio 4: Compressione Batch con Logging

#### C#
```csharp
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;

class BatchCompressionExample {
    [DllImport("arkozip.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern void zipfolder(string cartella, string nomefile);
    
    private static void LogMessage(string message) {
        string logPath = @"C:\Logs\arkozip.log";
        string timestamp = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
        string logEntry = $"[{timestamp}] {message}\n";
        
        File.AppendAllText(logPath, logEntry);
        Console.WriteLine(message);
    }
    
    public static void CompressMultipleFolders(List<string> folders, string outputDir) {
        LogMessage("Inizio compressione batch");
        
        int successCount = 0;
        int errorCount = 0;
        
        foreach (string folder in folders) {
            try {
                string folderName = Path.GetFileName(folder);
                string zipPath = Path.Combine(outputDir, $"{folderName}.zip");
                
                LogMessage($"Comprimo {folder} in {zipPath}");
                
                zipfolder(folder, zipPath);
                
                if (File.Exists(zipPath)) {
                    FileInfo zipInfo = new FileInfo(zipPath);
                    LogMessage($"✓ Completato: {zipPath} ({zipInfo.Length} bytes)");
                    successCount++;
                } else {
                    LogMessage($"✗ Errore: File non creato per {folder}");
                    errorCount++;
                }
                
            } catch (Exception ex) {
                LogMessage($"✗ Errore per {folder}: {ex.Message}");
                errorCount++;
            }
        }
        
        LogMessage($"Compressione batch completata. Successi: {successCount}, Errori: {errorCount}");
    }
    
    static void Main() {
        List<string> folders = new List<string> {
            @"C:\Documenti\Progetto1",
            @"C:\Documenti\Progetto2",
            @"C:\Immagini\Vacanze",
            @"C:\Musica\Playlist"
        };
        
        string outputDir = @"C:\Archivi";
        
        // Crea la directory di output se non esiste
        if (!Directory.Exists(outputDir)) {
            Directory.CreateDirectory(outputDir);
        }
        
        CompressMultipleFolders(folders, outputDir);
    }
}
```

---

## 🌐 Integrazione con Linguaggi

### Esempio 5: Integrazione con Node.js

#### JavaScript (Node.js)
```javascript
const ffi = require('ffi-napi');
const path = require('path');

// Carica la DLL
const arkozip = ffi.Library('arkozip', {
    'zipfolder': ['void', ['string', 'string']],
    'zipfilelist': ['void', ['string', 'string', 'string']]
});

// Funzione per comprimere una cartella
function compressFolder(folderPath, zipPath) {
    return new Promise((resolve, reject) => {
        try {
            console.log(`Comprimo ${folderPath} in ${zipPath}`);
            arkozip.zipfolder(folderPath, zipPath);
            console.log('Compressione completata!');
            resolve();
        } catch (error) {
            console.error('Errore durante la compressione:', error);
            reject(error);
        }
    });
}

// Funzione per comprimere una lista di file
function compressFileList(fileList, zipPath, delimiter = ';') {
    return new Promise((resolve, reject) => {
        try {
            const csvString = fileList.join(delimiter);
            console.log(`Comprimo lista file in ${zipPath}`);
            arkozip.zipfilelist(csvString, delimiter, zipPath);
            console.log('Compressione completata!');
            resolve();
        } catch (error) {
            console.error('Errore durante la compressione:', error);
            reject(error);
        }
    });
}

// Esempio di utilizzo
async function main() {
    try {
        // Compressione cartella
        await compressFolder('C:\\MiaCartella', 'C:\\Output\\archivio.zip');
        
        // Compressione lista file
        const files = [
            'C:\\Documenti\\file1.txt',
            'C:\\Documenti\\file2.pdf',
            'C:\\Immagini\\foto1.jpg'
        ];
        await compressFileList(files, 'C:\\Output\\archivio_file.zip');
        
    } catch (error) {
        console.error('Errore:', error);
    }
}

main();
```

### Esempio 6: Integrazione con PHP

#### PHP
```php
<?php
class ArkoZipWrapper {
    private $dllPath;
    
    public function __construct($dllPath = 'arkozip.dll') {
        $this->dllPath = $dllPath;
    }
    
    /**
     * Comprime una cartella
     */
    public function compressFolder($folderPath, $zipPath) {
        if (!is_dir($folderPath)) {
            throw new Exception("Cartella non trovata: $folderPath");
        }
        
        // Chiama la DLL
        $result = $this->callDLL('zipfolder', $folderPath, $zipPath);
        
        if (!file_exists($zipPath)) {
            throw new Exception("Errore nella creazione del file ZIP");
        }
        
        return $zipPath;
    }
    
    /**
     * Comprime una lista di file
     */
    public function compressFileList($fileList, $zipPath, $delimiter = ';') {
        $csvString = implode($delimiter, $fileList);
        
        // Chiama la DLL
        $result = $this->callDLL('zipfilelist', $csvString, $delimiter, $zipPath);
        
        if (!file_exists($zipPath)) {
            throw new Exception("Errore nella creazione del file ZIP");
        }
        
        return $zipPath;
    }
    
    /**
     * Chiama la DLL tramite COM o exec
     */
    private function callDLL($function, ...$args) {
        // Metodo 1: Tramite COM (se disponibile)
        if (class_exists('COM')) {
            try {
                $shell = new COM('WScript.Shell');
                $command = "rundll32 $this->dllPath,$function " . implode(' ', $args);
                $shell->Run($command, 0, true);
                return true;
            } catch (Exception $e) {
                // Fallback al metodo exec
            }
        }
        
        // Metodo 2: Tramite exec
        $command = "rundll32 $this->dllPath,$function " . implode(' ', $args);
        exec($command, $output, $returnCode);
        
        if ($returnCode !== 0) {
            throw new Exception("Errore nell'esecuzione del comando: $command");
        }
        
        return true;
    }
}

// Esempio di utilizzo
try {
    $arkozip = new ArkoZipWrapper();
    
    // Compressione cartella
    $zipPath = $arkozip->compressFolder('C:\\MiaCartella', 'C:\\Output\\archivio.zip');
    echo "Cartella compressa in: $zipPath\n";
    
    // Compressione lista file
    $files = [
        'C:\\Documenti\\file1.txt',
        'C:\\Documenti\\file2.pdf',
        'C:\\Immagini\\foto1.jpg'
    ];
    $zipPath = $arkozip->compressFileList($files, 'C:\\Output\\archivio_file.zip');
    echo "Lista file compressa in: $zipPath\n";
    
} catch (Exception $e) {
    echo "Errore: " . $e->getMessage() . "\n";
}
?>
```

---

## 💼 Casi d'Uso Reali

### Esempio 7: Backup Automatico

#### C# - Servizio Windows
```csharp
using System;
using System.IO;
using System.ServiceProcess;
using System.Timers;

public class BackupService : ServiceBase {
    private Timer timer;
    private string[] foldersToBackup = {
        @"C:\Documenti\Importanti",
        @"C:\Progetti\Sviluppo",
        @"C:\Database\Backup"
    };
    private string backupDir = @"C:\Backup\Automatico";
    
    [DllImport("arkozip.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern void zipfolder(string cartella, string nomefile);
    
    protected override void OnStart(string[] args) {
        // Crea la directory di backup se non esiste
        if (!Directory.Exists(backupDir)) {
            Directory.CreateDirectory(backupDir);
        }
        
        // Imposta il timer per eseguire il backup ogni 24 ore
        timer = new Timer(24 * 60 * 60 * 1000); // 24 ore
        timer.Elapsed += OnTimerElapsed;
        timer.Start();
        
        // Esegui il backup immediatamente
        PerformBackup();
    }
    
    protected override void OnStop() {
        timer?.Stop();
        timer?.Dispose();
    }
    
    private void OnTimerElapsed(object sender, ElapsedEventArgs e) {
        PerformBackup();
    }
    
    private void PerformBackup() {
        try {
            string timestamp = DateTime.Now.ToString("yyyyMMdd_HHmmss");
            
            foreach (string folder in foldersToBackup) {
                if (Directory.Exists(folder)) {
                    string folderName = Path.GetFileName(folder);
                    string zipPath = Path.Combine(backupDir, $"{folderName}_{timestamp}.zip");
                    
                    // Comprimi la cartella
                    zipfolder(folder, zipPath);
                    
                    // Log dell'operazione
                    LogMessage($"Backup completato: {zipPath}");
                }
            }
            
            // Pulisci i backup vecchi (mantieni solo gli ultimi 7 giorni)
            CleanOldBackups();
            
        } catch (Exception ex) {
            LogMessage($"Errore durante il backup: {ex.Message}");
        }
    }
    
    private void CleanOldBackups() {
        var files = Directory.GetFiles(backupDir, "*.zip")
            .Select(f => new FileInfo(f))
            .Where(f => f.CreationTime < DateTime.Now.AddDays(-7))
            .OrderBy(f => f.CreationTime);
            
        foreach (var file in files) {
            file.Delete();
            LogMessage($"Backup vecchio eliminato: {file.Name}");
        }
    }
    
    private void LogMessage(string message) {
        string logPath = Path.Combine(backupDir, "backup.log");
        string logEntry = $"[{DateTime.Now:yyyy-MM-dd HH:mm:ss}] {message}\n";
        File.AppendAllText(logPath, logEntry);
    }
}
```

### Esempio 8: Compressione per Email

#### C# - Utility per Email
```csharp
using System;
using System.Collections.Generic;
using System.IO;
using System.Net.Mail;

public class EmailCompressionUtility {
    [DllImport("arkozip.dll", CallingConvention = CallingConvention.StdCall)]
    public static extern void zipfilelist(string entratacsv, string delimitator, string nomefile);
    
    public static void SendCompressedFiles(string[] filePaths, string recipientEmail, string subject) {
        try {
            // Crea un file ZIP temporaneo
            string tempZipPath = Path.GetTempFileName() + ".zip";
            string csvFiles = string.Join(";", filePaths);
            
            // Comprimi i file
            zipfilelist(csvFiles, ";", tempZipPath);
            
            // Crea l'email
            MailMessage email = new MailMessage();
            email.From = new MailAddress("noreply@company.com");
            email.To.Add(recipientEmail);
            email.Subject = subject;
            email.Body = "File compressi in allegato.";
            
            // Aggiungi l'allegato ZIP
            Attachment attachment = new Attachment(tempZipPath);
            email.Attachments.Add(attachment);
            
            // Invia l'email
            SmtpClient smtp = new SmtpClient("smtp.company.com");
            smtp.Send(email);
            
            // Pulisci i file temporanei
            File.Delete(tempZipPath);
            
            Console.WriteLine($"Email inviata a {recipientEmail} con {filePaths.Length} file compressi");
            
        } catch (Exception ex) {
            Console.WriteLine($"Errore nell'invio dell'email: {ex.Message}");
        }
    }
    
    static void Main() {
        string[] files = {
            @"C:\Documenti\report1.pdf",
            @"C:\Documenti\report2.xlsx",
            @"C:\Immagini\grafico1.png"
        };
        
        SendCompressedFiles(files, "destinatario@company.com", "Report Mensile");
    }
}
```

---

## 🔧 Troubleshooting

### Problemi Comuni e Soluzioni

#### Problema 1: "DLL non trovata"
```
Errore: "Impossibile caricare la DLL 'arkozip.dll'"
```

**Soluzioni:**
1. Verifica che `arkozip.dll` sia nella directory corrente
2. Verifica che `BORLNDMM.DLL` sia presente
3. Controlla i permessi di accesso alla DLL
4. Verifica che la DLL sia compilata per l'architettura corretta (32/64 bit)

#### Problema 2: "Accesso negato"
```
Errore: "Accesso negato al file di destinazione"
```

**Soluzioni:**
1. Verifica i permessi di scrittura nella directory di destinazione
2. Chiudi eventuali programmi che potrebbero avere il file aperto
3. Esegui il programma come amministratore se necessario
4. Verifica che il file di destinazione non sia in uso

#### Problema 3: "File non trovato"
```
Errore: "File o cartella non trovata"
```

**Soluzioni:**
1. Verifica che i percorsi siano corretti
2. Utilizza percorsi assoluti invece di relativi
3. Controlla che i file esistano prima della compressione
4. Verifica i caratteri speciali nei nomi dei file

#### Problema 4: "Memoria insufficiente"
```
Errore: "Memoria insufficiente per completare l'operazione"
```

**Soluzioni:**
1. Chiudi altre applicazioni per liberare memoria
2. Verifica che `BORLNDMM.DLL` sia presente
3. Riduci la dimensione dei file da comprimere
4. Utilizza la compressione in batch per file grandi

### Debug e Diagnostica

#### Verifica Installazione
```csharp
public static bool VerifyInstallation() {
    try {
        // Verifica presenza DLL
        if (!File.Exists("arkozip.dll")) {
            Console.WriteLine("❌ arkozip.dll non trovata");
            return false;
        }
        
        // Verifica presenza BORLNDMM.DLL
        if (!File.Exists("BORLNDMM.DLL")) {
            Console.WriteLine("❌ BORLNDMM.DLL non trovata");
            return false;
        }
        
        // Test caricamento DLL
        [DllImport("arkozip.dll", CallingConvention = CallingConvention.StdCall)]
        public static extern void zipfolder(string cartella, string nomefile);
        
        Console.WriteLine("✅ Installazione verificata");
        return true;
        
    } catch (Exception ex) {
        Console.WriteLine($"❌ Errore verifica: {ex.Message}");
        return false;
    }
}
```

#### Test Funzionalità
```csharp
public static void TestFunctionality() {
    try {
        // Crea una cartella di test
        string testDir = @"C:\Test\ArkZip";
        Directory.CreateDirectory(testDir);
        
        // Crea alcuni file di test
        File.WriteAllText(Path.Combine(testDir, "test1.txt"), "Contenuto test 1");
        File.WriteAllText(Path.Combine(testDir, "test2.txt"), "Contenuto test 2");
        
        // Test compressione cartella
        string zipPath = @"C:\Test\test.zip";
        zipfolder(testDir, zipPath);
        
        if (File.Exists(zipPath)) {
            Console.WriteLine("✅ Test compressione cartella: SUCCESSO");
        } else {
            Console.WriteLine("❌ Test compressione cartella: FALLITO");
        }
        
        // Test compressione lista file
        string[] files = {
            Path.Combine(testDir, "test1.txt"),
            Path.Combine(testDir, "test2.txt")
        };
        string csvFiles = string.Join(";", files);
        string zipPath2 = @"C:\Test\test_lista.zip";
        zipfilelist(csvFiles, ";", zipPath2);
        
        if (File.Exists(zipPath2)) {
            Console.WriteLine("✅ Test compressione lista: SUCCESSO");
        } else {
            Console.WriteLine("❌ Test compressione lista: FALLITO");
        }
        
        // Pulisci i file di test
        Directory.Delete(testDir, true);
        File.Delete(zipPath);
        File.Delete(zipPath2);
        
    } catch (Exception ex) {
        Console.WriteLine($"❌ Errore durante il test: {ex.Message}");
    }
}
```

---

*Esempi di utilizzo aggiornati al 2024*
*Versione: 1.0*
*Autore: Stefano Basile*
