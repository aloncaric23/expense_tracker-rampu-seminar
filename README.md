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

## Instalacija

1. Instaliraj Flutter SDK i dodaj njegov direktorij `bin` u `PATH`. Za ponavljanje provjerenog okruženja koristi Flutter 3.50.1 stable. [Instalacija Fluttera](https://docs.flutter.dev/install)
2. Pripremi Android SDK u Android Studiju. U terminalu provjeri Android alatni lanac i po potrebi prihvati licence. [Postavljanje Android razvojnog okruženja](https://docs.flutter.dev/platform-integration/android/setup)

   ```sh
   flutter doctor --android-licenses
   flutter doctor -v
   ```

3. Kloniraj repozitorij i iz korijenskog direktorija projekta dohvati ovisnosti.

   ```sh
   git clone https://github.com/aloncaric23/expense_tracker-rampu-seminar.git expense_tracker
   cd expense_tracker
   flutter pub get
   ```

## Pokretanje na Androidu

Pokreni Android emulator ili priključi uređaj s uključenim USB otklanjanjem pogrešaka. Prva naredba prikazuje uređaje dostupne Flutteru. U drugoj zamijeni `DEVICE_ID` identifikatorom Android uređaja ili emulatora. [Referenca Flutter naredbi](https://docs.flutter.dev/reference/flutter-cli)

```sh
flutter devices
flutter run -d DEVICE_ID
```

## Testiranje

Iz korijenskog direktorija pokreni statičku analizu i testove. [Pregled Flutter testiranja](https://docs.flutter.dev/testing/overview) · [Testiranje MVVM slojeva](https://docs.flutter.dev/app-architecture/case-study/testing)

```sh
flutter analyze
flutter test
```

Jedinični testovi provjeravaju modele, pretvorbu eura u cente, pravila validacije i ponašanje ViewModela. Widget testovi pokrivaju pregled, unos transakcije i oporavak obrasca nakon simuliranih pogrešaka. Koriste sintetičke podatke i repozitorije u memoriji. Integracijska provjera trajnosti podataka kroz stvarni Android SQLite dodatak nije potvrđena.

## Generiranje APK datoteke

Za razvojnu izgradnju iz korijenskog direktorija pokreni sljedeću naredbu.

```sh
flutter build apk --debug
```

Izlazna datoteka je `build/app/outputs/flutter-apk/app-debug.apk`. Za izgradnju u release načinu koristi sljedeću naredbu.

```sh
flutter build apk --release
```

Očekivana izlazna datoteka je `build/app/outputs/flutter-apk/app-release.apk`. Izrada debug APK-a je potvrđena. Release izgradnja nije potvrđena. Trenutačna [Gradle konfiguracija](android/app/build.gradle.kts) za release koristi razvojni ključ. Za distribuciju postavi odgovarajuće potpisivanje. [Flutter vodič za Android APK i potpisivanje](https://docs.flutter.dev/deployment/android)

## Primjena AI alata

- **Codex** korišten je za analizu zahtjeva, razradu MVVM arhitekture, razvoj zaslona i lokalne pohrane te dodavanje testova i dokumentacije.
- **Flutter Agent Skills** korišteni su za MVVM arhitekturu, prilagodljiv raspored, statičku analizu te izradu jediničnih i widget testova.
- **Dart & Flutter MCP Server** korišten je za statičku analizu projekta i provjeru povezanosti s Dart Tooling Daemonom. Uspješan hot restart preko MCP-a nije potvrđen.

Potvrđena uporaba AI alata odnosi se na razvojni proces. Uporaba drugih AI integracija nije potvrđena.
