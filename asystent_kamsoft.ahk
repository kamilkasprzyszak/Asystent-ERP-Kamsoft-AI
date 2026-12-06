; ====================================================================
; ASYSTENT APTECZNY - MODUŁ INTEGRACJI KAMSOFT KS-AOW (AutoHotkey)
; Wersja skryptu: v1.4 | Kompatybilny z AutoHotkey v1.1+ oraz v2.0
; 
; Działanie:
; 1. Wciśnięcie Ctrl+Q w oknie sprzedaży KS-AOW kopiuje zaznaczony lek i sprawdza w bazie.
; 2. Wciśnięcie Win+Z wyświetla szybkie okienko wyszukiwania towaru / krótkiej daty.
; 3. Baza 'daty_zalegacze.csv' musi leżeć w tym samym folderze co niniejszy skrypt.
; ====================================================================

#NoEnv
#SingleInstance Force
SetBatchLines -1
SendMode Input
CoordMode, ToolTip, Screen

CsvFile := A_ScriptDir . "\daty_zalegacze.csv"

; Powiadomienie startowe
ToolTip, [Asystent Apteczny] Moduł Kamsoft aktywny!`nSkróty: Ctrl+Q (sprawdź zaznaczony) | Win+Z (szukaj), 20, 20
SetTimer, RemoveToolTip, -3500
return

; --- SKRÓT 1: Ctrl + Q (Błyskawiczne sprawdzenie zaznaczonego leku w Kamsofcie) ---
^q::
  ClipboardBackup := ClipboardAll
  Clipboard := ""
  Send, ^c
  ClipWait, 0.4
  DrugQuery := Trim(Clipboard)
  Clipboard := ClipboardBackup

  if (DrugQuery = "") {
    DrugQuery := Trim(Clipboard)
    if (DrugQuery = "") {
      InputBox, DrugQuery, Asystent Apteczny (Kamsoft), Wpisz nazwę leku lub kod do sprawdzenia w krótkich datach:, , 380, 140
      if ErrorLevel || (DrugQuery = "")
        return
    }
  }

  SprawdzLekWBazie(DrugQuery, CsvFile)
return

; --- SKRÓT 2: Win + Z (Okienko szybkiego wyszukiwania) ---
#z::
  InputBox, DrugQuery, Asystent Apteczny (Kamsoft), Sprawdź krótką datę / ciężarek dla leku:, , 380, 140
  if ErrorLevel || (DrugQuery = "")
    return
  SprawdzLekWBazie(DrugQuery, CsvFile)
return

; --- FUNKCJA WERYFIKACJI TOWARU W PLIKU CSV ---
SprawdzLekWBazie(Query, FilePath) {
  if (!FileExist(FilePath)) {
    MsgBox, 16, Błąd Asystenta, Nie znaleziono pliku bazy: %FilePath%`nPobierz plik 'daty_zalegacze.csv' z Asystenta Aptecznego!
    return
  }

  CleanQuery := Normalizuj(Query)
  FoundList := ""
  MatchCount := 0

  Loop, Read, %FilePath%
  {
    if (A_Index = 1) ; Pomiń nagłówek CSV
      continue

    Line := A_LoopReadLine
    StringSplit, Col, Line, `;
    
    ; Col1=Nazwa, Col2=Kod, Col3=Typ, Col4=Termin, Col5=DniZostalo, Col6=Ilosc, Col7=Lokalizacja, Col8=Zaleganie, Col9=Uwagi
    ItemName := Col1
    ItemCode := Col2
    ItemType := Col3
    ItemDate := Col4
    ItemDays := Col5
    ItemQty  := Col6
    ItemLoc  := Col7
    ItemZal  := Col8
    ItemRem  := Col9

    CleanName := Normalizuj(ItemName)
    CleanCode := Normalizuj(ItemCode)

    if (InStr(CleanName, CleanQuery) || (CleanCode != "" && InStr(CleanCode, CleanQuery)) || InStr(CleanQuery, CleanName)) {
      MatchCount++
      Prefix := "⏳ KRÓTKA DATA"
      if (ItemType = "ciezarek")
        Prefix := "⚖️ CIĘŻAREK"
      else if (ItemType = "oba")
        Prefix := "🚨 KRÓTKA DATA + CIĘŻAREK"

      FoundList .= Prefix . ": " . ItemName . "`n"
      FoundList .= "  • Ważność: " . ItemDate . " (Zostało: " . ItemDays . " dni) | Ilość: " . ItemQty . " op.`n"
      FoundList .= "  • Lokalizacja: " . (ItemLoc ? ItemLoc : "Kosz dat")
      if (ItemZal > 0)
        FoundList .= " | Zalega: " . ItemZal . " dni"
      if (ItemRem != "")
        FoundList .= "`n  • Uwagi: " . ItemRem
      FoundList .= "`n----------------------------------------------------`n"
    }
  }

  if (MatchCount > 0) {
    AlertText := "=== ASYSTENT APTECZNY: WYKRYTO W MAGAZYNIE (" . MatchCount . ") ===`n`n" . FoundList . "Wydaj w pierwszej kolejności pacjentowi (FEFO)!"
    ToolTip, %AlertText%, 50, 50
    SetTimer, RemoveToolTip, -8000
    SoundBeep, 750, 150
  } else {
    ToolTip, Brak w bazie krótkich dat: '%Query%', 50, 50
    SetTimer, RemoveToolTip, -2500
  }
}

Normalizuj(Str) {
  StringLower, S, Str
  S := StrReplace(S, "ą", "a")
  S := StrReplace(S, "ć", "c")
  S := StrReplace(S, "ę", "e")
  S := StrReplace(S, "ł", "l")
  S := StrReplace(S, "ń", "n")
  S := StrReplace(S, "ó", "o")
  S := StrReplace(S, "ś", "s")
  S := StrReplace(S, "ź", "z")
  S := StrReplace(S, "ż", "z")
  return S
}

RemoveToolTip:
  ToolTip
return
