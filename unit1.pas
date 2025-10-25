unit Unit1;

{ ============================================================================
  UNIT1 - Form principale per la gestione della compressione ZIP
  ============================================================================
  
  Questo unit contiene il form principale che gestisce l'interfaccia utente
  e coordina le operazioni di compressione ZIP. Fornisce funzionalità per:
  - Compressione di cartelle complete
  - Compressione di liste di file specifiche
  - Gestione del progresso di compressione
  - Interfaccia utente per il monitoraggio delle operazioni
  
  Autore: Stefano Basile
  Versione: 1.0
  Data: 2024
  ============================================================================ }

interface
   
uses
   System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.Controls.Presentation, FMX.StdCtrls,  System.Zipper,Winapi.Windows,System.IOUtils,
  system.SysUtils, FMX.Layouts;

type
  { ============================================================================
    TForm1 - Form principale per la gestione della compressione ZIP
    
    Questo form gestisce l'interfaccia utente e coordina le operazioni di
    compressione. Include una progress bar per mostrare il progresso
    e label per mostrare informazioni sull'operazione corrente.
    ============================================================================ }
  TForm1 = class(TForm)
    ProgressBar1: TProgressBar;  // Barra di progresso per mostrare l'avanzamento
    Label1: TLabel;              // Label per il nome del file ZIP
    Button1: TButton;            // Pulsante per interrompere l'operazione
    Label2: TLabel;              // Label per mostrare il file corrente in elaborazione
    
    // Eventi del form
    procedure Button1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure formclose(Sender: TObject; var Action: TCloseAction);

  private
    { Private declarations }
  public
    { Public declarations }
    
    { ============================================================================
      avviozip - Avvia la compressione di un'intera cartella
      
      Parametri:
        cartella: PAnsiChar - Percorso della cartella da comprimere
        nomefile: PAnsiChar - Nome del file ZIP di destinazione
      ============================================================================ }
    procedure avviozip(cartella : PAnsiChar; nomefile: PAnsiChar);
    
    { ============================================================================
      singlezip - Avvia la compressione di una lista di file
      
      Parametri:
        csv: TArray<String> - Array di percorsi dei file da comprimere
        nomefile: PAnsiChar - Nome del file ZIP di destinazione
      ============================================================================ }
    procedure singlezip(csv : TArray<String>; nomefile: PAnsiChar);
    
    { ============================================================================
      OnZipProgressEvent - Gestisce l'evento di progresso della compressione
      
      Parametri:
        Sender: TObject - Oggetto che ha generato l'evento
        FileName: string - Nome del file corrente in elaborazione
        Header: TZipHeader - Header ZIP del file corrente
        Position: Int64 - Posizione corrente nel file
      ============================================================================ }
    procedure OnZipProgressEvent (Sender: TObject; FileName: string; Header: TZipHeader; Position: Int64);
  end;

// ============================================================================
// VARIABILI GLOBALI
// ============================================================================
var
  Form1: TForm1;                    // Istanza del form principale
  PreviousFilename : string;        // Nome del file precedente per il controllo del progresso
  Zip: TZipFile;                    // Oggetto ZIP per le operazioni di compressione
  
  // Variabili per la gestione dei percorsi
  principale: string;               // Percorso principale della cartella
  principaleroot: string;           // Root della cartella principale



implementation

{$R *.fmx}
{$R *.Windows.fmx MSWINDOWS}
{$R *.Macintosh.fmx MACOS}
{$R *.iPad.fmx IOS}
{$R *.XLgXhdpiTb.fmx ANDROID}
{$R *.Surface.fmx MSWINDOWS}
{$R *.iPhone4in.fmx IOS}






{ ============================================================================
  OnZipProgressEvent - Gestisce l'evento di progresso della compressione
  
  Questa procedura viene chiamata durante la compressione per aggiornare
  l'interfaccia utente con il progresso corrente. Aggiorna la progress bar
  e mostra il nome del file corrente in elaborazione.
  
  Parametri:
    Sender: TObject - Oggetto che ha generato l'evento
    FileName: string - Nome del file corrente in elaborazione
    Header: TZipHeader - Header ZIP del file corrente
    Position: Int64 - Posizione corrente nel file
  ============================================================================ }
procedure TForm1.OnZipProgressEvent(Sender: TObject; FileName: string;
  Header: TZipHeader; Position: Int64);
begin
  // Processa i messaggi dell'applicazione per mantenere l'interfaccia reattiva
  Application.ProcessMessages;
  
  // Aggiorna il label con il nome del file corrente
  Form1.Label2.Text := 'Comprimo: ' + ExtractFileName(FileName);
  
  // Se è un nuovo file, aggiorna la progress bar
  if PreviousFilename <> FileName then
  begin
    PreviousFilename := FileName;
    
    // Imposta la dimensione massima della progress bar
    unit1.Form1.ProgressBar1.Max := Header.UncompressedSize;
    unit1.Form1.ProgressBar1.value := Position;
  end
  else
    // Aggiorna solo il valore della progress bar per lo stesso file
    Unit1.Form1.ProgressBar1.value := Position;
    
  // Processa nuovamente i messaggi per mantenere l'interfaccia reattiva
  Application.ProcessMessages;
end;

{ ============================================================================
  HideAppOnTaskbar - Nasconde l'applicazione dalla barra delle applicazioni
  
  Questa procedura nasconde la finestra dell'applicazione dalla barra delle
  applicazioni di Windows. Viene utilizzata per rendere l'operazione di
  compressione meno visibile all'utente.
  ============================================================================ }
procedure HideAppOnTaskbar;
var
  appHandle: HWND;        // Handle della finestra dell'applicazione
  pid, current_pid: DWORD; // ID del processo
  name: String;            // Nome dell'applicazione
begin
  // Ottiene il nome dell'applicazione corrente
  name := ChangeFileExt(ExtractFileName(ParamStr(0)), '');
  
  // Inizializza le variabili
  appHandle := 0;
  pid := 0;
  current_pid := GetCurrentProcessId();
  
  // Cerca la finestra dell'applicazione corrente
  repeat
  begin
    appHandle := FindWindowExA(0, appHandle, 'TFMAppClass', PAnsiChar(AnsiString(name)));
    if (appHandle > 0) then
    begin
      GetWindowThreadProcessId(appHandle, pid);
      if (current_pid = pid) then break;
    end;
  end
  until (appHandle > 0);
  
  // Nasconde la finestra
  ShowWindow(appHandle, SW_HIDE);
end;

{ ============================================================================
  GetFilesCount - Conta il numero di file in una cartella
  
  Questa funzione conta il numero di file (non cartelle) in una cartella
  specificata utilizzando un pattern wildcard.
  
  Parametri:
    Folder: string - Percorso della cartella da analizzare
    WildCard: string - Pattern per filtrare i file (es. '*.*', '*.txt')
    
  Ritorna:
    Integer - Numero di file trovati
  ============================================================================ }
function GetFilesCount(Folder, WildCard: string): Integer;
var
  intFound: Integer;    // Risultato della ricerca
  SearchRec: TSearchRec; // Record per la ricerca dei file
begin
  Result := 0;
  
  // Assicura che la cartella termini con '\'
  if (Folder <> '') and (Folder[Length(Folder)] <> '\') then
    Folder := Folder + '\';
    
  // Inizia la ricerca dei file
  intFound := FindFirst(Folder + WildCard, faAnyFile, SearchRec);
  
  // Scorre tutti i file trovati
  while (intFound = 0) do
  begin
    // Conta solo i file, non le cartelle
    if not (SearchRec.Attr and faDirectory = faDirectory) then
      Inc(Result);
    intFound := FindNext(SearchRec);
  end;
  
  // Chiude la ricerca
  FindClose(SearchRec);
end;


{ ============================================================================
  ZipDirectory - Comprime ricorsivamente una cartella
  
  Questa procedura comprime ricorsivamente tutti i file e le sottocartelle
  di una cartella specificata. Mantiene la struttura delle cartelle
  nell'archivio ZIP.
  
  Parametri:
    i: integer - Indice per il progresso (non utilizzato)
    rootfolder: string - Cartella root per il calcolo dei percorsi relativi
    Dir: string - Cartella da comprimere
  ============================================================================ }
procedure ZipDirectory(const i: integer; const rootfolder: string; const Dir: string);
var
  SR: TSearchRec;    // Record per la ricerca dei file
  finale: string;     // Percorso finale nel ZIP
  pox: integer;       // Posizione del root folder nel percorso
  c: integer;         // Contatore per il progresso
begin
  // Inizia la ricerca dei file nella cartella
  if FindFirst(IncludeTrailingBackslash(Dir) + '*.*', faAnyFile or faDirectory, SR) = 0 then
  begin
    // Imposta la progress bar con il numero totale di file
    unit1.Form1.ProgressBar1.Max := GetFilesCount(dir, '*.*');
    c := 0;
    unit1.Form1.ProgressBar1.Min := 0;
    unit1.Form1.ProgressBar1.value := 0;

    try
      repeat
        // Se è un file (non una cartella)
        if (SR.Attr and faDirectory) = 0 then
        begin
          // Calcola il percorso relativo nel ZIP
          pox := Pos(rootfolder, dir);
          finale := copy(dir, pox, length(dir));

          // Aggiorna l'interfaccia utente
          Form1.Label2.Text := 'Comprimo: ' + ExtractFileName(sr.Name);
          Application.ProcessMessages;
          Sleep(10);
          unit1.Form1.ProgressBar1.value := c;
          c := c + 1;
          
          // Aggiunge il file al ZIP se ha un nome valido
          if length(sr.Name) > 0 then
          begin
            Zip.Add(dir + '\' + sr.Name, IncludeTrailingBackslash(finale) + sr.Name);
          end
        end
        // Se è una cartella (non '.' o '..')
        else if (SR.Name <> '.') and (SR.Name <> '..') then
        begin
          // Chiamata ricorsiva per le sottocartelle
          ZipDirectory(i, rootfolder, Dir + SR.Name);
        end;
      until FindNext(Sr) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;





{ ============================================================================
  singlezip - Comprime una lista di file specificata
  
  Questa procedura comprime una lista di file e cartelle specificata tramite
  un array di stringhe. Gestisce sia file singoli che cartelle complete.
  
  Parametri:
    csv: TArray<String> - Array di percorsi dei file/cartelle da comprimere
    nomefile: PAnsiChar - Nome del file ZIP di destinazione
  ============================================================================ }
procedure TForm1.singlezip(csv: TArray<String>; nomefile: PAnsiChar);
var
  i : Integer;              // Indice per il ciclo
  c : Integer;            // Contatore (non utilizzato)
  solonome : string;      // Nome del file (non utilizzato)
  SR : TSearchRec;        // Record per la ricerca (non utilizzato)
  removefolder: string;   // Nome della cartella da rimuovere dal percorso
  realfolder: string;     // Cartella reale (non utilizzato)
begin
  // Aggiorna l'interfaccia utente
  Form1.Label1.Text := 'Zip file: ' + ExtractFileName(nomefile);
  Application.ProcessMessages;
  
  try
    // Crea l'oggetto ZIP
    Zip := TZipFile.Create;
    
    // Apre il file ZIP in modalità scrittura
    Zip.Open(nomefile, zmWrite);
    unit1.Form1.ProgressBar1.Max := Length(csv) - 1;

    // Scorre tutti i file/cartelle nell'array
    for i := 0 to Length(csv) - 1 do
    begin
      // Aggiorna l'interfaccia utente
      Form1.Label2.Text := 'Comprimo: ' + ExtractFileName(csv[i]);

      // Se è un file (non una cartella)
      if (DirectoryExists(csv[i]) = false) and (FileExists(csv[i]) = true) then
      begin
        // Aggiorna la progress bar
        unit1.Form1.ProgressBar1.value := i;
        Application.ProcessMessages;
        
        // Aggiunge il file al ZIP
        Zip.Add(csv[i]);
        Sleep(100);
      end
      else
      begin
        // Se è una cartella, comprimila ricorsivamente
        principale := csv[i];
        removefolder := ExtractFileName(ExcludeTrailingPathDelimiter(csv[i]));
        ZipDirectory(i, removefolder, csv[i]);
      end;
    end;
  finally
    // Pulisce le risorse
    HideAppOnTaskbar;
    zip.stopALL;
    Zip.Free;
    Zip.Close;
    Form1.Close;
  end;
end;

{ ============================================================================
  OnZipProgressEvent - Evento di progresso ZIP (versione globale)
  
  Questa è una versione globale dell'evento di progresso che non fa nulla.
  Viene mantenuta per compatibilità.
  ============================================================================ }
procedure OnZipProgressEvent(Sender: TObject; FileName: string;
Header: TZipHeader; Position: Int64);
begin
  // Procedura vuota - mantenuta per compatibilità
end;

{ ============================================================================
  showtaskbar - Mostra l'applicazione nella barra delle applicazioni
  
  Questa procedura mostra la finestra dell'applicazione nella barra delle
  applicazioni di Windows. È l'opposto di HideAppOnTaskbar.
  ============================================================================ }
procedure showtaskbar;
var
  appHandle: HWND;        // Handle della finestra dell'applicazione
  pid, current_pid: DWORD; // ID del processo
  name: String;            // Nome dell'applicazione
begin
  // Ottiene il nome dell'applicazione corrente
  name := ChangeFileExt(ExtractFileName(ParamStr(0)), '');
  
  // Inizializza le variabili
  appHandle := 0;
  pid := 0;
  current_pid := GetCurrentProcessId();
  
  // Cerca la finestra dell'applicazione corrente
  repeat
  begin
    appHandle := FindWindowExA(0, appHandle, 'TFMAppClass', PAnsiChar(AnsiString(name)));
    if (appHandle > 0) then
    begin
      GetWindowThreadProcessId(appHandle, pid);
      if (current_pid = pid) then break;
    end;
  end
  until (appHandle > 0);
  
  // Mostra la finestra
  ShowWindow(appHandle, SW_SHOW);
end;


{ ============================================================================
  avviozip - Avvia la compressione di un'intera cartella
  
  Questa procedura comprime un'intera cartella utilizzando il metodo
  ZipDirectoryContents della classe TZipFile. È più efficiente della
  procedura ZipDirectory per cartelle complete.
  
  Parametri:
    cartella: PAnsiChar - Percorso della cartella da comprimere
    nomefile: PAnsiChar - Nome del file ZIP di destinazione
  ============================================================================ }
procedure TForm1.avviozip(cartella : PAnsiChar; nomefile: PAnsiChar);
begin
  // Inizializza l'oggetto ZIP
  Zip := nil;
  
  // Elimina il file ZIP esistente se presente
  DeleteFile(PWideChar(nomefile));

  // Aggiorna l'interfaccia utente
  Form1.Label1.Text := 'Zip file: ' + ExtractFileName(nomefile);
  Application.ProcessMessages;

  // Crea l'oggetto ZIP
  Zip := TZipFile.Create;
  try
    // Comprime l'intera cartella utilizzando il metodo ottimizzato
    zip.ZipDirectoryContents(nomefile, cartella, zcDeflate, OnZipProgressEvent);
    Application.ProcessMessages;
  finally
    // Pulisce le risorse
    zip.stopALL;
    HideAppOnTaskbar;
  end;
end;










{ ============================================================================
  FormCreate - Evento di creazione del form
  
  Questo evento viene chiamato quando il form viene creato. Mostra
  l'applicazione nella barra delle applicazioni.
  ============================================================================ }
procedure TForm1.FormCreate(Sender: TObject);
begin
  showtaskbar;
end;

{ ============================================================================
  Button1Click - Evento click del pulsante di interruzione
  
  Questo evento viene chiamato quando l'utente clicca il pulsante per
  interrompere l'operazione di compressione.
  ============================================================================ }
procedure TForm1.Button1Click(Sender: TObject);
begin
  // Interrompe l'operazione di compressione
  zip.stopALL;
  Form1.close;
end;

{ ============================================================================
  formclose - Evento di chiusura del form
  
  Questo evento viene chiamato quando il form viene chiuso. Assicura
  che l'operazione di compressione venga interrotta correttamente.
  ============================================================================ }
procedure TForm1.formclose(Sender: TObject; var Action: TCloseAction);
begin
  // Interrompe l'operazione di compressione
  zip.stopALL;
  Form1.close;
end;

end.
