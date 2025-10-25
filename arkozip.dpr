library arkozip;

{ ============================================================================
  ARKOZIP - Libreria DLL per la compressione ZIP
  ============================================================================
  
  Questa libreria DLL fornisce funzionalità di compressione ZIP per applicazioni
  esterne. Supporta due modalità principali:
  1. Compressione di un'intera cartella
  2. Compressione di una lista di file specificata tramite CSV
  
  Autore: Stefano Basile
  Versione: 1.0
  Data: 2024
  
  ============================================================================
  IMPORTANTE - Gestione memoria DLL:
  ============================================================================
  
  ShareMem deve essere la prima unit nella clausola USES della libreria E del
  progetto se la DLL esporta procedure o funzioni che passano stringhe come
  parametri o risultati. Questo si applica a tutte le stringhe passate da e verso
  la DLL, anche quelle annidate in record e classi. ShareMem è l'unit di interfaccia
  al gestore di memoria condivisa BORLNDMM.DLL, che deve essere distribuito insieme
  alla DLL. Per evitare l'uso di BORLNDMM.DLL, passare le informazioni delle stringhe
  usando parametri PChar o ShortString.
  ============================================================================ }

uses
   System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  unit1 in 'unit1.pas' {Form1};

{$R *.res}

// ============================================================================
// VARIABILI GLOBALI
// ============================================================================
var
   strArray  : TArray<String>;  // Array globale per memorizzare la lista dei file da comprimere

// ============================================================================
// PROCEDURE ESPORTATE
// ============================================================================

{ ============================================================================
  zipfolder - Comprime un'intera cartella in un file ZIP
  
  Parametri:
    cartella: PAnsiChar - Percorso della cartella da comprimere
    nomefile: PAnsiChar - Nome del file ZIP di destinazione
    
  Utilizzo:
    zipfolder('C:\MiaCartella', 'C:\Output\archivio.zip');
  ============================================================================ }
procedure zipfolder(cartella : PAnsiChar; nomefile: PAnsiChar); stdcall;
begin
    // Inizializza il form per la compressione
    Form1 := nil;
    Form1 := TForm1.Create(nil);
    Form1.Show;
    
    // Avvia il processo di compressione della cartella
    Form1.avviozip(cartella, nomefile);
end;

{ ============================================================================
  zipfilelist - Comprime una lista di file specificata tramite CSV
  
  Parametri:
    entratacsv: PAnsiChar - Stringa CSV contenente i percorsi dei file da comprimere
    delimitator: PAnsiChar - Carattere delimitatore per il CSV (es. ';', ',')
    nomefile: PAnsiChar - Nome del file ZIP di destinazione
    
  Utilizzo:
    zipfilelist('C:\file1.txt;C:\file2.txt;C:\cartella', ';', 'C:\Output\archivio.zip');
  ============================================================================ }
procedure zipfilelist(entratacsv: PAnsiChar; delimitator: PAnsiChar; nomefile: PAnsiChar); stdcall;
var
    charArray : Array[0..0] of Char;  // Array per il carattere delimitatore
    csvfile : String;                  // Stringa CSV convertita
begin
    // Inizializza l'array globale
    SetLength(strArray, 0);
    
    // Converte il delimitatore in carattere
    charArray[0] := String(delimitator)[1];
    
    // Converte il CSV da PAnsiChar a String
    csvfile := PAnsiChar(entratacsv);
    
    // Svuota l'array globale
    strArray := nil;
    
    // Crea l'array dei file dividendo la stringa CSV
    strArray := csvfile.Split(charArray);
    
    // Inizializza il form e passa l'array dei file
    Form1 := nil;
    Form1 := TForm1.Create(nil);
    Form1.Show;
    Form1.singlezip(strArray, nomefile);
end;








 exports
  zipfolder;
  exports
  zipfilelist;




begin
end.

