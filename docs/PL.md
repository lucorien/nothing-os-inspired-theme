# Nothing OS Inspired Theme 0.7.0

[English](../README.md) · KDE Plasma 6 · Bazzite

![Wizualizacja pulpitu Lucent](lucent-desktop.webp)

*Wizualizacja pokazuje oba menu jednocześnie dla porównania. Plasma może zamknąć jedno po otwarciu drugiego.*

## Nothing Settings i Nothing Monitor

Polecenie `bash install.sh --settings frameless` wyłącza ramki KWin i obrys Breeze na całym pulpicie. Pasek tytułu i jego przyciski pozostają bez zmian. Przywracanie wykonasz przez `bash install.sh --settings restore-borders`. Aplikacje z własnymi dekoracjami mogą nadal rysować krawędzie.

`bash install.sh --check` pokazuje zależności. `bash install.sh --settings` otwiera menu KDialog. Bez KDialog wpisz np. `bash install.sh --settings panel 48`. Dostępne opcje to panel i popup (0–75% przezroczystości), dolphin (0–65% z Kvantum Qt 6) oraz blur (1–15, globalnie w KWin). Każda zmiana uruchamia instalację szkła. Po zmianach zaloguj się ponownie.

`bash install.sh --settings undo` przywraca poprzedni profil wyglądu, a `bash install.sh --settings reset` ustawienia domyślne. Kolor akcentu KDE zmienia się osobno. Własne style pozostają na liście stylów Plasmy. Przy wymianie komponentów instalator zapisuje też kopie konfiguracji do ręcznego odzyskania w katalogu kopii zapasowej.

Dodaj **Nothing Monitor** z listy widżetów. Temperatura i VRAM dotyczą GPU 0. Dostępność pomiarów zależy od sterownika i identyfikatorów czujników.

## Układ z wizualizacji

W katalogu repozytorium wykonaj bez sudo

```bash
git pull --ff-only && bash install.sh
```

Wyloguj się i zaloguj. Jeśli nadal używasz Kickoff, kliknij jego ikonę prawym przyciskiem i wybierz **Pokaż zamienniki → Nothing Start**.

**Domyślna kolejność** · Start → aplikacje → dodatkowe widżety → odstęp → Nothing Controls → zasobnik → zegar.

Polecenie `bash install.sh` ustawia panel, ikony i szkło, zachowując obecną tapetę. Skrypt wykorzystuje istniejące widżety i sprawdza ich kolejność. Nie zmienia kolejności przypiętych aplikacji ani ikon wewnątrz zasobnika.

Opcja `--preview` uruchamia `--fix` i `--glass`, ustawia odtworzoną tapetę [Midnight 3440 × 1440](Midnight.jpg) i dodaje Nothing Controls przed zasobnikiem, jeśli widżetu brakuje. Jeden dolny panel zostaje wycentrowany, pływający i przezroczysty, z wysokością 52 pikseli logicznych i szerokością 79% ekranu. Przy kilku dolnych panelach ustaw wybrany panel ręcznie. Instalator zachowuje aplikacje i ulubione. Nie tworzy kopii geometrii panelu ani tapety. Aby ich nie zmieniać, użyj samego `--glass`.

![Widżety wyrenderowane z kodu QML](widgets.webp)

*Podgląd z przykładowymi danymi bez rozmycia KWin. Widok zależy od aplikacji, skali i usług systemowych.*

## Aktualizacja do 0.7.0

Po `bash install.sh --glass` wyloguj się i zaloguj. W trybie edycji przeciągnij **Nothing Controls** z listy widżetów na pasek obok zasobnika i kliknij ikonę. Na pulpicie ten sam widżet zachowuje zegar i minutnik.

Przełączniki Wi-Fi i Bluetooth zmieniają stan urządzeń. Siatka otwiera ustawienia sieci, a ikona suwaków ustawienia Bluetooth. Panel obsługuje też tryb Nie przeszkadzać, dźwięk, pierwszy ekran wykryty przez PowerDevil, odtwarzacze MPRIS oraz potwierdzenie wyłączenia komputera. Brakujące moduły Plazmy mogą ograniczyć dostępne funkcje. Aktywna karta Startu jest biała niezależnie od akcentu systemu.

Menu ulubionych w Nothing Start i menu sesji mają wspólne podświetlenie. Menu Kvantum mają 24% przezroczystości. Po uruchomieniu `bash install.sh --glass` wyloguj się i zaloguj. Menu pulpitu obsługiwane przez inny mechanizm mogą zachować poprzedni wygląd.

Opcja `--glass` ogranicza siłę rozmycia KWin na całym pulpicie do 8 i zachowuje niższe wartości. Opcja `--no-glass` przywraca poprzednie ustawienia, jeśli ich nie zmieniono. Dolphin w pierwszej kolejności odczytuje akcent KDE, a następnie kolor zaznaczenia. Po zmianie akcentu uruchom ponownie `--glass` i zamknij wszystkie okna Dolphina.

Uruchom `bash install.sh --glass` w sesji Plazmy, a następnie wyloguj się i zaloguj. Tapeta i układ panelu zostaną zachowane. W trybie edycji pulpitu wybierz **Dodaj widżety → Nothing Controls**. Nowy widżet działa niezależnie od Nothing Dot Clock.

Zegar pokazuje lokalny czas i datę. Wybierz 5, 15, 25 lub 45 minut i kliknij Start. Koniec odliczania sygnalizuje czerwony pierścień bez dźwięku. Restart Plazmy resetuje minutnik. Cztery przyciski otwierają ustawienia sieci, Bluetooth, dźwięku i ekranu. Czcionka Geist jest instalowana dla bieżącego użytkownika bez zmiany domyślnej czcionki systemowej.

## Tapety

| Signal | Signal White |
|:---:|:---:|
| ![Signal](Signal.jpg) | ![SignalWhite](SignalWhite.jpg) |
| [3840 × 2160](../share/wallpapers/NothingSignal/contents/images/3840x2160.jpg?raw=true) | [3840 × 2160](../share/wallpapers/NothingSignalWhite/contents/images/3840x2160.jpg?raw=true) |
| [3440 × 1440](../share/wallpapers/NothingSignal/contents/images/3440x1440.jpg?raw=true) | [3440 × 1440](../share/wallpapers/NothingSignalWhite/contents/images/3440x1440.jpg?raw=true) |

| Orbit | Orbit White |
|:---:|:---:|
| ![Orbit](Orbit.jpg) | ![OrbitWhite](OrbitWhite.jpg) |
| [3840 × 2160](../share/wallpapers/NothingOrbit/contents/images/3840x2160.jpg?raw=true) | [3840 × 2160](../share/wallpapers/NothingOrbitWhite/contents/images/3840x2160.jpg?raw=true) |
| [3440 × 1440](../share/wallpapers/NothingOrbit/contents/images/3440x1440.png?raw=true) | [3440 × 1440](../share/wallpapers/NothingOrbitWhite/contents/images/3440x1440.jpg?raw=true) |

## Ikony gier

Uruchom `bash install.sh --fix` z zainstalowanym w systemie ImageMagick. Motyw korzysta z lokalnych ikon Steam, Silver Palace i obsługiwanych skrótów z kategorii Game. Tworzy kopie w skali szarości na półprzezroczystym kole. Po instalacji nowych gier powtórz polecenie. Brak pliku lub brak obsługi formatu pozostawia oryginalną ikonę. Uruchomiona gra może narzucić własną ikonę.

## Kolor tła ikon w Nothing Start

Kliknij prawym przyciskiem Nothing Start → ustawienia widżetu → **Wygląd** → **Dopasuj tła ikon do akcentu KDE**. Kliknij Zastosuj. W ustawieniach kolorów KDE wybierz akcent z bieżącej tapety, aby tła zmieniały się razem z nią. Ręcznie ustawiony akcent daje stały odcień.

Opcja jest domyślnie włączona dla nowych widżetów. Dotyczy Ulubionych, wszystkich aplikacji i wyników wyszukiwania. Nie zmienia paska ani plików ikon. Aplikacje spoza zestawu zachowują własne symbole.

## Ekran logowania

Usunięto animację Signal. Opcje `--glass`, `--preview` i warianty `--apply` wyłączają ekran powitalny Plasmy po zalogowaniu. Nie zmieniają animacji rozruchowej Plymouth.

Uruchom osobno `bash install.sh --login`. W ustawieniach ekranu logowania wybierz wskazany plik i zatwierdź zmianę. Przy zainstalowanym ImageMagick środek tapety Signal będzie rozmyty. Bez niego skrypt wskaże oryginał. System zarządza polem hasła i może wymagać autoryzacji. Ten sam obraz można wybrać w ustawieniach blokady ekranu.

## Lucent

W ustawieniach systemowych w sekcji Kolory wybierz akcent z tapety lub własny kolor. Start i wskaźniki zadań korzystają z wyróżnienia KDE. Pakiety Signal i Orbit sugerują czerwień, a wersje White srebro. W trybie edycji panelu włącz pływanie i przezroczystość. Instalator zachowuje układ panelu.

Po zmianie akcentu odśwież profil Kvantum poleceniem `bash install.sh --glass` i uruchom ponownie Dolphina. Wygląd kart i panelu Miejsca może się różnić od wizualizacji.

## Domyślne rozmycie

`--glass`, `--apply` i `--apply-16x9` włączają efekt Rozmycie w KWin. Jeśli w systemie jest Kvantum dla Qt 6, instalator wybiera **Kvantum Dark dla zgodnych aplikacji Qt** i przypisuje NothingLucent054- z kodem koloru do Dolphina oraz plasmashell, jeśli powłoka nie ma własnego przypisania. Profil generuje własne elementy SVG i ustawia redukcję krycia na 36%. Aby wrócić do zapisanego profilu 0.5.4, wykonaj `bash install.sh --previous-glass` i uruchom ponownie Dolphina. Widoki QML mogą pozostać nieprzezroczyste.

Bez tych zależności działa rozmycie Plazmy i przezroczystość całych okien Dolphina i Ustawień. Opcja `--frost` wymaga Kvantum dla Qt 6. Samo kopiowanie plików bez parametrów nie aktywuje efektów. Po zmianach wyloguj się i zaloguj ponownie.

`--no-glass` wyłącza skrypt przezroczystości i przywraca poprzednie ustawienia rozmycia, stylu oraz przypisań, o ile nie zostały później zmienione. Profil pozostaje w ~/.config/Kvantum/NothingLucent054- z kodem koloru.

## Aktualizacja z 0.3.0

Otwórz folder **Nothing-KDE-0.7.0** z nowego archiwum. W Konsoli wykonaj bez sudo

```bash
bash install.sh --install
```

Wyloguj się i zaloguj ponownie. Jeśli masz już włączony **Nothing Start**, nie musisz ponownie wybierać widżetu. Ustawienia przezroczystości, panelu i tapety pozostają bez zmian.

![Menu opcji sesji w Nothing Start](session.png)

## Aktualizacja z 0.2.3

1. Wypakuj archiwum do nowego folderu **Nothing-KDE-0.7.0**. W Dolphinie otwórz folder, w którym widzisz plik `install.sh` tej wersji.
2. Otwórz tam Konsolę i uruchom bez sudo

   ```bash
   bash install.sh --glass
   ```

3. Wyloguj się z KDE i zaloguj ponownie.
4. Kliknij prawym przyciskiem Start. Wybierz **Pokaż zamienniki** lub **Pokaż alternatywy** i wskaż **Nothing Start**. W wersji angielskiej ta funkcja nazywa się **Show Alternatives**. Możesz też najpierw użyć trybu edycji i dodać widżet Nothing Start obok poprzedniego, by go sprawdzić.
5. W ustawieniach efektów pulpitu włącz **Rozmycie**, jeśli jest wyłączone. W ustawieniach stylu Plazmy powinien być wybrany **Nothing Inspired**.

Polecenie `--glass` zachowuje tapetę, wybrany zestaw ikon, skróty i układ panelu. Nowe menu wybierasz ręcznie. Bez kroku 4 pozostanie standardowe menu KDE z dotychczasowymi kategoriami.

## Nowy Start

Na górze widzisz nazwę konta i wyszukiwarkę. Poniżej są tylko **Ulubione** oraz **Wszystkie aplikacje**. Wpisywanie tekstu przeszukuje zainstalowane aplikacje także z widoku Ulubione. Wyszukiwarka obsługuje zapytania bez polskich znaków. Enter otwiera wynik, strzałki przenoszą zaznaczenie, a Esc czyści pole lub zamyka menu.

Kliknij aplikację prawym przyciskiem, aby dodać ją do ulubionych lub ją odpiąć. Dostępny jest też skrót Shift+F10. Lista pochodzi z modelu ulubionych Plazmy. Kolejność może się zmienić po przełączeniu widżetu. Jeśli lista jest pusta, wybierz Wszystkie aplikacje i dodaj skróty prawym przyciskiem.

Na dole są **Uśpij**, **Uruchom ponownie** i **Wyłącz**, o ile bieżąca sesja obsługuje te funkcje. Strzałka obok przycisku Wyłącz otwiera menu **Zablokuj**, **Wyloguj** i **Przełącz użytkownika**. Esc zamyka menu. Niedostępne akcje są wyszarzone. Wylogowanie, restart i wyłączenie wywołują potwierdzenie KDE. Menu używa wewnętrznych modułów Kicker i Sessions. Jeśli Twoja wersja Plazmy nie wczyta widżetu, wybierz poprzedni program uruchamiający w tym samym menu zamienników.

## Przezroczystość

| Element | Przezroczystość |
| --- | ---: |
| Panel | 42% |
| Tła okrągłych ikon | 48% |
| Tło menu i okien podręcznych Plazmy | 45% |
| Tła widżetów Plazmy | 44% |
| Tła podpowiedzi | 34% |
| Dolphin i Ustawienia systemowe (bez Kvantum) | 22% całego okna |

W trybie zastępczym KWin zmienia krycie całego okna Dolphina i Ustawień systemowych, łącznie z ikonami oraz tekstem. Skrypt nie wymusza rozmycia w obu programach. Nie zmienia wyglądu innych aplikacji ani gier. Na czarnej tapecie efekt jest subtelny. Aby go ocenić, przesuń okno nad jasny fragment tapety.

Żeby wyłączyć przezroczystość obu programów i zachować wygląd Startu oraz panelu, wykonaj

```bash
bash install.sh --no-glass
```

Możesz również odznaczyć **Nothing Glass** w **Ustawienia systemowe → Zarządzanie oknami → Skrypty KWin**. Otwórz okna ponownie lub wyloguj się i zaloguj.

## Inne opcje

| Polecenie | Działanie |
| --- | --- |
| `bash install.sh` | Ustawia panel, ikony i szkło bez zmiany tapety. |
| `bash install.sh --install` | Dodaje lub aktualizuje tylko pliki. |
| `bash install.sh --dry-run` | Sprawdza konflikty i wyświetla dziewięć ścieżek. |
| `bash install.sh --apply` | Włącza motyw globalny, tapetę 3440 × 1440, przezroczystość okien i naprawę skrótów. |
| `bash install.sh --apply-16x9` | Włącza te same funkcje z tapetą 2560 × 1440. |
| `bash install.sh --fix` | Włącza styl Plazmy, zestaw Nothing Mono i naprawę rozpoznanych skrótów. Zachowuje tapetę. |
| `bash install.sh --start-classic` | Ustawia ikonę z czterema polami. |
| `bash install.sh --start-dots` | Ustawia ikonę z dziewięcioma kropkami. |
| `bash install.sh --restore-icons` | Cofa zapisane podmiany ikon i skrótów. |

Opcje `--apply` i `--apply-16x9` mogą zmienić tapetę na wszystkich monitorach. W każdym wariancie uproszczone menu wybierz w zamiennikach. Zegar **Nothing Dot Clock** dodasz z listy widżetów. Kliknięcie przełącza go na kalendarz na 15 sekund. Kolory **Nothing Red** i **Nothing Ice** są dostępne w ustawieniach systemowych.

## Kopie i powrót do poprzedniego wyglądu

Instalator rozpoznaje niezmienione wydania 0.2.0–0.2.3 do 0.6.1 oraz wcześniejszą poprawkę sieci. Zamieniane elementy trafiają domyślnie do `~/.local/state/nothing-inspired/before-0.7.0.*`. Jeśli skrypt zgłosi różnice w plikach, nie kasuj własnych modyfikacji. Sprawdź najpierw, czy uruchamiasz skrypt z nowego folderu.

Opcje naprawy ikon mogą utworzyć lokalną kopię systemowego skrótu lub skrótu Flatpaka. Kopie mogą przesłaniać nowsze wersje skrótów aplikacji. Aby je odświeżyć, uruchom kolejno `--restore-icons` i `--fix`. Dane potrzebne do wycofania podmian znajdują się w `~/.local/state/nothing-inspired/icons/`, o ile nie zmieniono katalogu XDG.

Przed usunięciem motywu przywróć poprzedni Start w zamiennikach, usuń z pulpitu widżety Nothing Start i Nothing Dot Clock, wybierz inny motyw i tapety pulpitu oraz blokady. Wykonaj `bash install.sh --uninstall` z folderu zainstalowanej wersji. Skrypt przeniesie zgodne pliki do katalogu odzyskiwania. Ręcznie ustawione preferencje wyglądu trzeba przywrócić osobno.
