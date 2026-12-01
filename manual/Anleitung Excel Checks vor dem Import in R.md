Diese Checks helfen, Struktur- und Formatprobleme in Excel-Dateien vor dem Import nach R zu erkennen. Die Beispiele verwenden eine Datei mit dem Sheet „Tabelle1“ und Variablennamen in Zeile 1. Passen Sie Dateipfad, Sheet und Zeilennummern an Ihre Datei an.

# Voraussetzungen

Die Funktionen verwenden je nach Prüfung die Pakete `readxl`, `openxlsx` oder `tidyxl`. Installieren Sie die benötigten Pakete bei Bedarf einmalig:

```r
install.packages(c("readxl", "openxlsx", "tidyxl"))
```

Für die Beispiele können Sie Dateipfad und Sheet einmal festlegen:

```r
datei <- "C:/Daten/import_beispiel.xlsx"
sheet <- "Tabelle1"
```

Bei Funktionen mit `variablenzeile` geben Sie die Excel-Zeile mit den Spaltennamen an. `datenabzeile` bezeichnet die erste Datenzeile. Wo kein Standardwert angegeben wird, ist der Parameter in der Funktion erforderlich.

# Checks

## Variablennamen prüfen

`check_variable_names()` zählt ungültige R-Namen und doppelte Namen. Die Ausgabe enthält eine Zeile pro Excelspalte sowie Flags für ungültige und doppelte Namen.

```r
check_variable_names(datei, sheet, variablenzeile = 1)
```

## Verbundene Zellen finden

`check_merged_cells()` listet verbundene Zellbereiche im Sheet auf und markiert, ob ein Bereich die Variablenzeile berührt. Die Prüfung verwendet `openxlsx`.

```r
check_merged_cells(datei, sheet, variablenzeile = 1)
```

## Unterschiedliche Datentypen pro Variable prüfen

`check_data_types()` zählt pro Variable die nichtleeren Werte der erkannten Typen, etwa Text, numerische Werte, Datumswerte und logische Werte. `Mehrere_Typen` ist TRUE, wenn in einer Spalte mehr als ein Typ vorkommt.

```r
check_data_types(
  datei, sheet,
  variablenzeile = 1,
  datenabzeile = 2
)
```

## Kommentare auslesen

`check_comments()` listet Zelladresse, Autor und Kommentartext auf. Der Autor wird getrennt vom Kommentartext ausgegeben.

```r
check_comments(datei, sheet)
```

## Abweichende Zellfüllungen finden

`check_background_colors()` findet Zellen mit direkter Füllung und gibt Zelladresse, Füllungsbeschreibung, Vordergrund- und Hintergrundfarbe aus. Bei einer Volltonfüllung (`solid`) entspricht `fgColor` der sichtbaren Zellfarbe. Bedingte Formatierungen werden nicht erfasst.

```r
check_background_colors(datei, sheet)
```

## Schriftfarben finden

`check_font_colors()` listet Zellen mit expliziter Schriftfarbe auf. Falls Sie nur Abweichungen von Schwarz sehen möchten, können Sie schwarze Einträge anschließend aus dem Ergebnis herausfiltern.

```r
check_font_colors(datei, sheet)
```

## Excel-Fehlerwerte finden

`check_excel_errors()` zeigt Zelladressen und gespeicherte Excel-Fehlerwerte wie `#NV`, `#WERT!` oder `#BEZUG!`. Text, der nur wie ein Fehlerwert aussieht, wird nicht als Excel-Fehler erkannt.

```r
check_excel_errors(datei, sheet)
```

## Zahlen und Datumsangaben als Text prüfen

`check_numbers_dates_as_text()` sucht spaltenweise nach Textwerten, die wie Zahlen oder häufige Datumsformate aussehen. Die Ausgabe enthält Trefferzahlen, ein Verdachtsflag und Beispiele. Es handelt sich um Hinweise zur manuellen Prüfung; Kennungen wie „00123“ können absichtlich Text sein.

```r
check_numbers_dates_as_text(
  datei, sheet,
  variablenzeile = 1,
  datenabzeile = 2
)
```

## Führende Nullen prüfen

`check_leading_zeros()` unterscheidet Textwerte wie „00123“ von numerischen Zellen mit einem Format wie `00000`, das Nullen nur in Excel anzeigt. Die Ausgabe fasst Treffer pro Variable zusammen.

```r
check_leading_zeros(
  datei, sheet,
  variablenzeile = 1,
  datenabzeile = 2
)
```

## Leerzeilen finden

`check_empty_rows()` findet vollständig leere Zeilen innerhalb des Datenbereichs, begrenzt auf die Spalten zwischen der ersten und letzten Überschrift. Leere Schlusszeilen nach dem letzten Inhalt sind ohne bekanntes Tabellenende nicht erkennbar.

```r
check_empty_rows(
  datei, sheet,
  variablenzeile = 1,
  datenabzeile = 2
)
```

## Vollständig leere Spalten finden

`check_empty_columns()` listet Spalten auf, die sowohl in der Variablenzeile als auch im Datenbereich vollständig leer sind. Im Ergebnis steht die Excel-Spaltennummer; wenn kein Spaltenname vorhanden ist, erscheint ein Ersatzname wie `Spalte_3`.

```r
check_empty_columns(
  datei, sheet,
  variablenzeile = 1,
  datenabzeile = 2
)
```

Für beide Leerprüfungen muss die gemeinsame Hilfsfunktion `.read_check_area()` zuvor in derselben R-Session definiert sein.

## Auffällige Leerzeichen finden

`check_whitespace()` prüft Variablennamen und Textwerte auf führende oder nachgestellte Leerzeichen sowie geschützte Leerzeichen. Das Ergebnis enthält Zelladresse, Variable, Zellinhalt und Sachverhalt.

```r
check_whitespace(
  datei, sheet,
  variablenzeile = 1,
  datenabzeile = 2
)
```

## Zellumbrüche finden

`check_line_breaks()` findet Zeilenumbrüche innerhalb von Variablennamen oder Textwerten. Im Ergebnis werden Umbrüche im Zellinhalt sichtbar als `<LF>` oder `<CR>` markiert.

```r
check_line_breaks(
  datei, sheet,
  variablenzeile = 1,
  datenabzeile = 2
)
```

# Hinweise zur Anwendung

Die Funktionen sind Prüfungen, keine automatischen Korrekturen. Prüfen Sie Treffer vor einer Änderung fachlich: Beispielsweise können führende Nullen bei Kennungen wichtig sein, Kommentare erklärende Informationen enthalten und Leerzeichen in Freitext beabsichtigt sein.

Ein typischer Ablauf ist, zunächst Strukturprobleme wie Variablennamen, verbundene Zellen und leere Zeilen oder Spalten zu prüfen. Anschließend können Datentypen, Excel-Fehlerwerte, Text-Zahlen, führende Nullen sowie Zellformatierungen und Textzeichen kontrolliert werden.
