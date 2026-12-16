# Car Washiess – web

Jednostránkový web Car Washiess (ruční mytí a detailing u zákazníka) se vstupním ticketem, videem mytí v úvodu a administrací (Decap CMS). Postaveno podle postupu DFK Studia (starter `dfkartkitchen/dfkstudio`).

> **Adresa webu:** `https://carwashiess.eu` (DNS u Wedosu: A `@` → `75.2.60.5`, CNAME `www` → `carwashiess-pkn6.netlify.app.`; projekt Netlify `carwashiess-pkn6` na účtu klienta). Adresa je na **čtyřech místech**: `SITE_URL` v `build.js`, `SITE_URL` v `src/render.js` (stránka Ochrana údajů), `<link rel="canonical">` v `src/template.html` a `site_url` + `display_url` v `admin/config.yml`. Staré adresy `*.netlify.app` přesměrovává `netlify.toml` (301) na doménu.

## Jak to funguje

- Stránka se skládá z **bloků** v `content/page.json`: úvod s videem mytí, služby s videem, rezervace, srovnání, měsíční členství, výhody, O nás, poptávka. Navíc jde v administraci přidat text s obrázkem, galerii a reference.
- Kontakty, patička, SEO, tlačítko v horní liště a vstupní ticket jsou v `content/site.json`.
- `node build.js` z nich a ze šablony `src/template.html` sestaví hotový web do `dist/`. Vykreslení bloků je v `src/render.js` a používá ho i živý náhled v administraci.
- Netlify spouští sestavení automaticky po každé změně v GitHubu, tedy i po publikování v administraci.
- Administrace běží na `/admin/`. Uložení vytvoří koncept, publikování ho zapíše do GitHubu (editorial workflow).

```
content/           obsah webu (upravuje administrace)
src/template.html  vzhled (HTML + CSS + JS): ticket, video úvodu, služby, členství, rezervace, formulář
src/render.js      vykreslení bloků (sestavení i živý náhled), časování kapitol CHAPTER_TIMES
admin/             administrace (Decap CMS): config.yml = pole formulářů,
                   admin.js + admin.css = levá lišta a živý náhled, historie.html = návod na vrácení změn
img/               obrázky, img/uploads/ = nahrané přes administraci
video/hero-6/      video úvodu (počítač, mobil); img/hero-fallback/ záložní snímky
video/sluzby/      video na pozadí sekce Služby (počítač a mobil)
fonts/             písmo Archivo (self-hosted), volitelná písma pro administraci
tools/             hero-video.sh – video úvodu z původního videa
build.js           sestavení webu a kontrola před nasazením
netlify.toml       nastavení sestavení pro Netlify (Node 20, publish dist)
_headers           roční cache pro /video/*, /img/*, /fonts/files/*
```

## Vzhled

- Barvy: černá `#000`, zlatá `#C9A46A` a světlá zlatá `#ECD6A8` (`--gold`, `--gold-l` v `src/template.html`), světlé sekce `#EEF3F2`.
- Písmo: Archivo (variabilní, osa šířky `font-stretch` 62–125 %), soubory ve `fonts/files/`, deklarace ve `fonts/site.css`.
- Žádné cizí domény na veřejném webu (písma, obrázky i videa jsou na vlastní doméně). Výjimkou je jen administrace.

## Administrace

- Přihlášení: Netlify Identity + Git Gateway, registrace jen na pozvánku.
- Vlevo lišta s bloky stránky (vždy jeden blok), uprostřed formulář, vpravo **živý náhled** skutečného webu (Počítač / Mobil). Ukazuje i neuložené změny.
- U každého textu jde nastavit barvu, písmo, velikost a tučně / kurzívu / podtržení. Co nevyplníte, zůstane podle designu.
- **Ceny členství** se mění v bloku *Měsíční členství (ceník)* → Tarify. Souhrn v poptávce i skryté pole formuláře se z nich vyplní samy.
- **Koncepty a schvalování:** Uložit → koncept. V záložce Schvalování: Koncept → Ke kontrole → Připraveno → Publikovat. Na Netlify se ke každému konceptu sestaví zkušební verze.
- **Kontrola před nasazením:** na produkci se sestavení zastaví, když v textech zůstanou `[hranaté závorky]` nebo chybí soubor obrázku či videa. Web pak zůstane v poslední funkční verzi. Lokálně `node build.js` jen upozorní, `node build.js --strict` se chová jako produkce.
- **Historie:** odkazy v liště vedou na seznam verzí v GitHubu a na návod `admin/historie.html`.
- Před úpravou v administraci obnovte stránku (Ctrl+F5) a zkontrolujte záložku Schvalování, ať starý koncept nepřepíše novější změny.

## Lokální spuštění

```
node build.js && python3 -m http.server 8080 -d dist
```

Web je na http://localhost:8080, administrace na http://localhost:8080/admin/. Pro lokální test administrace přidejte `local_backend: true` jen do `dist/admin/config.yml` (ne do zdroje) a spusťte `MODE=git npx decap-server`.

## Video úvodu

Úvod je video mytí, které se **při prvním posunu dolů nebo ťuknutí na ikonu se šipkou přehraje celé samo** (asi 6 s). Stránka je mezitím zamčená, vpravo dole je tlačítko Přeskočit; po skončení se objeví závěr a stránka se scrolluje normálně.

- `video/hero-6/uvod-1920.mp4` (počítač) a `video/hero-7/uvod-mobil-900.mp4` (mobil, výřez `crop=1480:1080:220:0`, 900 px, CRF 28, 1,4 MB; předchozí těžší verze `hero-6/uvod-mobil-1080.mp4` zůstává v repozitáři pro případný návrat), H.264 bez zvuku, 30 snímků/s, 6 s (181 snímků, 2,5× rychleji než původní video). Kódování H.264 Main (level 4.0 / 3.1, klíčový snímek každých 15 snímků) kvůli starším telefonům a tabletům. Když se video na zařízení nespustí, nenačte nebo 2,5 s nepohne, přehraje se místo něj animace ze 4 snímků `img/hero-fallback/pc-1..4.webp` a `mobil-1..4.webp` (stejné časování kapitol); při výměně videa je vyrobit znovu z nového videa. Po dodání původního videa je nahradit skriptem níže (stejné zrychlení, `SPEED=2.5`).
- Kapitoly mají stejně dlouhá okna (každá asi 1,3 s): `CHAPTER_TIMES = [[0.022,0.244],[0.322,0.544],[0.611,0.833]]` v `src/render.js` (podíl délky videa). Závěr se objevuje v posledních 6 % (`FINALE_AT` v `src/template.html`).
- Bez přehrávání (rovnou závěr): omezený pohyb v systému, otevření stránky níž nebo s kotvou (např. /#kontakt), náhled v administraci.
- Když prohlížeč automatické přehrání odmítne (úsporný režim iPhonu), zkusí se znovu při ťuknutí.

Výměna videa (původní video, ideálně 1920 × 1080 nebo víc):

```
sh tools/hero-video.sh puvodni-video.mp4 video/hero-7
```

Pak v administraci v bloku **Úvod** nastavte obě videa na nové soubory. **Vždy novou složku a nová jména souborů**, prohlížeče si videa a obrázky ukládají na rok.

## Nasazení

Postup (GitHub, Netlify, Identity, formulář, doména) je ve skillu DFK Studia, fáze 7–9. Netlify počítá kredity za každé nasazení: víc změn dávejte do jednoho commitu.
