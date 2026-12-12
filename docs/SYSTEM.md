# Desert Supply – Systementwurf (SYSTEM.md)

Stand: 2026-12-06, Entwurf v0.1 (Anfangsgerüst). Sprache: Deutsch; Bezeichner im Code bleiben Englisch (Fleet-Regel).

Dieses Dokument beschreibt das Spielsystem von *Desert Supply*, einer operativen Simulation des Wüstenkriegs in Nordafrika 1940–1943, in der der Nachschub der eigentliche Gegner ist. Der Entwurf ist ein eigener. Er nutzt nur allgemeine Spielideen (Wochentakt, Rollen, Würfeltabellen, Versorgungsketten), die jeder Kriegsspielentwurf kennt. Alles hier ist in eigenen Worten beschrieben, und alle Zahlen sind eigene oder stammen aus historischen Quellen (siehe `SOURCES.md`). Tabellen werden nur in ihrer **Struktur** (Achsen, Eingaben, Ergebnisarten) beschrieben.

---

## 0. Spielregeln für dieses Dokument und das Repo

1. **Mechanik ja, Ausdruck nein.** Abläufe, Phasen, Rollen, Verbrauchslogik und Tabellenstrukturen sind allgemeine Spielideen. Fremder Wortlaut, fremde Karten, Counter, Layouts und Namen anderer Spiele gehören weder ins Spiel noch in die Doku.
2. **Jede Zahl hat eine Quelle.** Alle Zahlen stehen in `data/` und haben eine Spalte `source` (siehe §6): `hist` (historische Quelle mit Seite) oder `own` (eigener Designwert mit Herleitung in `docs/BALANCE.md`). Fremde Spielwerte übernehmen wir nicht.
3. **Keine fremden Zahlen im Repo.** Der Lader (`Ds.Data`) und die Suite `data` lehnen jede Zeile mit einer anderen Quelle als `hist` oder `own` ab, mit Datei, Zeile und Spalte.
4. **Balancing kommt nach dem Test.** Wir bauen zuerst einfach, messen in Batch-Simulationen und passen dann an. Besonders betrifft das Artillerie und Luftnahunterstützung (siehe §5.8 und §5.9).

---

## 1. Ziel und Umfang

### 1.1 Ziel
- Eine deterministische Simulation in Plain Ada (SPARK-tauglich), die nativ und als WASM gleiche Ergebnisse liefert.
- **Fünf Rollen pro Seite**, also zehn Spieler. Jede Rolle kann ein Mensch oder eine KI übernehmen.
- **Headless-Batchläufe** mit zehn KI-Spielern über viele Seeds, damit wir Regeln messen und ausbalancieren können, bevor Menschen spielen.
- Später eine Browser-Oberfläche nach D-025. Sie ist nicht Teil von M1.

### 1.2 Meilenstein M1: Tobruk und Cyrenaika 1941
- **Raum:** von der Gegend um El Agheila im Westen bis zur Grenze bei Sollum und Bardia im Osten, mit Tobruk, Benghasi, dem Djebel Achdar und der Wüstenroute über Mechili. Die Karte zeichnen wir selbst nach freien Geodaten (OpenStreetMap bzw. gemeinfreie Karten aus der Zeit), nicht nach fremden Spielkarten.
- **Zeit:** zwei Szenarien.
  - *M1a „Wettlauf um Tobruk“:* Ende März bis Juni 1941, mit Vorstoß der Achse, Einschließung Tobruks und Entsatzversuchen.
  - *M1b „Belagerung und Entsatz“:* Juli bis Dezember 1941, mit Seeversorgung Tobruks, Aufbau im Grenzgebiet und Winteroffensive. Das folgt nach M1a.
- **Maßstab:** eigene Wahl, siehe offene Fragen.
  - **Ein Zug entspricht einer Woche.** Er ist in **drei Operationsabschnitte** zu je 2–3 Tagen geteilt.
  - **Ein Feld** ist ein Hexfeld von etwa 8 km, als Parameter `hex_km` in `data/scenario_m1.csv`.
  - **Einheiten** sind Bataillone und Kompanien, die in Brigaden und Divisionen zusammengefasst sind. Die Stärke rechnet in Gliederungspunkten (eigener Begriff für die Stärke).
- **Teilsysteme in M1:** Landkampf, voller Nachschub (Wasser, Treibstoff, Munition, Verpflegung bzw. Material), Lkw-Linien, Häfen, Konvois der Achse, Küstenschifffahrt, Ausfall und Instandsetzung, Bau (Depots, Minen, Stellungen), Wetter, Moral und Zusammenhalt, Verstärkungen.
- **Luftkrieg in M1:** Er wird zweistufig umgesetzt (offene Frage 1).
  - *Stufe A* nutzt abstrakte Luftpunkte als einfache Luftregel.
  - *Stufe B* bildet Staffeln, Flugplätze, Wartung und Missionen ab.
  - In beiden Stufen ist die Luftnahunterstützung ein eigenes Modul.
- **Nicht in M1:** Malta als voller Teilkrieg (nur ein Parameter für den Konvoidruck), die Mittelmeerflotte als eigenes System (nur Beschuss und Versorgungsfahrten nach Tobruk), Kommandos und Kommandounternehmen, die ägyptische Eisenbahn außer einem Endpunkt bei Mersa Matruh, die Kampagne von 1942/43.

### 1.3 Anpassung für den Computer
- Die Buchführung auf Papier, wie klassische Brettspiele sie kennen (Gliederungsblätter, Depotblätter, Lkw-Blätter), übernimmt die Engine. Spieler sehen Berichte statt Blätter.
- Geheime Planung (Sperrfeuerziele, Kräftezuteilung) wird über **versiegelte Befehle** gelöst: Beide Seiten geben ab, dann rechnet die Engine.
- Die Würfel heißen `Ds.Dice`. Wir nutzen zwei Würfelarten: zwei Sechser als Summe (2–12) und zwei Sechser „sequenziell“ gelesen (11–66, 36 Werte). Wir bilden beide nach, damit die Tabellenstrukturen passen. Der Zufallsgenerator ist eigener, ganzzahliger Code mit Seed, damit nativ und WASM gleich laufen.
- Die Engine rechnet nur mit ganzen Zahlen. Bruchwerte führen wir in Zehnteln oder Hundertsteln (Festkomma). Wenn gerundet wird, ist die Rundungsregel ausdrücklich angegeben und hat einen eigenen Test.

---

## 2. Die fünf Rollen pro Seite

Wir sehen vier bis fünf Spieler pro Seite mit fester Arbeitsteilung vor. Wir nehmen fünf Rollen und machen daraus feste Zuständigkeiten in der Engine. Jede Phase fragt genau die Rolle, der sie gehört. Wenn zwei Rollen Ansprüche auf dasselbe haben, zum Beispiel auf dieselben Lkw, entscheidet die Oberbefehlsrolle.

| # | Rolle (Code) | Befehligt | Entscheidet | Sieht (Informationen) |
|---|---|---|---|---|
| 1 | **Oberbefehl** (`Supreme`) | Gesamtplan, Aufklärungsbild, Kommandounternehmen (später) | Wahl von Zugfolge A/B bei Initiative, Operationsziel je Zug, Prioritäten (welcher Verband zuerst Nachschub bekommt), Schlichtung bei Konflikten, Verteilung der Verstärkungen auf die Rollen | Gesamtes eigenes Lagebild, gesammelte Feindaufklärung (mit Alter und Unsicherheit), Berichte aller Rollen |
| 2 | **Nachschubführung** (`Logistics`) | Seetransport und Konvois (Achse), Häfen, Lkw der dritten Linie, ein Teil der zweiten Linie, Hafendepots | Ladungsplan und Route der Konvois, Küstenschifffahrt zwischen Häfen, Verteilung von Hafen auf Hauptdepots, Ersatzplanung (Panzer, Personal) | Hafenkapazität und Zustand, Konvoiaussichten, Bestände aller Depots, Anforderungen der Etappe |
| 3 | **Etappe** (`Rear_Area`) | Lkw der zweiten Linie (Rest), Depots vorn, Wasserverteilung, Reserven, Bau und Pioniere, Gefangene, Sicherung im Rücken | Lkw-Kolonnen von den Depots zu den Verbänden, Wasser- und Verpflegungsausgabe, Bauaufträge (Depot, Minen, Stellung, Piste, Flugfeld), Instandsetzung und Abschleppen, Freigabe von Reserven | Depots vorn, Lkw-Lage, Bedarf der Frontverbände, Ausfälle, Bauzustand |
| 4 | **Luftführung** (`Air`) | Staffeln, Bodenpersonal der Staffeln, Flugplätze | Missionen je Operationsabschnitt: Jagdschutz, Luftnahunterstützung, Angriffe auf Kolonnen, Depots und Häfen, Aufklärung, Konvoischutz bzw. -angriff; Wartungsreihenfolge; Bau und Verlegung von Plätzen (über die Etappe) | Einsatzbereite Flugzeuge, Treibstoff und Munition auf den Plätzen, Anforderungen der Front, Luftaufklärung |
| 5 | **Frontführung** (`Front`) | Kampfverbände in der vordersten Linie, ihre Artillerie, Aufklärung durch Spähtrupps | Bewegung, Reaktion, Stellung der Artillerie (vorn/hinten), Sperrfeuerziele, Ausweichen vor dem Angriff, Kräftezuteilung (Panzerabwehr gegen Nahangriff), Erkundungsangriffe, Nahangriffe | Eigene Frontverbände mit Kampfwerten, Vorräten und Zusammenhalt, Feindkontakt in Sichtweite, Patrouillenberichte |

**Kommunikation zwischen den Rollen.** Die Rollen tauschen typisierte Nachrichten aus: `Request_Supply`, `Request_Air_Support`, `Warn_Shortage`, `Report_Intel`, `Assign_Trucks` und `Priority_Order`. Eine Nachricht ist erst in der nächsten Phase sichtbar. Die Verzögerung ist ein Parameter, damit gute und schlechte Abstimmung messbar werden. Unsere Annahme ist, dass die besser abgestimmte Mannschaft meist gewinnt, und das wollen wir als Effekt messen.

**Ein Mensch, mehrere Rollen.** Ein menschlicher Spieler kann mehrere Rollen übernehmen. Die übrigen spielt die KI.

---

## 3. Spielablauf (Phasenfolge)

Die Folge umfasst Land-, Luft- und Nachschubteil. In Klammern steht die Rolle, die entscheidet.

**Zugbeginn (einmal pro Woche)**
1. **Initiative**: Initiativwerte vergleichen, Würfelentscheid (Engine). Die Seite mit Initiative behält sie die ganze Woche.
2. **Strategische Luftplanung** (nur Stufe B): Flugzeuge werden für diese Woche auf „Bodenunterstützung“ oder „strategisch“ festgelegt (`Air`). Danach kommen strategische Einsätze wie Konvoischutz, Konvoiangriff und Hafenangriff, und die Engine löst sie auf.
3. **Seetransport**:
   - Die verfügbare Tonnage der Achse für die *nächste* Woche wird ermittelt (Engine, nach Monat und Lage) (`Logistics`).
   - Ladung und Route werden geplant (`Logistics`).
   - Die Konvois der laufenden Woche werden aufgelöst. Dazu gehören Angriffe aus der Luft und von See (Engine).
   - Das Commonwealth plant Ersatz aus der Produktion (`Logistics`).
4. **Verpflegungsausgabe**: Material und Verpflegung werden einmal pro Woche an alle Verbände verteilt (`Rear_Area`). Unterversorgte Einheiten werden markiert. Dann folgen Verdunstung und Verluste bei Wasser und Treibstoff (Engine).

**Drei Operationsabschnitte (je 2–3 Tage)**. Jeder läuft so:

5. **Zugfolge wählen** (`Supreme` der Seite mit Initiative): Diese Seite bestimmt, ob sie A oder B ist.
6. **Wetter** (Engine): Normal, Hitze, Sandsturm oder Regen, nach Jahreszeit und Gebiet.
7. **Organisation**, beide Seiten:
   - a) Wasser ausgeben (`Rear_Area`)
   - b) Umgliedern, also Einheiten und Lkw zuordnen oder abziehen (`Supreme`/`Rear_Area`)
   - c) Abnutzung durch fehlendes Wasser oder fehlende Verpflegung (Engine)
   - d) Bau abschließen bzw. beginnen (`Rear_Area`)
   - e) Ausbildung abschließen bzw. beginnen (`Supreme`)
   - f) Vorräte im selben Feld umschichten und Lkw be- oder entladen (`Rear_Area`)
   - g) Küstenschifffahrt (`Logistics`)
8. **Ankunft der Konvois**: Verstärkungen, Ersatz und Vorräte erscheinen im Hafen (Engine).
9. **Flotte** (Commonwealth): Schiffe für Beschuss und Versorgungsfahrten einteilen (`Logistics`), Reparatur (Engine).
10. **Luftunterstützung** (Stufe B; in Stufe A vereinfacht): Missionen zuteilen (`Air`), Abfangen und Luftkampf, Flak, Missionen ausführen (Modul CAS, §5.9), Rückkehr und taktische Wartung.
11. **Spieler A** führt die Schritte 11a bis 11f aus, danach **Spieler B** dieselben:
   - a) Reserven bestimmen (`Front`/`Rear_Area`).
   - b) **Bewegung und Kampf.** Die vier Segmente dürfen wiederholt werden, solange die Regel der fortgesetzten Bewegung es erlaubt (`Front`):
     1. Bewegung, wobei die Gegenseite reagieren darf
     2. Ausfallprüfung für alle Fahrzeuge, die sich bewegt haben (Engine, §5.6)
     3. Kampf (§5.7):
        - Artillerie vorn oder hinten
        - **Sperrfeuer**, versiegelt geplant (§5.8)
        - Ausweichen vor dem Angriff
        - Kräftezuteilung, versiegelt
        - Panzerabwehrfeuer, gleichzeitig
        - Nahangriffe und Erkundungsangriffe
     4. Reserven freigeben
   - c) Bewegung der Lkw-Kolonnen der zweiten und dritten Linie (`Rear_Area`/`Logistics`) und Transport der Gefangenen.
   - d) Bahntransport (Commonwealth, M1 nur Endpunkt).
   - e) Instandsetzung: abschleppen, dann reparieren (`Rear_Area`).
   - f) Spähtrupps und Aufklärung, wenn es in diesem Abschnitt keinen Kampf gab (`Front`).

**Zugende**
12. Strategische Rückkehr und Wartung der Flugzeuge (Stufe B), Siegpunkte prüfen, Statistik-Snapshot schreiben, Zustands-Hash protokollieren.

Jede Phase ist in der Engine ein eigener Zustand (`Ds.Sequence.Phase_Id`). Ein Zug ist eine feste Liste von Phasen. Damit lassen sich Phasen gezielt testen, überspringen (zum Beispiel ohne Luft) oder protokollieren.

---

## 4. Kernbegriffe

- **Handlungspunkte (HP).** Jede Einheit hat pro Operationsabschnitt einen Vorrat an HP. Alles kostet HP: Bewegung, Kampf, Laden, Bau. Die HP verfallen am Ende des Abschnitts. Wer mehr verbraucht, darf das, sammelt aber **Desorganisation**, und zwar einen Punkt pro zusätzlichem HP. Ein großer Verband bewegt sich mit dem niedrigsten HP-Wert seiner Teile. Infanterie auf Lkw übernimmt den HP-Wert der Lkw.
- **Zusammenhalt.** Er hat eine Skala mit positiver Obergrenze und einem Tiefpunkt, ab dem eine Einheit handlungsunfähig ist und sich bei Feindkontakt ergibt. Zusammenhalt sinkt durch Überanstrengung und schwere Verluste. Er steigt durch Ruhe, aber durch Ruhe allein höchstens bis zur Null, und durch Siege. Der Zusammenhalt verschiebt die Moral im Augenblick des Kampfes. Grenzen und Raten stehen in `data/cohesion.csv`.
- **Gliederungspunkte (GP).** Sie sind die Stärke einer Einheit, getrennt nach Waffenklasse (Infanterie, Panzer nach Typ, Geschütze nach Typ, Panzerabwehr, Flak). **Effektive Stärke** = Kampfwert × eingesetzte GP / 10, gerundet. Die Summe über alle beteiligten Einheiten bildet man vor dem Teilen. Schwache Kräfte werden nach einer Sonderregel behandelt. Das ist eine Struktur und kein Tabellenwert. Sie kommt in `Ds.Combat.Strength` mit eigenen Rundungstests.
- **Kontrollzonen und Stapeln.** Sie gelten je Feld, mit Grenzen in Stapelpunkten.
- **Gelände.** Jedes Gelände hat ein Profil: HP-Kosten, Ausfallfaktor, Modifikatoren für Sperrfeuer, Panzerabwehr und Nahangriff sowie eine Stapelgrenze. Die Struktur ist eine eigene Geländetabelle. Die Werte stehen in `data/terrain.csv`.

---

## 5. Teilsysteme als Module

Für jedes Modul gibt es Eingaben, Ausgaben und das Ada-Paket. Alle Pakete liegen unter `src/` mit dem Präfix `Ds`. Module greifen nicht direkt auf den Zustand anderer Module zu. Sie bekommen einen schreibgeschützten Ausschnitt (`View`) und geben **Ereignisse** zurück (`Ds.Events`), die die Engine anwendet. Dadurch lässt sich jedes Modul allein testen und austauschen.

### 5.0 Grundpakete
| Paket | Aufgabe |
|---|---|
| `Ds.Types` | Grundtypen: Seiten, Rollen, Ids, Festkommamengen (`Supply_Tenths`) |
| `Ds.Dice` | Zufall mit Seed, ganzzahlig; `Roll_2d6_Sum`, `Roll_D66`, `Roll_Percent`; Protokoll jedes Wurfs mit Zweck |
| `Ds.Map` | Hexraster, Gelände, Straßen und Pisten, Küste, Häfen, Brunnen; Nachbarn, Wege |
| `Ds.Units` | Einheiten und Gliederung (Division, Brigade, Bataillon), GP je Waffenklasse, HP, Zusammenhalt, Moral, Vorräte am Mann |
| `Ds.State` | Gesamter Spielzustand und `Hash` (FNV-1a über die kanonische Darstellung) |
| `Ds.Events` | Ereignistypen und Anwendung auf den Zustand |
| `Ds.Sequence` | Phasenfolge (§3), fragt die zuständige Rolle |
| `Ds.Data` | Lädt `data/*.csv`, prüft Schema und Quellenspalte, meldet Fehler mit Datei und Zeile |

### 5.1 Initiative – `Ds.Initiative`
- **Ein:** Initiativwerte je Seite und Zeitraum (`data/initiative.csv`), Würfel.
- **Aus:** Seite mit Initiative für die Woche. Danach wählt diese Seite in jedem Abschnitt A oder B.
- **Tabellenstruktur:** Sie hat als Achse den Zeitraum, als Wert die Bewertung je Seite. Der Vergleich ist Wert plus Würfel.

### 5.2 Bewegung – `Ds.Movement`
- **Ein:** Einheit, Weg, Geländeprofil, Kontrollzonen, Wetter, Treibstoff.
- **Aus:** verbrauchte HP, Ausfallpunkte (an §5.6), Treibstoffverbrauch (an §5.4), Ereignis „Reaktion möglich“ für die Gegenseite.
- **Sonderfälle:** fortgesetzte Bewegung (mehrere Runden aus Bewegung und Kampf), Reaktion, Lösen vom Feind, Motorisierung durch Lkw.

### 5.3 Wetter – `Ds.Weather`
- **Ein:** Datum, also Jahreszeit (vier Jahreszeiten nach Wochen), Gebiet, Würfel.
- **Aus:** Wetter je Abschnitt und Gebiet. Es verändert HP-Kosten, Ausfall, Verdunstung, Flugbetrieb und Bau.
- **Tabellenstruktur:** Zeilen sind Jahreszeiten, Spalten sind die Wurfbereiche (11–66), die Zellen sind Wettertypen. Dazu kommt eine Zuordnung von Wetterzonen zu Gebieten.

### 5.4 Nachschub – `Ds.Supply` (mit Unterpaketen)
Vier Güterarten, alle als Punkte mit fester Tonnenäquivalenz (`data/supply_types.csv`).

| Unterpaket | Ein | Aus |
|---|---|---|
| `Ds.Supply.Fuel` | Fahrzeugtyp, Strecke in HP, Wetter | Verbrauch, Verdunstung und Verluste in Depots und unterwegs |
| `Ds.Supply.Ammo` | Waffenklasse, Kampfart (Sperrfeuer, Panzerabwehr, Nahangriff, Flak), eingesetzte GP | Verbrauch. Jede GP trägt Munition für einen Einsatz, mehr kommt aus Lkw oder Depot im Feld |
| `Ds.Supply.Stores` | GP je Einheit | Wochenbedarf. Fehlmengen bedeuten geringere Leistung und Abnutzung |
| `Ds.Supply.Water` | GP, Fahrzeuge, Wetter, Brunnen | Bedarf je Abschnitt. Brunnen haben Ergiebigkeit, Erschöpfung, Wiederauffüllen durch Regen und Vergiften/Entgiften. Dazu kommen Wasserleitungen und Folgen von Wassermangel |
| `Ds.Supply.Dumps` | Lage, Kapazität (Feld und Stadt), Bestände | Lagern, Ausgeben, Sprengen, Scheindepots |
| `Ds.Supply.Network` | Depots, Lkw-Linien, Verbände | Wer wo was ziehen kann. Bedarfsliste je Verband, auch als Planungshilfe für die KI |

**Unveränderliche Bilanz (Testinvariante).** Für jede Güterart gilt pro Zug: Anfangsbestand + Zugang = Endbestand + Verbrauch + Verlust (Verdunstung, Zerstörung, Erbeutung). Jede Abweichung ist ein Fehler mit Datei und Zeile.

### 5.5 Transport – `Ds.Transport`
| Unterpaket | Inhalt |
|---|---|
| `Ds.Transport.Trucks` | Lkw-Punkte, je 10 Fahrzeuge, in den Klassen leicht, mittel und schwer. Tragfähigkeit und HP je Klasse. **Erste Linie**: am Verband, ohne eigenen Spielstein. **Zweite Linie**: zwischen Depot vorn und Verband. **Dritte Linie**: zwischen Hafen und Hauptdepots. Lkw verbrauchen Treibstoff und Wasser und fallen aus |
| `Ds.Transport.Ports` | Häfen groß oder klein, mit Effizienzstufe und Kapazität. Die Kapazität sinkt durch Bomben, Minen und Sperrung und steigt durch Instandsetzung |
| `Ds.Transport.Convoys` | Konvois der Achse mit Tonnage nach Monat und Lage, Seewegen, Planung eine Woche im Voraus und Verlusten durch Luft und See. Küstenschifffahrt der Achse als eigene Einheiten, die des Commonwealth nur durch die Hafenkapazität begrenzt. Malta als Druckparameter |
| `Ds.Transport.Rail` | Commonwealth-Bahn (M1: Endpunkt) |
| `Ds.Transport.Air_Lift` | Lufttransport (Stufe B) |

**Tabellenstruktur Konvois:** Eine Tabelle hat als Achse den Monat und liefert eine Konvoistufe. Eine zweite hat als Achsen die Konvoistufe und den Würfel und liefert die Tonnage. Seewege haben je eigene Verlustmodifikatoren. Hafenkapazität: Zeile ist der Hafen, Spalte die Effizienzstufe, die Zelle die Kapazität je Güterart.

### 5.6 Ausfall und Instandsetzung – `Ds.Breakdown`, `Ds.Repair`
- **Ausfall:** Jede Fahrzeugklasse hat einen Ausfallwert. Jedes betretene Feld bringt Ausfallpunkte nach Gelände. Am Bewegungsende sucht man aus den gesammelten Punkten und dem Ausfallwert die Spalte, würfelt die 2W6-Summe und erhält einen **Prozentsatz ausgefallener Fahrzeuge**. Ausgefallene Fahrzeuge kann man abschleppen, im Feld reparieren oder verlieren, auch an den Feind. Betroffen sind nur Lkw, Panzer, Spähwagen und Selbstfahrlafetten.
- **Instandsetzung:** Es gibt Feldreparatur und Reparatur in einer Werkstatt, provisorisch oder groß. Jeder Versuch kostet Material, ob er gelingt oder nicht. Das Ergebnis sind reparierte GP bzw. ein Prozentsatz. Zerstörte Panzer lassen sich bergen. Panzerbergeeinheiten sind ein eigener Typ.
- **Tabellenstruktur:** Für den Ausfall sind die Zeilen Bänder der gesammelten Ausfallpunkte, die Spalte wird nach dem Ausfallwert verschoben, die Wurfsumme gibt den Prozentsatz. Für die Instandsetzung sind die Achsen Fahrzeugart, Art des Schadens, Werkstatttyp und Würfel.

### 5.7 Landkampf – `Ds.Combat`
Ablauf pro Kampfsegment:
1. `Ds.Combat.Position`: Geschütze und Panzer werden vorn oder hinten gestellt.
2. `Ds.Combat.Artillery`: **Sperrfeuer**, siehe §5.8. Es ist austauschbar.
3. `Ds.Combat.Withdraw`: Der Verteidiger kann vor dem Angriff ausweichen. Das kostet HP, und er darf nicht gebunden sein.
4. `Ds.Combat.Assign`: Beide Seiten teilen versiegelt GP auf Panzerabwehr oder Nahangriff auf und dürfen GP zurückhalten. Der Angreifer kann Angriffe als Erkundung markieren.
5. `Ds.Combat.Anti_Armor`: Gleichzeitiges Feuer. Effektive Panzerabwehrpunkte und Würfel ergeben Schadenspunkte, die gegen den Panzerschutz des Ziels verrechnet werden. Zerstörte Panzer bleiben als bergbare Wracks liegen.
6. `Ds.Combat.Assault`: **Nahangriff**. Die Angriffsdifferenz ist Angriffspunkte minus Verteidigungspunkte. Sie wird verändert durch Gelände, Moralvergleich (mit Zusammenhalt), verbundene Waffen und die Größe des Verbands. Das Ergebnis sind Verluste in Prozent bzw. Gefangene, Bindung und Rückzug. Es gibt auch Überrennen und Erkundungsangriffe.
7. `Ds.Combat.Morale`: Grundmoral je Einheit, verschoben durch Zusammenhalt, plus Ausbildung. Die Tabellenstruktur hat als Achsen die Differenz der angepassten Moralwerte und liefert eine Verschiebung der Angriffsdifferenz.
8. `Ds.Combat.Prisoners`: Gefangene, Bewachung und Abtransport.

**Ausgabe des Moduls:** Ereignisse mit Verlusten **je Ursache** (`Cause = Barrage | Air_Support | Anti_Armor | Assault | Attrition | Breakdown`). Das ist die Grundlage der Statistik in §8.

**Tabellenstrukturen:** Panzerabwehr hat als Zeilen Bänder der effektiven Punkte, als Spalten den Würfel und als Zellen Schadenspunkte. Nahangriff hat als Spalten die Differenzbänder einschließlich Überrennen, als Zeilen den Würfel und als Zellen die Verlustprozente beider Seiten plus Bindungs- und Rückzugszeichen. Die Inhalte kommen in `data/`, die Achsen sind im Schema der CSV festgelegt.

### 5.8 ARTILLERIE (Sperrfeuer), eigenes austauschbares Modul
**Paket:** `Ds.Combat.Artillery` mit der Schnittstelle `Barrage_Model`.

```ada
package Ds.Combat.Artillery is
   type Barrage_Model is interface;
   procedure Resolve
     (Model   : Barrage_Model;
      View    : Barrage_View;      --  Geschütze, Stellung, Ziele, Gelände, Munition
      Dice    : in out Ds.Dice.Stream;
      Result  : out Barrage_Result) is abstract;  --  Ereignisse + Statistik-Datensatz
end Ds.Combat.Artillery;
```

**Erste Umsetzung `Blueprint_Barrage`, einfach gehalten:**
- Geschütze stehen **vorn** oder **hinten**. Vorn dürfen sie Feuer zusammenfassen, auch über Feldgrenzen hinweg, und auf mehrere Ziele verteilen. Die Fähigkeit, Feuer zu bündeln, kann je Nation eingeschränkt sein, als Parameter. Vorn stehende Geschütze sind beim Nahangriff verwundbar. Hinten dürfen sie weder bündeln noch teilen.
- Ziele sind Nachbarfelder und werden nach **Art** (Infanterie, Panzer, Geschütze) oder nach bekannter Einheit gewählt.
- Ablauf: Erst werden alle Ziele festgelegt. Dann wird jedes Ziel einzeln aufgelöst. Alle Ergebnisse gelten gleichzeitig am Ende des Schritts.
- **Tabellenstruktur:** Die Zeilen sind Bänder der effektiven Sperrfeuerpunkte, die Spalten Wurfbereiche (11–66), mit Verschiebung durch das Gelände. Die Zellen sind je Zielart (Personal, Panzer, Geschütze) eines von: kein Effekt, **niedergehalten** (keine Bewegung, keine Panzerabwehr, kein Angriff für den Rest des Segments) oder Verluste. Ein zweiter Wurf prüft Lkw im Ziel.
- Die Munition wird je Feuer abgezogen (§5.4 Ammo).
- Ein Störfeuer zum Fernhalten nutzt denselben Ablauf.

**Parameter (`data/artillery.csv`, `data/barrage_table.csv`)**

| Datei | Spalten |
|---|---|
| `artillery.csv` | `gun_class, barrage_rating, ammo_per_gp, can_coordinate, coordinate_scope (same_hex/any), vuln_forward, source, source_ref` |
| `barrage_table.csv` | `points_band_lo, points_band_hi, roll_lo, roll_hi, target_class, result_kind, result_value, source, source_ref` |
| `barrage_terrain.csv` | `terrain, column_shift, source, source_ref` |

**Spätere Varianten:** Unter derselben Schnittstelle sind weitere Modelle geplant, etwa `Linear_Barrage` (Wirkung proportional zu den Punkten, ohne Tabelle) und `Suppression_First` (mehr Niederhalten, weniger Verluste). Gewählt wird pro Lauf mit `--barrage-model=...`.

**Teststatistik Artillerie** (aus jedem Lauf, Auswertung über viele Seeds):
- Wirkung je Feuerauftrag: Anteil niedergehalten, Verlust-GP je Auftrag, Mittelwert, Streuung und Perzentile je Zielart und Punkteband.
- Verbrauch: Munitionspunkte je Auftrag und je verlorener Feind-GP.
- **Anteil am Kampfergebnis:** Feindverluste durch Sperrfeuer geteilt durch alle Feindverluste, je Seite und Szenario.
- **Ablation:** dieselben Seeds mit dem Modell `No_Barrage` laufen lassen. Gemessen werden die Veränderung der Siegquote und der Frontlinie sowie die Kampfdauer bis Tobruk.
- Unit-Tests: Ränder der Bänder, Rundung, gleichzeitige Anwendung, Munitionsabzug, „hinten darf nicht teilen“.

### 5.9 LUFTNAHUNTERSTÜTZUNG (CAS), eigenes austauschbares Modul
**Paket:** `Ds.Air.Ground_Support` mit der Schnittstelle `Ground_Support_Model`, mit derselben Form wie bei der Artillerie.

**Erste Umsetzung `Blueprint_Ground_Support`, einfach gehalten:**
- Missionen werden im Abschnitt der Luftunterstützung (§3, Schritt 10) mit Zielfeld und Zielart zugeteilt.
- **Bombenangriff auf Truppen:** Bombenlast in Tonnen plus Würfel (11–66) ergibt die Zahl **niedergehaltener Einheiten** in Bataillonsäquivalenten. Panzer und Geschütze zählen dabei doppelt. Die Wahl der Ziele folgt der Logik des Sperrfeuers.
- **Tiefangriff:** Taktische Luftpunkte plus Würfel ergeben **verlorene GP** einer Zieleinheit. Jedes Flugzeug greift nur ein Ziel an. Mögliche Zielarten sind Infanterie, Kolonnen, Lkw am Verband (nur bestimmte Typen), Depots, Flugzeuge am Boden, Hafen, Wasserleitung und Panzer (nur Spezialtypen).
- **Angriff auf Kolonnen und Depots:** Das Ergebnis sind zerstörte Lkw-Punkte bzw. Vorräte. Die Verluste werden auf Lkw-Klassen und Ladungen verteilt.
- Davor wirken **Abfangen bzw. Jagdschutz** auf dem Flugweg und **Flak** im Zielfeld (`Ds.Air.Intercept`, `Ds.Air.Flak`). In großen Städten gibt es Einschränkungen.
- Jede Mission verbraucht Treibstoff und Munition auf dem Flugplatz und erfordert Wartung, bevor der nächste Einsatz möglich ist (`Ds.Air.Maintenance`,). Abgeworfene Bomben gelten auch beim Abbruch als verbraucht.
- **Stufe A (abstrakt):** Statt einzelner Flugzeuge hat jede Seite pro Abschnitt Luftpunkte. Die Mission wird mit derselben Tabellenstruktur aufgelöst, ohne Luftkampf, aber mit einem pauschalen Flak-Abschlag.

**Parameter**

| Datei | Spalten |
|---|---|
| `air_support.csv` | `aircraft_class, bombload_t, tacair, can_strafe, can_dive, fuel_per_sortie, ammo_per_sortie, source, source_ref` |
| `air_bombard_table.csv` | `tonnage_band_lo, tonnage_band_hi, roll_lo, roll_hi, target_type, result_kind, result_value, source, source_ref` |
| `strafing_table.csv` | `tacair_band_lo, tacair_band_hi, roll_lo, roll_hi, target_type, result_value, source, source_ref` |
| `flak.csv` | `aa_class, rating, source, source_ref` |
| `air_abstract.csv` | `side, period, air_points_per_stage, flak_loss_pct, source, source_ref` |

**Teststatistik CAS:**
- Wirkung je Einsatz: Anteil niedergehaltener Einheiten, Verlust-GP, zerstörte Lkw und Vorräte, je Zielart und Lastband.
- Verbrauch: Treibstoff und Munition je Einsatz und je Wirkungseinheit. Die eigenen Verluste je Einsatz kommen aus Flak und Luftkampf.
- **Anteil am Kampfergebnis:** Verluste durch Luftnahunterstützung geteilt durch alle Verluste. Dazu kommt die **Wirkung auf den Nachschub**, also zerstörte Lkw-Tonnage geteilt durch die gesamte transportierte Tonnage.
- **Ablation:** Läufe mit `No_Air_Support` auf denselben Seeds.
- **Wechselwirkung:** Nach Niederhalten (durch Sperrfeuer oder aus der Luft) wird die Angriffsdifferenz im Nahangriff gemessen. Daran sehen wir, ob die beiden Module zusammen zu stark werden.

### 5.10 Luftkrieg (Stufe B) – `Ds.Air`
`Ds.Air.Squadrons` umfasst Staffeln und Bodenpersonal. Das Bodenpersonal ist als Fahrzeuggruppe mit HP abgebildet und betreut eine Flugzeugklasse mit begrenzter Zahl. Dazu gehören `Ds.Air.Facilities` (Flugplatz und Landestreifen mit Kapazität und Schaden; M1 ohne Flugbootbecken), `Ds.Air.Flight` (Reichweite, Flugweg, Abfangen), `Ds.Air.Maintenance` (tanken, bewaffnen, überholen) und `Ds.Air.Combat` (Jagdschutz, Alarmstart, Luftkampf, Flak). Piloten zählen als einfacher Erfahrungswert. Malta kommt nicht in M1.

### 5.11 Bau und Pioniere – `Ds.Construction`
- **Ein:** Pioniere als Führung, Arbeitskräfte, Material, Wetter.
- Die Arbeitskräfte dürfen in diesem Abschnitt keine HP verbrauchen, sonst ruht der Bau.
- **Aus:** fertige Anlagen zu Beginn eines späteren Abschnitts. Mögliche Anlagen: Minenfeld, Stellung (Stufen), Straße oder Piste, Bahn (später), Flugfeld, Werkstatt, Depot und Scheindepot, Wasserleitung.
- **Tabellenstruktur:** Zeilen sind Bauart, Spalten sind Dauer in Abschnitten, Arbeits-GP, Material und Treibstoff.

### 5.12 Verstärkung, Ersatz, Abzug – `Ds.Reinforcements`
- **Verstärkungen** sind ganze Einheiten nach Zeitplan (`data/oob_m1.csv`, historisch).
- **Ersatz** sind GP je Klasse. Die Achse zieht sie aus einem Pool und schickt sie per Konvoi. Das Commonwealth bekommt sie aus der Produktion, mit Vorlauf.
- **Abzüge** sind historisch und als Ereignis im Szenario hinterlegt. Ersatz braucht Ausbildung, bevor er die volle Moral hat.

### 5.13 Aufklärung und Nebel des Krieges – `Ds.Intel`
- Spähtrupps kosten HP und Munition und liefern Berichte mit Genauigkeitsstufen. Dazu kommt die Luftaufklärung.
- Jede Rolle sieht nur ihre `Role_View`: eigene Informationen plus gemeldete Feindinformationen mit Zeitstempel.
- Scheindepots und Wracks erzeugen falsche oder veraltete Bilder.

### 5.14 Sieg – `Ds.Victory`
- **M1a:** Wer Tobruk am Szenarioende hält, gewinnt. Stufen für zusätzlich gehaltene Orte (Bardia, Benghasi, Orte in Ägypten). Das ist eine Struktur nach eigener Wahl. Die Stufen schreiben wir mit eigenen Namen in `data/victory_m1.csv`.
- **Zusätzlich zur Messung:** Punkte für Ziele, eigene Verluste, Nachschubstand und Lkw-Bestand am Ende. Sie dienen nur der Statistik, nicht dem Sieg.

---

## 6. Datenmodell (`data/`)

### 6.1 Format
- Die Dateien sind CSV in UTF-8, mit Kopfzeile und Komma als Trenner, ohne Anführungszeichen in Zahlenfeldern. `Ds.Data` lädt sie und meldet jeden Fehler mit Datei, Zeile und Spalte.
- **Pflichtspalten in jeder Wertedatei:**
  - `source`: `hist` (historische Quelle) oder `own` (eigener Designwert, begründet in `docs/BALANCE.md`).
  - `source_ref`: Bei `hist` ein Schlüssel aus `SOURCES.md` plus Seite, zum Beispiel `CMH-xxx:p123`. Bei `own` die Nummer der Balancing-Notiz.
  - `note` (optional).
- Fehlende Zellen werden zunächst mit `own` aus einer einfachen Formel gefüllt, in `docs/BALANCE.md` hergeleitet und mit `tbd` vermerkt, bis eine historische Quelle gefunden ist.

### 6.2 Dateien (geplant für M1)
| Datei | Inhalt |
|---|---|
| `scenario_m1a.csv`, `scenario_m1b.csv` | Beginn, Ende, Maßstab (`hex_km`), Startlage, aktive Module |
| `map_m1.csv` | Felder: Koordinate, Gelände, Straße oder Piste, Küste, Hafen, Brunnen, Ort |
| `terrain.csv` | Geländeprofil (§4) |
| `oob_m1.csv` | Gliederung und Ankunftsplan: Einheit, Übergeordneter Verband, GP je Klasse, HP, Grundmoral, Ankunft |
| `weapons.csv` | Waffen- und Fahrzeugklassen: Kampfwerte, Panzerschutz, Verwundbarkeit, Ausfallwert |
| `supply_types.csv` | Güterarten, Tonnenäquivalent |
| `consumption.csv` | Verbrauch je Klasse und Tätigkeit (Treibstoff je HP, Wasser je GP, Verpflegung je GP und Woche, Munition je Einsatz) |
| `trucks.csv` | Lkw-Klassen: Tragfähigkeit, HP, Verbrauch, Ausfallwert |
| `ports.csv` | Häfen: Typ, Effizienzstufen, Kapazität je Stufe |
| `convoys.csv` | Monatsstufe, Tonnagebänder, Seewege und Verlustmodifikatoren |
| `wells.csv` | Brunnen: Ergiebigkeit, Erschöpfung, Erholung |
| `weather.csv` | Jahreszeit und Wurfbereich, daraus der Typ; Gebietszonen |
| `breakdown.csv`, `repair.csv` | Tabellen nach §5.6 |
| `cohesion.csv`, `morale.csv` | Grenzen und Raten des Zusammenhalts, Tabelle der Moralverschiebung |
| `anti_armor_table.csv`, `assault_table.csv` | Tabellen nach §5.7 |
| `artillery.csv`, `barrage_table.csv`, `barrage_terrain.csv` | §5.8 |
| `air_support.csv`, `air_bombard_table.csv`, `strafing_table.csv`, `flak.csv`, `air_abstract.csv` | §5.9 |
| `construction.csv` | §5.11 |
| `initiative.csv`, `victory_m1.csv` | §5.1, §5.14 |

### 6.3 Freie historische Quellen (`SOURCES.md`)
- U.S. Army Center of Military History (CMH): Bände zum Mittelmeer und Nordafrika. US-Regierungswerke sind gemeinfrei.
- Playfair u. a., *The Mediterranean and Middle East*, Bd. I–III (britische amtliche Geschichte; Crown Copyright für veröffentlichte Werke vor 1975 abgelaufen, im Einzelfall prüfen). Daraus nehmen wir Fakten und Zahlen.
- Neuseeländische und australische amtliche Geschichten (NZETC bzw. AWM): nur zum Lesen. Fakten dürfen wir übernehmen, Text nicht.
- Freie Geodaten für die Karte (OpenStreetMap, ODbL, mit Nennung) und gemeinfreie Kartenblätter der Zeit.
- Jede Zahl mit `hist` bekommt in `SOURCES.md` einen Schlüssel mit Titel, Band und Seite.

---

## 7. KI-Spieler-Schnittstelle und Batchläufe

### 7.1 Schnittstelle
```ada
package Ds.Agents is
   type Role_Agent is interface;
   procedure Decide
     (Agent  : in out Role_Agent;
      Phase  : Ds.Sequence.Phase_Id;
      View   : Ds.Views.Role_View;        --  nur, was diese Rolle sehen darf
      Inbox  : Ds.Messages.Message_List;  --  Nachrichten anderer Rollen der eigenen Seite
      Orders : out Ds.Orders.Order_List;  --  Befehle dieser Phase
      Outbox : out Ds.Messages.Message_List) is abstract;
end Ds.Agents;
```
- Die Engine fragt in jeder Phase nur die zuständige Rolle (Tabelle in §2) und prüft jeden Befehl. Ein ungültiger Befehl wird abgelehnt, mit Grund protokolliert und **nicht** still korrigiert.
- Agenten bekommen einen eigenen, abgeleiteten Zufallsstrom (Seed, Seite, Rolle). Dadurch bleiben die Würfel des Spiels unabhängig von den Entscheidungen der KI.
- **Erste KI-Familie `Rule_Agent`** ist regelbasiert, mit Gewichten in `data/ai_*.csv`:
  - `Supreme`: Ziel je Woche aus Lage und Nachschubvorhersage, zum Beispiel „Tobruk halten“ oder „angreifen, wenn Vorräte für N Abschnitte reichen“.
  - `Logistics`: Ladeplan nach Bedarfsprognose, Tonnage nach Engpass.
  - `Rear_Area`: Lkw-Zuteilung als Transportproblem (gierig nach Priorität, später Min-Cost-Flow), Wasser zuerst.
  - `Air`: Missionen nach Anforderung der Front und Flakrisiko.
  - `Front`: Bewegung zu Zielen, Angriff nur bei positiver erwarteter Differenz und genug Munition.
- Später kommen weitere Familien hinzu, zum Beispiel Suche mit Simulation nach vorn oder gelernte Gewichte. Sie nutzen dieselbe Schnittstelle.
- **Menschen** spielen über `Ds.Agents.Human`. Dieser Agent nimmt Befehle von der Oberfläche (WASM, Ganzzahl-Schnittstelle nach D-004) oder aus einer Befehlsdatei entgegen.

### 7.2 Headless-Läufer
- Aufruf: `ds_sim --scenario=m1a --seeds=1..1000 --agents=rule,rule --barrage-model=blueprint --air-model=blueprint --air-level=A --out=runs/<name>/`.
- Ausgabe je Seed:
  - `summary.csv` mit Sieger, Siegstufe, Zugzahl, Verlusten je Ursache, Verbrauch je Gut, Lkw-Ausfällen, Konvoiverlusten und Hash des Endzustands.
  - Optional `turns.csv` (ein Datensatz je Zug) und `events.log`.
- Zusammenfassung über alle Seeds mit `tools/stats` (Ada oder ein kleines Skript): Mittelwerte, Konfidenzintervalle und Siegquoten.
- Lange Läufe laufen über `tools/gates.sh` (fortsetzbar, je Commit) und schreiben nicht ins Repo, sondern nach `runs/`. Das Verzeichnis steht in `.gitignore`.

---

## 8. Test- und Statistikplan

### 8.1 Build-Regeln (Fleet)
- Plain Ada, SPARK-tauglich (D-001). Für den Kern gilt die web-sichere Teilmenge, also keine Tasks, keine Dateizugriffe im Kern und keine Gleitkommazahlen im Zustand.
- `-gnatwa -gnatwe`, warnungsfrei auf GNAT 12.3 (`/workspace/gnat123/bin/gnatmake`) und GNAT 14 (`gnatmake-14`) (D-012, D-015).
- Nativ mit `-gnata` und statischer Laufzeit (D-002, D-003). WASM mit `-gnatp` plus nativer `-gnata`-Smoke, die jede Unit einmal aufruft (D-027).
- **Hash-Gleichheit nativ und WASM:** Ein festes Szenario mit festem Seed über N Züge muss auf beiden Wegen denselben `Ds.State.Hash` liefern. Das ist eine eigene Suite in `./run-tests.sh`.
- Einziger Einstieg ist `./run-tests.sh`: eine Zeile je Suite, `smoke ok` als letzte Zeile, der Exitcode ist das Urteil.
- Bei Bugfixes kommt zuerst der rote Test, dann der Fix.

### 8.2 Suiten
| Suite | Inhalt |
|---|---|
| `unit` | Je Modul: Ränder der Tabellenbänder, Rundung, HP-Kosten, Ausfallprozent, Verbrauchsformeln, Hafenkapazität |
| `data` | Schema und Quellenspalte jeder CSV, fehlende Zellen, Bandlücken und Überlappungen |
| `invariants` | Bilanz je Gut (§5.4), keine negativen Bestände, GP ≥ 0, Zusammenhalt in seinen Grenzen, Einheiten nie in zwei Feldern |
| `sequence` | Phasenfolge eines Zuges als Goldprotokoll, A/B-Tausch, dreifacher Abschnitt |
| `determinism` | Derselbe Seed gibt denselben Hash; ein anderer Seed gibt einen anderen Verlauf; der Agent-Zufall stört die Spielwürfel nicht |
| `wasm_hash` | nativ = WASM (§8.1) |
| `batch_small` | 50 Seeds M1a mit `Rule_Agent`: läuft durch, keine Ablehnungsstürme, Plausibilitätsbänder (z. B. fällt Tobruk nicht in jedem Lauf in Woche 1) |
| `release_sources` | Vor jeder Veröffentlichung: jede Zeile ist `hist` oder `own`, jeder Schlüssel steht in `SOURCES.md`, jede Notiz in `docs/BALANCE.md` (Teil der Suite `data`) |

### 8.3 Statistik für das Balancing
- **Kennzahlen je Szenario:** Siegquote je Seite (Ziel nahe der Geschichte, Bandbreite festlegen), Woche des Falls bzw. Haltens von Tobruk, Frontverlauf über die Zeit, Verluste je Ursache, Verbrauch je Gut im Vergleich zu historischen Größenordnungen, Lkw-Ausfallrate, Konvoiverluste.
- **Artillerie und CAS:** wie in §5.8 und §5.9, also Wirkung je Einsatz, Verbrauch, Anteil am Kampfergebnis und Ablation.
- **Sensitivität:** Jeden Parameter in `artillery.csv` und `air_support.csv` um ±20 % verschieben und die Wirkung auf die Siegquote messen. Das zeigt, welche Stellschrauben wirklich zählen.
- **Abstimmung der Rollen:** Läufe mit der Nachrichtenverzögerung 0, 1 und 2 Phasen vergleichen. Wenn die Annahme stimmt, verliert die schlechter abgestimmte Seite häufiger.
- **Berichte:** Pro Batch erzeugt `tools/stats` eine `report.md` mit Tabellen. Diese Berichte bleiben in `runs/` und kommen nicht ins Repo. Nur ausgewählte Zusammenfassungen kommen nach `docs/BALANCE.md`.

---

## 9. Reihenfolge der Umsetzung (Vorschlag)
1. **Kern:** `Ds.Types`, `Ds.Dice`, `Ds.Data`, `Ds.State` mit Hash. Ein kleines Testszenario mit 3 Feldern, Depot, Verband, Verbrauch je Woche und Bilanzinvariante. Dazu `run-tests.sh` und Gates.
2. Karte M1 (eigene Zeichnung), Bewegung, HP und Zusammenhalt, Wetter, Ausfall.
3. Nachschubnetz, Lkw-Linien, Häfen, Konvois.
4. Landkampf einschließlich **Artillerie-Modul**, dann Nahangriff und Moral.
5. Luft in Stufe A mit **CAS-Modul**.
6. KI `Rule_Agent` für alle fünf Rollen, Headless-Läufer, erste Batchstatistik.
7. Kalibrierung mit eigenen Werten, Abgleich mit historischen Größenordnungen, `BALANCE.md`.
8. Luft Stufe B, Szenario M1b, später Oberfläche (WASM, D-025).

---

## 10. Offene Fragen an Robert
1. **Luft in M1:** Reicht für den Start Stufe A (abstrakte Luftpunkte, CAS trotzdem als eigenes Modul), mit voller Staffelwirtschaft erst nach den ersten Batchläufen? Oder soll Stufe B gleich in M1?
2. **Kartenmaßstab:** Reichen etwa 8 km je Feld? Das sind für die Cyrenaika grob 70×30 Felder. Oder starten wir gröber, etwa mit 16 km, für schnellere Batchläufe?
3. **Zeitschnitt:** Drei Operationsabschnitte pro Woche (so rechnet der Kern jetzt), oder für M1 zunächst ein Abschnitt pro Woche, um schneller testen zu können?
4. **Siegziel für das Balancing:** Soll die KI-gegen-KI-Siegquote eher die Geschichte nachbilden (Tobruk hält 1941) oder ausgeglichen um 50 % liegen?
5. **Menschen:** Sollen in M1 schon Menschen eine Rolle übernehmen können, über eine Befehlsdatei oder eine einfache Konsole? Oder zuerst nur zehn KI-Spieler?
