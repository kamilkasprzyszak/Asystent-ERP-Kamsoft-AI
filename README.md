# Asystent Operacyjny i Integrator Systemu ERP (Kamsoft KS-AOW + AI)

Wielomodułowy system wsparcia stanowiska sprzedaży, opieki farmaceutycznej i kontroli rotacji zapasów **FEFO**, zaprojektowany pod realia codziennej pracy z zamkniętym oprogramowaniem klasy ERP/POS (**Kamsoft KS-AOW**).

Projekt rozwiązuje trzy realne problemy operacyjno-finansowe aptek i punktów sprzedaży regulowanej:
1. **Straty magazynowe na przeterminowaniach i towarach nierotujących („ciężarkach”):** mostek `AutoHotkey (RPA)` przechwytuje pod skrótem `Ctrl+Q` towar z okna sprzedaży Kamsoftu i natychmiast ostrzega pracownika, jeśli na magazynie leży opakowanie z krótką datą ważności (zasada **FEFO** – *First Expired, First Out*).
2. **Bezpieczeństwo wykorzystania modeli AI (Zero Halucynacji Cytowań):** warstwa LLM (`Google Gemini`, `DeepSeek`, polski model `SpeakLeash Bielik` / lokalna `Ollama`) jest połączona z twardą, deterministyczną bazą **56 367 interakcji lekowych (`DDInter`)**, a każdy cytowany przez AI numer badania `PMID` jest weryfikowany na żywo przez publiczne rządowe API **NCBI PubMed (`E-Utilities`)**, oznaczając ewentualne konfabulacje modelu.
3. **Ergonomia stanowiskowa:** nawigacja klawiszami funkcyjnymi `F1`–`F7` odwzorowuje nawyki operatorów systemów kasowo-magazynowych, eliminując zbędne odrywanie rąk od klawiatury.

---

## Zrzuty ekranu z działającego systemu

### Panel Główny i Konsultant Kliniczny AI
![Panel główny Asystenta](./screenshots/panel_glowny.png)

### Moduł Interakcji Lekowych (`DDInter` 56 tys. rekordów + Cross-Selling EBM + Walidacja PubMed)
![Moduł interakcji](./screenshots/interakcje.png)

### Centrum Konfiguracji Silników AI (Chmura API oraz tryb lokalny Offline – Ollama / Bielik)
![Konfiguracja AI](./screenshots/konfiguracja_ai.png)

---

## Architektura i zawartość repozytorium

* **`asystent_apteczny.html`** — Samodzielna aplikacja stanowiskowa (Single-File Offline-First App z zapisem w `localStorage` lub synchronizacją bezpośrednio do pliku JSON przez `File System Access API` / `IndexedDB`):
  * `[F1] Krople (120 dni)` — kalkulator limitów wydawania leków ocznych wg Farmakopei i Prawa Farmaceutycznego (art. 96a PF).
  * `[F2] ChPL (PDF)` — błyskawiczna wyszukiwarka urzędowych Charakterystyk Produktów Leczniczych.
  * `[F3] Opatrunki` — drzewo decyzyjne doboru opatrunków specjalistycznych wg wysięku i fazy rany.
  * `[F4] Leki Stałe` — wyliczanie zapasu terapii 120/360 dni oraz generator dokumentacji przeglądu lekowego.
  * `[F5] Interakcje (DDInter + AI)` — wbudowana skompresowana baza `DDInter` + weryfikator API `PubMed` (`esummary.fcgi`).
  * `[F7] Daty i Zalegacze (Kamsoft)` — parser raportów tekstowych wklejanych z Kamsoftu, eksport bazy `.csv` oraz generator skryptu integracyjnego `.ahk`.
* **`asystent_kamsoft.ahk`** — Skrypt **AutoHotkey (RPA)** działający w tle stanowiska sprzedażowego (`Ctrl+Q` sprawdza zaznaczony w Kamsofcie towar w bazie krótkich dat; `Win+Z` otwiera szybkie okno wyszukiwania z normalizacją polskich znaków diakrytycznych).
* **`daty_zalegacze.csv`** — Przykładowy plik danych magazynowych (demonstracyjne rekordy FEFO i towarów zalegających).

---

## Uruchomienie
1. Otwórz plik `asystent_apteczny.html` w dowolnej nowoczesnej przeglądarce (Chrome / Edge) — aplikacja działa od razu lokalnie bez konieczności instalacji zewnętrznych serwerów.
2. *(Opcjonalnie – integracja z systemem sprzedaży Windows)* Zainstaluj [AutoHotkey](https://www.autohotkey.com/) i uruchom `asystent_kamsoft.ahk` znajdujący się w tym samym katalogu co `daty_zalegacze.csv`.
