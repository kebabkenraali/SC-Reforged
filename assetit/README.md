# Alkuperäiset peliresurssit — paikalliset, ei jaeta

Tämä kansio on tarkoitettu alkuperäisestä Strike Commander -asennuksesta
puretuille resursseille, formaattien tutkimiseen ja paikalliseen testaukseen.
Tiedostoja voi käyttää silloin, kun testissä ei tarvitse lukea alkuperäistä
CD-kuvaa (`SC.dat`).

**Älä koskaan lisää kansion pelidataa GitHubiin, commitoi, julkaise, paketoi tai
jakele sitä.** `.gitignore` sallii versionhallintaan vain tämän README-tiedoston.
Purkutulokset ja inventaariot luodaan tämän kansion alle ja pysyvät paikallisina.

Luo purku omasta GOG-asennuksesta:

```powershell
python tools\asset_audit.py extract --source "C:\Gog games\Strike Commander" --output assetit
```

Työkalu ei kopioi `SC.dat`-levykuvaa sellaisenaan: se purkaa sen ISO-tiedostot,
TRE-sisällöt ja tunnistetut PAK-alkiot. Lähdeasennusta ei muuteta. Kattavuus,
tiedostokohtainen manifesti ja reverse engineering -havainnot löytyvät
`docs/ASSET_AUDIT.md`:stä; generoitu paikallinen aineisto on kansiossa
`assetit/extracted/`.