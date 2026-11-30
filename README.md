# ExpenseTracker

ExpenseTracker je Flutter aplikacija za Android koja omogućuje evidentiranje osobnih prihoda i rashoda u eurima. Sučelje je na hrvatskom, a transakcije se spremaju u lokalnu SQLite bazu. Aplikacija radi bez korisničkog računa i udaljenog poslužitelja.

## Implementirane funkcionalnosti

- **Pregled financija.** Početni ekran prikazuje ukupne prihode, ukupne rashode, saldo i do pet najnovijih transakcija prema datumu. Saldo se računa iz svih spremljenih transakcija.
- **Unos transakcije.** Obrazac omogućuje odabir prihoda ili rashoda, unos iznosa, odabir kategorije i datuma te unos neobaveznog opisa. Popis kategorija ovisi o vrsti transakcije.
- **Validacija i spremanje.** Iznos mora biti pozitivan, uz najviše dvije decimale. Obrazac zahtijeva odgovarajuću kategoriju i valjan datum. Nakon uspješnog upisa pregled se osvježava. Ako upis ne uspije, unesene vrijednosti ostaju u obrascu.
- **Lokalna pohrana.** Pri prvom otvaranju baza dobiva početne kategorije. Iznosi se pohranjuju i zbrajaju kao cijeli centi, a iznosi za prikaz formatiraju se prema hrvatskom zapisu.

## Tehnologije

| Tehnologija | Uloga u projektu |
| --- | --- |
| Flutter i Dart | Android aplikacija. Provjereno razvojno okruženje koristi Flutter 3.50.1 stable i Dart 3.14.0. |
| Material 3 i `material_ui` | Tema, kontrole obrasca, kartice i odabir datuma. Zaključana verzija paketa je 1.11.1. |
| SQLite i `sqflite` | Lokalna pohrana transakcija i kategorija. Zaključana verzija paketa je 2.4.6. |
| `intl` | Oblikovanje iznosa prema hrvatskim postavkama. Zaključana verzija je 0.20.3. |
| `flutter_test` i `flutter_lints` | Jedinični i widget testovi te pravila statičke analize. |

Zahtjev `sdk: ^3.14.0` definiran je u [pubspec.yaml](pubspec.yaml). Točne verzije razriješenih ovisnosti nalaze se u [pubspec.lock](pubspec.lock).

## Arhitektura

Projekt koristi **MVVM** s UI i podatkovnim slojem. View prikazuje stanje i šalje korisničke akcije ViewModelu. `TransactionFormViewModel` validira unos i pokreće spremanje, a `OverviewViewModel` priprema stanje pregleda. Oba koriste `ChangeNotifier`. [Službeni Flutter vodič za arhitekturu](https://docs.flutter.dev/app-architecture/guide)

`TransactionRepository` definira sučelje podatkovnog sloja. `LocalTransactionRepository` mapira podatke u Dart modele i delegira SQLite operacije klasi `ExpenseDatabaseService`. `ExpenseTrackerApp` sastavlja ovisnosti, a testovi mogu umetnuti zamjenski repozitorij kroz konstruktor.

Kod spremanja zahtjev prolazi od obrasca preko ViewModela i repozitorija do SQLitea. Nakon uspješnog upisa repozitorij objavljuje promjenu, a ViewModel pregleda ponovno učitava saldo i najnovije transakcije. [SQLite pohrana u Flutteru](https://docs.flutter.dev/cookbook/persistence/sqlite)

## Struktura projekta

```text
expense_tracker/
├── android/                      Android manifest i Gradle konfiguracija
├── lib/
│   ├── main.dart                 Ulazna točka
│   ├── app.dart                  Tema, navigacija i sastavljanje ovisnosti
│   ├── data/
│   │   ├── models/               Transakcije, kategorije, rasponi i sažeci
│   │   ├── repositories/         Sučelje te lokalna i demo implementacija
│   │   └── services/             SQLite shema i upiti
│   └── ui/
│       ├── core/                 Tema i formatiranje vrijednosti
│       ├── overview/             Početni ekran, ViewModel i komponente
│       ├── transaction_form/     Obrazac i ViewModel za novi unos
│       ├── history/              ViewModel povijesti
│       └── statistics/           ViewModel statistike
├── test/                        Jedinični i widget testovi te testne zamjene
└── pubspec.yaml                  Postavke paketa i ovisnosti
```



## Primjena AI alata

- **Codex** korišten je za analizu zahtjeva, razradu MVVM arhitekture, razvoj zaslona i lokalne pohrane te dodavanje testova i dokumentacije.
- **Flutter Agent Skills** korišteni su za MVVM arhitekturu, prilagodljiv raspored, statičku analizu te izradu jediničnih i widget testova.
- **Dart & Flutter MCP Server** korišten je za statičku analizu projekta i provjeru povezanosti s Dart Tooling Daemonom. Uspješan hot restart preko MCP-a nije potvrđen.

Potvrđena uporaba AI alata odnosi se na razvojni proces. Uporaba drugih AI integracija nije potvrđena.

## Upiti za razvoj aplikacije

Kronološki zapis korisničkih upita za ExpenseTracker. Tekst upita prikazan je u izvornom obliku, uključujući naknadna pitanja, ponovljene zahtjeve i upute za commit.

<details>
<summary>01–13 · Okruženje, zahtjevi i arhitektura</summary>

**01 · Provjera Flutter razvojnog okruženja**

```text
Analiziraj moje trenutno Flutter
razvojno okruženje i postojeći projekt.
Provjeri koje Flutter i Dart verzije
koristim, koje su AI razvojne vještine
dostupne, jesu li aktivna projektna
pravila i je li Dart & Flutter MCP
Server povezan. Koristi dostupne alate
za provjeru, nemoj pretpostavljati da su
konfigurirani. Ne mijenjaj nijednu
projektnu datoteku. Prikaži rezultate
provjere, dostupne MCP alate, pronađene
Agent Skills i eventualne probleme.
Jasno razdvoji ono što si stvarno
provjerio od onoga što nije dostupno.
```

**02 · Zahtjevi i MVP**

```text
Djeluj kao softverski analitičar koji sudjeluje
u planiranju razvoja mobilne aplikacije.

Razvijam ExpenseTracker, mobilnu aplikaciju za
upravljanje osobnim financijama koristeći Flutter
i Dart.

Aplikacija treba omogućiti:
- Evidenciju prihoda i rashoda.
- Dodavanje, uređivanje i brisanje transakcija.
- Kategorizaciju transakcija.
- Pregled ukupnog salda.
- Pregled povijesti transakcija.
- Filtriranje prema kategoriji i datumu.
- Grafički prikaz statistike.
- Lokalnu pohranu podataka.

Aplikacija će se razvijati za Android, bez
autentikacije i bez udaljenog backenda.

Tvoj zadatak:

1. Definiraj funkcionalne zahtjeve.
2. Definiraj nefunkcionalne zahtjeve.
3. Izradi korisničke priče.
4. Za svaku priču definiraj kriterije prihvaćanja.
5. Predloži MVP aplikacije.
6. Identificiraj potrebne ekrane.
7. Identificiraj osnovne podatkovne modele.
8. Definiraj prioritete implementacije.
9. Predloži redoslijed razvoja.

Nemoj generirati programski kod.

Razdvoji obavezne funkcionalnosti od
funkcionalnosti koje se mogu dodati kasnije.

Nemoj dodavati funkcionalnosti koje nisu
nužne za definirani MVP bez obrazloženja.
```


**03 · Prijedlog Flutter arhitekture**

```text
Djeluj kao Flutter software architect.

Potrebno je projektirati arhitekturu mobilne
aplikacije ExpenseTracker na temelju prethodno
definirane specifikacije.

Prije predlaganja arhitekture prouči službene
Flutter preporuke:

https://docs.flutter.dev/app-architecture/guide
https://docs.flutter.dev/app-architecture/recommendations

Ako je dostupan Developer Knowledge MCP Server,
koristi ga za dohvaćanje relevantnih informacija.

Ako nije dostupan, to jasno navedi i nemoj
tvrditi da si ga koristio.

Predloži arhitekturu koja uključuje:

- UI i podatkovni sloj.
- View i ViewModel.
- Repository obrazac.
- Service komponente.
- Podatkovne modele.
- Upravljanje stanjem.
- Lokalnu SQLite pohranu.
- Dependency injection.
- Jednosmjerni tok podataka.

Objasni odgovornost svake komponente i
način njihove međusobne komunikacije.

Predloži strukturu direktorija i datoteka.

Za svaku važnu arhitekturnu odluku navedi
odgovarajuću službenu Flutter preporuku.

Nemoj još implementirati aplikaciju.

Izbjegavaj nepotrebne slojeve i prekomplicirana
arhitekturna rješenja.
```

**04 · Početna struktura projekta**

```text
Na temelju prethodno odobrene arhitekture
kreiraj početnu strukturu Flutter projekta.

Prije izmjena pregledaj postojeće datoteke.

Implementiraj samo osnovnu strukturu:
- Organizaciju direktorija.
- Početne podatkovne modele.
- Osnovna sučelja repozitorija.
- Početne ViewModel klase.
- Konfiguraciju aplikacije i teme.

Nemoj još implementirati sve funkcionalnosti.

Poštuj službene Flutter arhitekturne preporuke
i aktivna projektna Agent Rules pravila.

Nakon izmjena:
1. Prikaži koje su datoteke kreirane.
2. Objasni odgovornost svake komponente.
3. Pokreni statičku analizu ako je dostupna.
4. Navedi rezultate provjere.
5. Nemoj skrivati pogreške ili upozorenja.
```


**05 · Prijedlog korisničkog sučelja**

```text
Djeluj kao Flutter UI/UX developer.

Na temelju prethodno definirane specifikacije
predloži korisničko sučelje aplikacije
ExpenseTracker.

Koristi službene Flutter preporuke za
responzivnost i pristupačnost te Material 3.

Aplikacija treba imati četiri glavna ekrana:

1. Dashboard
2. Popis transakcija
3. Dodavanje i uređivanje transakcije
4. Statistika

Za svaki ekran definiraj:
- Elementе korisničkog sučelja.
- Raspored komponenti.
- Način navigacije.
- Korisničke interakcije.
- Stanja učitavanja i pogrešaka.
- Ponašanje pri praznom sadržaju.

Predloži odgovarajuće Flutter widgete.

Nemoj još generirati programski kod.

Obrazloži dizajnerske odluke i objasni kako
će sučelje biti prilagođeno različitim
veličinama zaslona.
```

**06 · Implementacija Dashboarda**

```text
Implementiraj Dashboard ekran aplikacije
ExpenseTracker koristeći Flutter i Dart.

Poštuj:
- Postojeću strukturu projekta.
- Odabranu MVVM arhitekturu.
- Aktivna Agent Rules pravila.
- Dostupne službene Flutter Agent Skills.
- Material 3 smjernice.

Dashboard treba sadržavati:
- Trenutačni saldo.
- Ukupne prihode.
- Ukupne rashode.
- Popis posljednjih pet transakcija.
- Gumb za dodavanje nove transakcije.

Za sada koristi privremene testne podatke.

Poslovnu logiku nemoj smještati izravno
u Flutter widgete.

Izradi manje komponente koje se mogu
ponovno koristiti.

Nakon implementacije:
1. Prikaži promijenjene datoteke.
2. Objasni strukturu widgeta.
3. Pokreni statičku analizu.
4. Navedi eventualne probleme.
5. Nemoj tvrditi da je vizualni prikaz
   provjeren ako aplikacija nije pokrenuta.
```

**07 · Ponovljeni zahtjev za implementaciju Dashboarda**

```text
Implementiraj Dashboard ekran aplikacije
ExpenseTracker koristeći Flutter i Dart.

Poštuj:
- Postojeću strukturu projekta.
- Odabranu MVVM arhitekturu.
- Aktivna Agent Rules pravila.
- Dostupne službene Flutter Agent Skills.
- Material 3 smjernice.

Dashboard treba sadržavati:
- Trenutačni saldo.
- Ukupne prihode.
- Ukupne rashode.
- Popis posljednjih pet transakcija.
- Gumb za dodavanje nove transakcije.

Za sada koristi privremene testne podatke.

Poslovnu logiku nemoj smještati izravno
u Flutter widgete.

Izradi manje komponente koje se mogu
ponovno koristiti.

Nakon implementacije:
1. Prikaži promijenjene datoteke.
2. Objasni strukturu widgeta.
3. Pokreni statičku analizu.
4. Navedi eventualne probleme.
5. Nemoj tvrditi da je vizualni prikaz
   provjeren ako aplikacija nije pokrenuta.
```

**08 · Dodavanje transakcije u SQLite**

```text
Implementiraj funkcionalnost dodavanja
nove transakcije u ExpenseTracker aplikaciju.

Prije početka pregledaj postojeću arhitekturu
i relevantne projektne datoteke.

Funkcionalnost treba omogućiti:
- Odabir prihoda ili rashoda.
- Unos iznosa.
- Odabir kategorije.
- Odabir datuma.
- Unos neobaveznog opisa.
- Spremanje transakcije u SQLite bazu.

Za iznose koristi prikaz koji izbjegava
probleme s preciznošću floating-point
vrijednosti pri financijskim izračunima.

Podijeli implementaciju na:
- Model.
- Data Service.
- Repository.
- ViewModel.
- View.

Koristi postojeće pakete kada je moguće.

Prije dodavanja novih ovisnosti provjeri
jesu li potrebne i kompatibilne s projektom.

Implementiraj validaciju:
- Iznos mora biti veći od nule.
- Kategorija mora biti odabrana.
- Datum mora biti ispravan.

Nakon implementacije:
1. Pokreni statičku analizu.
2. Predloži unit testove za validaciju.
3. Prikaži sve izmijenjene datoteke.
4. Objasni tok podataka kroz arhitekturu.
5. Navedi eventualne neuspjele provjere.

Nemoj implementirati druge funkcionalnosti
koje nisu dio ovog zadatka.
```


**09 · Predložak upita za novu funkcionalnost**

```text
Implementiraj sljedeću funkcionalnost
u postojećem Flutter projektu:

[FUNKCIONALNOST]

Zahtjevi:
[PRECIZNI KRITERIJI PRIHVAĆANJA]

Prije implementacije:
- Analiziraj postojeći kod.
- Identificiraj komponente koje treba izmijeniti.
- Provjeri odgovarajuću dokumentaciju.
- Provjeri postojeće testove.

Tijekom implementacije:
- Poštuj arhitekturu projekta.
- Nemoj mijenjati nepovezane datoteke.
- Nemoj nepotrebno dodavati nove pakete.
- Očuvaj postojeće funkcionalnosti.

Nakon implementacije:
- Pokreni flutter analyze.
- Pokreni relevantne testove.
- Objasni izmjene.
- Prikaži rezultate provjere.
- Navedi preostale probleme.
```


**10 · Strategija i implementacija automatiziranih testova**

```text
Djeluj kao Flutter QA engineer.

Analiziraj postojeći ExpenseTracker projekt
i definiraj strategiju automatiziranog testiranja.

Koristi službene Flutter preporuke:
https://docs.flutter.dev/testing/overview
https://docs.flutter.dev/app-architecture/case-study/testing

Ako su dostupni službeni Flutter Agent Skills
za testiranje, koristi ih i navedi koji
je Skill učitan.

Zadatak:

1. Analiziraj postojeće modele i ViewModele.
2. Identificiraj najvažnija poslovna pravila.
3. Generiraj unit testove za poslovnu logiku.
4. Generiraj widget testove za obrasce.
5. Predloži integracijski test glavnog scenarija.
6. Uključi pozitivne i negativne testove.
7. Provjeri granične vrijednosti.
8. Izbjegavaj testove koji ovise o stvarnim
   korisničkim podacima.

Koristi testne zamjene repozitorija kada je
potrebno izolirati komponente.

Nakon implementacije pokreni dostupne testove
i prikaži stvarne rezultate.

Za svaki neuspjeli test objasni uzrok.

Nemoj mijenjati poslovne zahtjeve kako bi
testovi bili uspješni.
```

**11 · Izrada hrvatskog README-a**

```text
Analiziraj postojeći ExpenseTracker Flutter projekt.

Na temelju stvarno implementiranog koda
izradi profesionalni README.md na hrvatskom.

README treba sadržavati:
- Opis aplikacije.
- Implementirane funkcionalnosti.
- Korištene tehnologije.
- Opis arhitekture.
- Strukturu projekta.
- Upute za instalaciju.
- Upute za pokretanje.
- Upute za testiranje.
- Upute za generiranje APK datoteke.
- Opis primjene AI alata tijekom razvoja.
- Poveznice na službenu Flutter dokumentaciju.

Nemoj opisivati funkcionalnosti koje nisu
implementirane.

Provjeri postojeće datoteke i pubspec.yaml
prije navođenja korištenih tehnologija.

Ne izmišljaj rezultate testova niti
korištene AI integracije.

Ako određeni podatak nije dostupan,
jasno ga označi kao nepotvrđen.
```


**12 · GitHub Actions CI**

```text
Djeluj kao Flutter DevOps developer.

Potrebno je implementirati osnovni
GitHub Actions CI workflow za postojeći
ExpenseTracker projekt.

Koristi službenu Flutter dokumentaciju
za kontinuiranu integraciju i isporuku.

Workflow se treba pokretati pri:
- Push događaju na main granu.
- Pull request događaju prema main grani.

Potrebne aktivnosti:
1. Preuzimanje izvornog koda.
2. Postavljanje kompatibilne Flutter verzije.
3. Instalacija ovisnosti.
4. Provjera formatiranja Dart koda.
5. Statička analiza.
6. Pokretanje unit i widget testova.

Prije implementacije:
- Provjeri strukturu projekta.
- Provjeri postojeće ovisnosti.
- Objasni zašto su odabrane CI akcije potrebne.

Nakon implementacije:
- Prikaži workflow konfiguraciju.
- Objasni pojedine korake.
- Provjeri konfiguraciju gdje je moguće.
- Jasno navedi ako workflow nije izvršen
  na GitHub Actions sustavu.

Nemoj konfigurirati automatsku objavu
na Google Play.
```


**13 · Dokumentiranje razvoja**

```text
dokumentiraj sada sve sto smo radili, napravi ovakvu strukturu docs/
└── ai-development/
    ├── 01-requirements.md
    ├── 02-architecture.md
    ├── 03-ui-development.md
    ├── 04-implementation.md
    ├── 05-debugging.md
    ├── 06-testing.md
    ├── 07-delivery.md
    ├── prompts/
    └── screenshots/
```
</details>