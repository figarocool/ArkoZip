# CONFIGURAZIONE PROGETTO - ARKOZIP

## 📋 Indice

1. [Configurazione Ambiente di Sviluppo](#configurazione-ambiente-di-sviluppo)
2. [Configurazione Progetto](#configurazione-progetto)
3. [Configurazione Build](#configurazione-build)
4. [Configurazione Deployment](#configurazione-deployment)
5. [Configurazione Testing](#configurazione-testing)
6. [Configurazione IDE](#configurazione-ide)

---

## 🛠️ Configurazione Ambiente di Sviluppo

### Prerequisiti Software

#### Software Richiesto
- **Delphi 10.3 Rio** o superiore
- **Windows 10** o superiore
- **Visual Studio 2019** (per debugging avanzato)
- **Git** (per controllo versione)

#### Librerie e Componenti
- **FMX Framework** (incluso in Delphi)
- **System.Zipper** (personalizzato)
- **Windows API** (per gestione finestre)

### Configurazione Sistema

#### Variabili d'Ambiente
```batch
REM Aggiungi al PATH
set PATH=%PATH%;C:\Program Files (x86)\Embarcadero\Studio\21.0\bin
set PATH=%PATH%;C:\Program Files (x86)\Embarcadero\Studio\21.0\bin64

REM Imposta BDS
set BDS=C:\Program Files (x86)\Embarcadero\Studio\21.0
```

#### Configurazione Registry
```registry
[HKEY_LOCAL_MACHINE\SOFTWARE\Embarcadero\BDS\21.0]
"RootDir"="C:\\Program Files (x86)\\Embarcadero\\Studio\\21.0"
"App"="C:\\Program Files (x86)\\Embarcadero\\Studio\\21.0\\bin\\bds.exe"
```

---

## ⚙️ Configurazione Progetto

### File di Progetto (arkozip.dproj)

#### Configurazione Base
```xml
<PropertyGroup>
    <ProjectGuid>{210A76E4-0AA4-4AD6-9598-1BD448B3EC3E}</ProjectGuid>
    <ProjectVersion>18.6</ProjectVersion>
    <FrameworkType>FMX</FrameworkType>
    <MainSource>arkozip.dpr</MainSource>
    <Base>True</Base>
    <Config Condition="'$(Config)'==''">Release</Config>
    <Platform Condition="'$(Platform)'==''">Win32</Platform>
    <TargetedPlatforms>3</TargetedPlatforms>
    <AppType>Library</AppType>
</PropertyGroup>
```

#### Configurazione Debug
```xml
<PropertyGroup Condition="'$(Cfg_1)'!=''">
    <DCC_Define>DEBUG;$(DCC_Define)</DCC_Define>
    <DCC_DebugDCUs>true</DCC_DebugDCUs>
    <DCC_Optimize>false</DCC_Optimize>
    <DCC_GenerateStackFrames>true</DCC_GenerateStackFrames>
    <DCC_DebugInfoInExe>true</DCC_DebugInfoInExe>
    <DCC_RemoteDebug>true</DCC_RemoteDebug>
</PropertyGroup>
```

#### Configurazione Release
```xml
<PropertyGroup Condition="'$(Cfg_2)'!=''">
    <DCC_LocalDebugSymbols>false</DCC_LocalDebugSymbols>
    <DCC_Define>RELEASE;$(DCC_Define)</DCC_Define>
    <DCC_SymbolReferenceInfo>0</DCC_SymbolReferenceInfo>
    <DCC_DebugInformation>0</DCC_DebugInformation>
</PropertyGroup>
```

### Configurazione Unit

#### unit1.pas - Configurazione Form
```pascal
unit Unit1;

interface
   
uses
   System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.Controls.Presentation, FMX.StdCtrls,  System.Zipper,Winapi.Windows,System.IOUtils,
  system.SysUtils, FMX.Layouts;

type
  TForm1 = class(TForm)
    ProgressBar1: TProgressBar;
    Label1: TLabel;
    Button1: TButton;
    Label2: TLabel;
    // ... resto della configurazione
  end;
```

#### System.Zipper.pas - Configurazione Libreria
```pascal
unit System.Zipper;

interface

uses
  System.SysUtils,
  System.IOUtils,
  System.Generics.Collections,
  FMX.Dialogs,
  System.Classes;

var
  fermatutto: boolean;  // Variabile globale per controllo interruzione

// ... resto della configurazione
```

---

## 🔨 Configurazione Build

### Configurazione MSBuild

#### File di Target Personalizzato
```xml
<Project xmlns="http://schemas.microsoft.com/developer/msbuild/2003">
    <Import Project="$(BDS)\Bin\CodeGear.Delphi.Targets" 
            Condition="Exists('$(BDS)\Bin\CodeGear.Delphi.Targets')"/>
    
    <Target Name="CustomBuild">
        <Message Text="Inizio build personalizzato" Importance="high"/>
        
        <!-- Pre-build tasks -->
        <Exec Command="echo Pre-build: Pulizia file temporanei"/>
        
        <!-- Build principale -->
        <MSBuild Projects="arkozip.dproj" 
                 Properties="Configuration=Release;Platform=Win32"/>
        
        <!-- Post-build tasks -->
        <Exec Command="echo Post-build: Copia file di output"/>
        <Copy SourceFiles="Win32\Release\arkozip.dll" 
              DestinationFolder="Output"/>
    </Target>
</Project>
```

#### Script di Build Automatico
```batch
@echo off
echo ========================================
echo Build ARKOZIP - Libreria DLL
echo ========================================

REM Configurazione ambiente
set BDS=C:\Program Files (x86)\Embarcadero\Studio\21.0
set PATH=%BDS%\bin;%PATH%

REM Pulizia build precedenti
echo Pulizia build precedenti...
if exist "Win32\Debug" rmdir /s /q "Win32\Debug"
if exist "Win32\Release" rmdir /s /q "Win32\Release"
if exist "Win64\Release" rmdir /s /q "Win64\Release"

REM Build Win32 Debug
echo Build Win32 Debug...
msbuild arkozip.dproj /p:Configuration=Debug /p:Platform=Win32 /p:DCC_Define=DEBUG

REM Build Win32 Release
echo Build Win32 Release...
msbuild arkozip.dproj /p:Configuration=Release /p:Platform=Win32 /p:DCC_Define=RELEASE

REM Build Win64 Release
echo Build Win64 Release...
msbuild arkozip.dproj /p:Configuration=Release /p:Platform=Win64 /p:DCC_Define=RELEASE

REM Copia file di output
echo Copia file di output...
if not exist "Output" mkdir "Output"
copy "Win32\Release\arkozip.dll" "Output\arkozip_x86.dll"
copy "Win64\Release\arkozip.dll" "Output\arkozip_x64.dll"

echo Build completato!
pause
```

### Configurazione Compilazione

#### Opzioni Compilatore
```pascal
// Configurazione Debug
{$DEFINE DEBUG}
{$DEFINE VERBOSE_LOGGING}
{$DEFINE ENABLE_ASSERTIONS}

// Configurazione Release
{$DEFINE RELEASE}
{$DEFINE OPTIMIZE_SIZE}
{$DEFINE DISABLE_LOGGING}
```

#### Configurazione Linking
```pascal
// Linker options
{$LINK 'arkozip.res'}
{$R *.res}

// Import libraries
{$IFDEF MSWINDOWS}
  {$LINK 'kernel32.lib'}
  {$LINK 'user32.lib'}
{$ENDIF}
```

---

## 📦 Configurazione Deployment

### Configurazione Installer

#### Inno Setup Script
```inno
[Setup]
AppName=ARKOZIP
AppVersion=1.0
AppPublisher=Stefano Basile
AppPublisherURL=https://github.com/username/arkozip
DefaultDirName={pf}\ARKOZIP
DefaultGroupName=ARKOZIP
OutputDir=Installer
OutputBaseFilename=arkozip_setup
Compression=lzma
SolidCompression=yes
ArchitecturesAllowed=x86 x64
ArchitecturesInstallIn64BitMode=x64

[Languages]
Name: "italian"; MessagesFile: "compiler:Languages\Italian.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Files]
Source: "Output\arkozip_x86.dll"; DestDir: "{app}"; DestName: "arkozip.dll"; Check: not Is64BitInstallMode
Source: "Output\arkozip_x64.dll"; DestDir: "{app}"; DestName: "arkozip.dll"; Check: Is64BitInstallMode
Source: "BORLNDMM.DLL"; DestDir: "{app}"
Source: "README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "DOCUMENTAZIONE_TECNICA.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "ESEMPI_UTILIZZO.md"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\Documentazione"; Filename: "{app}\README.md"
Name: "{group}\Esempi"; Filename: "{app}\ESEMPI_UTILIZZO.md"
Name: "{group}\Uninstall ARKOZIP"; Filename: "{uninstallexe}"

[Run]
Filename: "{app}\arkozip.dll"; Description: "Test DLL"; Flags: postinstall runascurrentuser
```

#### NSIS Script
```nsis
!define APPNAME "ARKOZIP"
!define COMPANYNAME "Stefano Basile"
!define DESCRIPTION "Libreria DLL per compressione ZIP"
!define VERSIONMAJOR 1
!define VERSIONMINOR 0
!define VERSIONBUILD 0

!include "MUI2.nsh"

Name "${APPNAME}"
OutFile "arkozip_installer.exe"
InstallDir "$PROGRAMFILES\${APPNAME}"

!define MUI_ABORTWARNING
!define MUI_ICON "icon.ico"
!define MUI_UNICON "uninstall.ico"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "LICENSE.txt"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_WELCOME
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_UNPAGE_FINISH

!insertmacro MUI_LANGUAGE "Italian"
!insertmacro MUI_LANGUAGE "English"

Section "Install"
    SetOutPath $INSTDIR
    
    File "Output\arkozip_x86.dll"
    File "BORLNDMM.DLL"
    File "README.md"
    File "DOCUMENTAZIONE_TECNICA.md"
    File "ESEMPI_UTILIZZO.md"
    
    WriteRegStr HKLM "Software\${APPNAME}" "InstallDir" "$INSTDIR"
    WriteUninstaller "$INSTDIR\uninstall.exe"
SectionEnd

Section "Uninstall"
    Delete "$INSTDIR\arkozip.dll"
    Delete "$INSTDIR\BORLNDMM.DLL"
    Delete "$INSTDIR\README.md"
    Delete "$INSTDIR\DOCUMENTAZIONE_TECNICA.md"
    Delete "$INSTDIR\ESEMPI_UTILIZZO.md"
    Delete "$INSTDIR\uninstall.exe"
    
    RMDir "$INSTDIR"
    
    DeleteRegKey HKLM "Software\${APPNAME}"
SectionEnd
```

### Configurazione Distribuzione

#### File di Configurazione
```json
{
  "distribution": {
    "name": "ARKOZIP",
    "version": "1.0.0",
    "description": "Libreria DLL per compressione ZIP",
    "author": "Stefano Basile",
    "license": "Proprietary",
    "files": [
      {
        "source": "Output/arkozip_x86.dll",
        "destination": "bin/arkozip.dll",
        "platform": "win32"
      },
      {
        "source": "Output/arkozip_x64.dll",
        "destination": "bin/arkozip.dll",
        "platform": "win64"
      },
      {
        "source": "BORLNDMM.DLL",
        "destination": "bin/BORLNDMM.DLL"
      },
      {
        "source": "README.md",
        "destination": "docs/README.md"
      },
      {
        "source": "DOCUMENTAZIONE_TECNICA.md",
        "destination": "docs/DOCUMENTAZIONE_TECNICA.md"
      },
      {
        "source": "ESEMPI_UTILIZZO.md",
        "destination": "docs/ESEMPI_UTILIZZO.md"
      }
    ],
    "dependencies": [
      {
        "name": "BORLNDMM.DLL",
        "version": "1.0",
        "description": "Gestore memoria condivisa Delphi"
      }
    ],
    "requirements": {
      "os": "Windows 7+",
      "architecture": ["x86", "x64"],
      "memory": "4MB",
      "disk": "50MB"
    }
  }
}
```

---

## 🧪 Configurazione Testing

### Configurazione Test Unitari

#### Test Framework Setup
```pascal
unit TestArkZip;

interface

uses
  DUnitX.TestFramework, DUnitX.DUnitCompatibility,
  System.SysUtils, System.Classes, System.IOUtils,
  unit1, System.Zipper;

type
  [TestFixture]
  TTestArkZip = class
  private
    FTestDir: string;
    FZipPath: string;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    
    [Test]
    procedure TestZipFolder;
    
    [Test]
    procedure TestZipFileList;
    
    [Test]
    procedure TestErrorHandling;
  end;

implementation

procedure TTestArkZip.Setup;
begin
  FTestDir := TPath.Combine(TPath.GetTempPath, 'ArkZipTest');
  FZipPath := TPath.Combine(TPath.GetTempPath, 'test.zip');
  
  if TDirectory.Exists(FTestDir) then
    TDirectory.Delete(FTestDir, True);
    
  TDirectory.CreateDirectory(FTestDir);
end;

procedure TTestArkZip.TearDown;
begin
  if TDirectory.Exists(FTestDir) then
    TDirectory.Delete(FTestDir, True);
    
  if TFile.Exists(FZipPath) then
    TFile.Delete(FZipPath);
end;

procedure TTestArkZip.TestZipFolder;
begin
  // Crea file di test
  TFile.WriteAllText(TPath.Combine(FTestDir, 'test1.txt'), 'Test content 1');
  TFile.WriteAllText(TPath.Combine(FTestDir, 'test2.txt'), 'Test content 2');
  
  // Test compressione
  zipfolder(PAnsiChar(AnsiString(FTestDir)), PAnsiChar(AnsiString(FZipPath)));
  
  // Verifica risultato
  Assert.IsTrue(TFile.Exists(FZipPath), 'File ZIP non creato');
  Assert.IsTrue(TFile.GetSize(FZipPath) > 0, 'File ZIP vuoto');
end;

procedure TTestArkZip.TestZipFileList;
var
  csvFiles: string;
begin
  // Crea file di test
  TFile.WriteAllText(TPath.Combine(FTestDir, 'file1.txt'), 'Content 1');
  TFile.WriteAllText(TPath.Combine(FTestDir, 'file2.txt'), 'Content 2');
  
  // Crea CSV
  csvFiles := TPath.Combine(FTestDir, 'file1.txt') + ';' + 
              TPath.Combine(FTestDir, 'file2.txt');
  
  // Test compressione
  zipfilelist(PAnsiChar(AnsiString(csvFiles)), ';', PAnsiChar(AnsiString(FZipPath)));
  
  // Verifica risultato
  Assert.IsTrue(TFile.Exists(FZipPath), 'File ZIP non creato');
end;

procedure TTestArkZip.TestErrorHandling;
begin
  // Test con cartella inesistente
  Assert.WillRaise(
    procedure
    begin
      zipfolder('C:\CartellaInesistente', FZipPath);
    end,
    Exception
  );
end;

end.
```

### Configurazione Test di Integrazione

#### Test Script
```batch
@echo off
echo ========================================
echo Test di Integrazione ARKOZIP
echo ========================================

REM Crea directory di test
set TESTDIR=C:\Temp\ArkZipTest
if exist "%TESTDIR%" rmdir /s /q "%TESTDIR%"
mkdir "%TESTDIR%"

REM Crea file di test
echo Test content 1 > "%TESTDIR%\test1.txt"
echo Test content 2 > "%TESTDIR%\test2.txt"
echo Test content 3 > "%TESTDIR%\test3.txt"

REM Test 1: Compressione cartella
echo Test 1: Compressione cartella...
arkozip.dll zipfolder "%TESTDIR%" "%TESTDIR%\test_folder.zip"
if exist "%TESTDIR%\test_folder.zip" (
    echo ✓ Test 1: SUCCESSO
) else (
    echo ✗ Test 1: FALLITO
)

REM Test 2: Compressione lista file
echo Test 2: Compressione lista file...
set CSV_FILES=%TESTDIR%\test1.txt;%TESTDIR%\test2.txt;%TESTDIR%\test3.txt
arkozip.dll zipfilelist "%CSV_FILES%" ";" "%TESTDIR%\test_list.zip"
if exist "%TESTDIR%\test_list.zip" (
    echo ✓ Test 2: SUCCESSO
) else (
    echo ✗ Test 2: FALLITO
)

REM Test 3: Gestione errori
echo Test 3: Gestione errori...
arkozip.dll zipfolder "C:\CartellaInesistente" "%TESTDIR%\error_test.zip"
if not exist "%TESTDIR%\error_test.zip" (
    echo ✓ Test 3: SUCCESSO (gestione errore corretta)
) else (
    echo ✗ Test 3: FALLITO (dovrebbe gestire l'errore)
)

REM Pulizia
rmdir /s /q "%TESTDIR%"
echo Test completati!
pause
```

---

## 💻 Configurazione IDE

### Configurazione Delphi IDE

#### Opzioni Progetto
```
Project Options > Delphi Compiler:
- Code generation: Optimize for speed
- Debug information: Include debug information
- Local symbols: Include local symbols
- Assertions: Include assertions

Project Options > Linking:
- Map file: Detailed
- Debug information: Include debug information
- Remote debug symbols: Include remote debug symbols

Project Options > Compiling:
- Compiler warnings: All warnings
- Hints: All hints
- Information: All information
```

#### Configurazione Debug
```
Debug Options:
- Debug information: Include debug information
- Local symbols: Include local symbols
- Assertions: Include assertions
- Overflow checking: Include overflow checking
- Range checking: Include range checking
```

### Configurazione Visual Studio Code

#### File di Configurazione
```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Debug ARKOZIP",
      "type": "cppvsdbg",
      "request": "launch",
      "program": "${workspaceFolder}/Win32/Debug/arkozip.dll",
      "args": [],
      "stopAtEntry": false,
      "cwd": "${workspaceFolder}",
      "environment": [],
      "console": "integratedTerminal",
      "preLaunchTask": "build-debug"
    },
    {
      "name": "Release ARKOZIP",
      "type": "cppvsdbg",
      "request": "launch",
      "program": "${workspaceFolder}/Win32/Release/arkozip.dll",
      "args": [],
      "stopAtEntry": false,
      "cwd": "${workspaceFolder}",
      "environment": [],
      "console": "integratedTerminal",
      "preLaunchTask": "build-release"
    }
  ]
}
```

#### Task di Build
```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "build-debug",
      "type": "shell",
      "command": "msbuild",
      "args": [
        "arkozip.dproj",
        "/p:Configuration=Debug",
        "/p:Platform=Win32"
      ],
      "group": {
        "kind": "build",
        "isDefault": true
      },
      "presentation": {
        "echo": true,
        "reveal": "always",
        "focus": false,
        "panel": "shared"
      },
      "problemMatcher": "$msCompile"
    },
    {
      "label": "build-release",
      "type": "shell",
      "command": "msbuild",
      "args": [
        "arkozip.dproj",
        "/p:Configuration=Release",
        "/p:Platform=Win32"
      ],
      "group": "build",
      "presentation": {
        "echo": true,
        "reveal": "always",
        "focus": false,
        "panel": "shared"
      },
      "problemMatcher": "$msCompile"
    }
  ]
}
```

---

## 📊 Configurazione Monitoraggio

### Configurazione Logging

#### File di Configurazione Log
```ini
[Logging]
Level=INFO
File=C:\Logs\arkozip.log
MaxSize=10MB
MaxFiles=5
Format=[%timestamp%] [%level%] %message%

[Performance]
EnableMetrics=true
MetricsFile=C:\Logs\arkozip_metrics.log
SampleRate=100

[Debug]
EnableDebugOutput=true
DebugFile=C:\Logs\arkozip_debug.log
VerboseLogging=false
```

#### Configurazione Performance
```pascal
unit PerformanceMonitor;

interface

uses
  System.SysUtils, System.Classes, System.Diagnostics;

type
  TPerformanceMonitor = class
  private
    FStopwatch: TStopwatch;
    FStartTime: TDateTime;
    FEndTime: TDateTime;
  public
    procedure Start;
    procedure Stop;
    function GetElapsedTime: TTimeSpan;
    function GetElapsedMilliseconds: Int64;
  end;

implementation

procedure TPerformanceMonitor.Start;
begin
  FStartTime := Now;
  FStopwatch := TStopwatch.StartNew;
end;

procedure TPerformanceMonitor.Stop;
begin
  FEndTime := Now;
  FStopwatch.Stop;
end;

function TPerformanceMonitor.GetElapsedTime: TTimeSpan;
begin
  Result := FStopwatch.Elapsed;
end;

function TPerformanceMonitor.GetElapsedMilliseconds: Int64;
begin
  Result := FStopwatch.ElapsedMilliseconds;
end;
```

---

*Configurazione progetto aggiornata al 2024*
*Versione: 1.0*
*Autore: Stefano Basile*
