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
<summary>01–18 · Okruženje, zahtjevi i arhitektura</summary>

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

**07 · Dodavanje transakcije u SQLite**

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

**08 · Pregled svih transakcija**

```text
Implementiraj funkcionalnost pregleda svih transakcija
u postojećoj Flutter aplikaciji ExpenseTracker.

FUNKCIONALNI ZAHTJEVI:

1. Kreiraj ekran TransactionListScreen koji
   prikazuje sve spremljene transakcije.

2. Transakcije moraju biti sortirane prema datumu,
   od najnovije prema najstarijoj.

3. Svaka transakcija mora prikazivati:
   - Naziv ili opis transakcije.
   - Iznos u eurima.
   - Vrstu transakcije (prihod ili rashod).
   - Kategoriju.
   - Datum transakcije.

4. Prihodi moraju biti prikazani zelenom, a
   rashodi crvenom bojom, uz oznaku + ili -.

5. Ako nema transakcija, prikaži poruku:
   "Nema evidentiranih transakcija."

6. Korisnik mora moći otvoriti detalje
   pojedine transakcije pritiskom na nju.

7. Popis se mora automatski ažurirati nakon
   dodavanja, uređivanja ili brisanja transakcije.

8. Podaci se moraju dohvaćati iz postojeće
   SQLite baze putem Repository sloja.

TEHNIČKI ZAHTJEVI:

- Poštuj postojeću MVVM arhitekturu.
- Koristi ListView.builder za prikaz popisa.
- Poslovnu logiku smjesti u ViewModel.
- Nemoj izravno pristupati bazi iz widgeta.
- Koristi postojeći Transaction model.
- Nemoj dodavati nove pakete ako nisu potrebni.

KRITERIJI PRIHVAĆANJA:

- Sve spremljene transakcije su prikazane.
- Transakcije su ispravno sortirane.
- Prihodi i rashodi jasno se razlikuju.
- Prazno stanje ispravno se prikazuje.
- Promjene u bazi vidljive su na ekranu.
- Postojeće funkcionalnosti nastavljaju raditi.

Nakon implementacije pokreni flutter analyze
i relevantne testove te prikaži rezultate.
```


**09 · Uređivanje transakcija**

```text
Implementiraj funkcionalnost uređivanja postojećih
transakcija u ExpenseTracker aplikaciji.

FUNKCIONALNI ZAHTJEVI:

1. Korisnik mora moći odabrati postojeću
   transakciju iz popisa transakcija.

2. Odabirom opcije "Uredi" mora se otvoriti
   obrazac za uređivanje transakcije.

3. Obrazac mora biti unaprijed popunjen
   postojećim vrijednostima:
   - Vrsta transakcije.
   - Iznos.
   - Kategorija.
   - Datum.
   - Opis.

4. Korisnik mora moći promijeniti sve
   navedene podatke.

5. Implementiraj validaciju:
   - Iznos mora biti veći od nule.
   - Kategorija je obavezna.
   - Datum mora biti valjan.
   - Vrsta transakcije mora biti odabrana.

6. Pritiskom na "Spremi" izmjene se moraju
   zapisati u SQLite bazu.

7. Uređivanje mora ažurirati postojeći zapis,
   a ne stvarati novu transakciju.

8. Nakon spremanja korisnik se vraća
   na popis transakcija.

9. Popis i Dashboard moraju prikazivati
   ažurirane vrijednosti.

10. Ako korisnik odustane od uređivanja,
    postojeća transakcija mora ostati nepromijenjena.

TEHNIČKI ZAHTJEVI:

- Koristi postojeći Transaction model.
- Iskoristi postojeći obrazac za dodavanje
  transakcije ako je moguće.
- Implementiraj update operaciju u Repositoryju.
- Koristi postojeći ViewModel.
- Sačuvaj ID transakcije.
- Nemoj duplicirati poslovnu logiku.

KRITERIJI PRIHVAĆANJA:

- Obrazac prikazuje postojeće vrijednosti.
- Sve dopuštene vrijednosti moguće je urediti.
- Neispravan unos ne može se spremiti.
- SQLite zapis se ispravno ažurira.
- Ne nastaje duplicirana transakcija.
- Dashboard prikazuje novi saldo.
- Odustajanje ne mijenja podatke.

Nakon implementacije pokreni flutter analyze
i relevantne testove te prikaži rezultate.
```


**10 · Brisanje transakcija**

```text
Implementiraj funkcionalnost brisanja transakcija
u postojećoj ExpenseTracker aplikaciji.

FUNKCIONALNI ZAHTJEVI:

1. Svaka transakcija na popisu mora imati
   dostupnu opciju "Obriši".

2. Odabirom opcije mora se otvoriti
   dijaloški prozor za potvrdu brisanja.

3. Dijaloški prozor mora prikazivati:
   - Poruku "Želite li obrisati transakciju?"
   - Gumb "Odustani".
   - Gumb "Obriši".

4. Ako korisnik odabere "Odustani",
   transakcija ostaje nepromijenjena.

5. Ako korisnik potvrdi brisanje,
   transakcija se trajno briše iz SQLite baze.

6. Nakon brisanja popis se mora automatski
   ažurirati.

7. Dashboard mora ponovno izračunati
   ukupne prihode, rashode i saldo.

8. Ako brisanje ne uspije, prikaži razumljivu
   poruku o pogrešci i zadrži transakciju
   u prikazu dok se stanje ne uskladi s bazom.

9. Brisanje jedne transakcije ne smije utjecati
   na ostale transakcije.

TEHNIČKI ZAHTJEVI:

- Koristi ID transakcije za brisanje.
- Implementiraj delete metodu u Repositoryju.
- Koristi postojeći ViewModel.
- Za potvrdu koristi AlertDialog.
- Ne pristupaj SQLite bazi iz widgeta.

KRITERIJI PRIHVAĆANJA:

- Potvrda je obavezna prije brisanja.
- Odustajanje ne mijenja podatke.
- Potvrđeno brisanje uklanja ispravan zapis.
- Dashboard se automatski ažurira.
- Ostale transakcije ostaju nepromijenjene.
- Pogreške su odgovarajuće obrađene.

Nakon implementacije pokreni flutter analyze
i relevantne testove te prikaži rezultate.
```



**11 · Strategija i implementacija automatiziranih testova**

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

**12 · Izrada hrvatskog README-a**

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


**13 · GitHub Actions CI**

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


**14 · Dokumentiranje razvoja**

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




**15 · Financijska logika Dashboarda**

```text
Implementiraj potpunu logiku financijskog
Dashboarda u ExpenseTracker aplikaciji.

FUNKCIONALNI ZAHTJEVI:

1. Dashboard mora prikazivati:
   - Ukupne prihode.
   - Ukupne rashode.
   - Trenutačni saldo.
   - Posljednjih pet transakcija.

2. Ukupni prihodi predstavljaju zbroj
   svih transakcija tipa prihod.

3. Ukupni rashodi predstavljaju zbroj
   svih transakcija tipa rashod.

4. Saldo se izračunava formulom:
   saldo = ukupni prihodi - ukupni rashodi.

5. Svi iznosi prikazuju se u eurima
   s dvije decimalne znamenke.

6. Izračuni moraju koristiti prikaz novca
   koji izbjegava floating-point pogreške,
   primjerice cjelobrojne iznose u centima.

7. Dashboard se mora ažurirati nakon
   dodavanja, uređivanja ili brisanja.

8. Posljednjih pet transakcija prikazuje
   se prema datumu, od najnovije.

9. Ako ne postoje transakcije, svi ukupni
   iznosi moraju biti 0,00 €.

10. Negativan saldo mora biti jasno označen.

11. Podaci moraju biti ispravni i nakon
    ponovnog pokretanja aplikacije.

TEHNIČKI ZAHTJEVI:

- Poslovnu logiku smjesti u ViewModel ili
  odgovarajući testabilni sloj.
- Podatke dohvaćaj kroz Repository.
- Nemoj računati saldo u build metodi.
- Ne dupliciraj logiku izračuna na
  različitim ekranima.
- Koristi postojeću MVVM arhitekturu.

KRITERIJI PRIHVAĆANJA:

- Izračun prihoda je ispravan.
- Izračun rashoda je ispravan.
- Saldo je ispravno izračunat.
- Iznosi su pravilno formatirani.
- Dashboard se ažurira nakon svake izmjene.
- Podaci ostaju dostupni nakon restartanja.

Dodaj unit testove za izračune.

Nakon implementacije pokreni flutter analyze
i flutter test te prikaži rezultate.
```


**16 · Financijska statistika**

```text
Implementiraj ekran financijske statistike
u ExpenseTracker aplikaciji.

FUNKCIONALNI ZAHTJEVI:

1. Kreiraj StatisticsScreen.

2. Prikaži ukupne prihode i rashode
   za odabrano vremensko razdoblje.

3. Omogući odabir razdoblja:
   - Ovaj mjesec.
   - Prošli mjesec.
   - Ova godina.

4. Prikaži kružni ili prstenasti grafikon
   raspodjele rashoda po kategorijama.

5. Prikaži stupčasti grafikon mjesečnih
   prihoda i rashoda.

6. Svaka kategorija mora imati prepoznatljivu
   boju i oznaku.

7. Prikaži iznose i postotke potrošnje
   po kategorijama.

8. Ako u odabranom razdoblju nema rashoda,
   prikaži poruku:
   "Nema podataka za prikaz statistike."

9. Promjenom razdoblja grafikoni se moraju
   automatski ažurirati.

10. Statistika mora koristiti stvarne
    transakcije iz SQLite baze.

TEHNIČKI ZAHTJEVI:

- Koristi postojeću MVVM arhitekturu.
- Izračune i grupiranje podataka izdvoji
  iz korisničkog sučelja.
- Prije dodavanja paketa za grafikone provjeri
  postojeće ovisnosti projekta.
- Ako je novi paket potreban, objasni izbor
  i provjeri njegovu kompatibilnost.
- Osiguraj responzivan prikaz grafikona.
- Nemoj koristiti fiksne testne podatke.

KRITERIJI PRIHVAĆANJA:

- Grafikoni prikazuju stvarne podatke.
- Postotci po kategorijama točno su izračunati.
- Mjesečni prihodi i rashodi su ispravni.
- Promjena razdoblja ažurira statistiku.
- Prazno stanje ispravno se prikazuje.
- Grafikoni se pravilno prikazuju na emulatoru.

Dodaj unit testove za statističke izračune.

Nakon implementacije pokreni flutter analyze
i relevantne testove te prikaži rezultate.
```


**17 · Lokalna SQLite pohrana**

```text
Provjeri i dovrši lokalnu pohranu podataka
u ExpenseTracker aplikaciji.

FUNKCIONALNI ZAHTJEVI:

1. Sve transakcije moraju biti spremljene
   u lokalnu SQLite bazu.

2. Svaka transakcija mora imati jedinstveni ID.

3. Moraju biti podržane CRUD operacije:
   - Dodavanje.
   - Dohvaćanje.
   - Ažuriranje.
   - Brisanje.

4. Podaci moraju ostati spremljeni nakon
   zatvaranja i ponovnog pokretanja aplikacije.

5. Podaci se ne smiju duplicirati prilikom
   učitavanja aplikacije.

6. Početno stanje baze mora biti ispravno
   i kada ne postoje transakcije.

7. Pogreške pristupa bazi moraju biti obrađene.

8. Baza mora podržavati spremanje svih
   atributa postojećeg Transaction modela.

9. Financijski iznosi moraju biti pohranjeni
   u prikazu koji čuva točnost izračuna.

10. Postojeći podaci ne smiju se izgubiti
    prilikom uobičajenog ažuriranja aplikacije.

TEHNIČKI ZAHTJEVI:

- Koristi postojeći DatabaseService.
- Koristi Repository za pristup podacima.
- Ne otvaraj bazu izravno iz Flutter widgeta.
- Provjeri postojeću shemu prije izmjena.
- Ako mijenjaš shemu, osiguraj migraciju.
- Nemoj brisati bazu radi inicijalizacije.
- Nemoj duplicirati postojeći SQLite sloj.

KRITERIJI PRIHVAĆANJA:

- Sve CRUD operacije uspješno rade.
- Podaci se čuvaju nakon restartanja.
- Ne pojavljuju se duplicirani zapisi.
- Prazna baza radi bez pogrešaka.
- Pogreške su obrađene.
- Postojeći zapisi ostaju sačuvani.

Dodaj testove Repository sloja.

Nakon implementacije pokreni flutter analyze
i relevantne testove te prikaži rezultate.
```


**18 · Navigacija između glavnih ekrana**

```text
Implementiraj potpunu navigaciju između
glavnih ekrana ExpenseTracker aplikacije.

FUNKCIONALNI ZAHTJEVI:

1. Aplikacija mora sadržavati navigaciju
   između sljedećih ekrana:
   - Dashboard.
   - Transakcije.
   - Statistika.

2. Omogući dodavanje nove transakcije
   putem jasno vidljivog gumba.

3. Klikom na postojeću transakciju mora
   biti moguće otvoriti njezine detalje
   i pristupiti uređivanju.

4. Nakon spremanja transakcije korisnik
   se mora vratiti na odgovarajući ekran.

5. Odustajanje od obrasca ne smije
   promijeniti podatke.

6. Android Back gumb mora se ispravno ponašati.

7. Prilikom promjene glavnog ekrana
   odabrana navigacijska stavka mora
   biti vizualno označena.

8. Navigacija ne smije duplicirati ekrane
   na navigacijskom stogu bez potrebe.

9. Nakon povratka s obrasca prikazani
   financijski podaci moraju biti ažurni.

TEHNIČKI ZAHTJEVI:

- Koristi postojeću navigacijsku strukturu
  ili službene Flutter navigacijske API-je.
- Nemoj uvoditi dodatnu navigacijsku
  biblioteku bez potrebe.
- Poštuj postojeću arhitekturu projekta.
- Koristi Material 3 komponente.

KRITERIJI PRIHVAĆANJA:

- Svi ekrani su dostupni.
- Navigacija radi u oba smjera.
- Back gumb radi očekivano.
- Spremanje vraća korisnika na ispravan ekran.
- Podaci se ažuriraju nakon povratka.
- Navigacija ne uzrokuje pogreške.

Nakon implementacije pokreni flutter analyze
i relevantne testove te prikaži rezultate.
```
</details>
