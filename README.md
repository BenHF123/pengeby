# Pengeby
Hele pengeby spillet. Alt burde fungere fint og køre udenom Danske Banks servere.

**Spil det her**
https://futtiiz.github.io/pengeby/

## Start med ét klik i VS Code

Åbn projektmappen i VS Code, og start **Launch Integrated Browser against localhost** fra Run and Debug (F5). VS Code starter den lokale server og åbner spillet på `http://localhost:8080`. Stop serveren fra terminalens **Terminate Task**-handling.

Serveren bruger kun Windows PowerShell og .NET, som følger med Windows; den lytter kun på din egen computer og installerer ingen dependencies.

## Genvej på skrivebordet

Kør `powershell.exe -ExecutionPolicy Bypass -File .\create-desktop-shortcut.ps1` én gang for at oprette ikonet **Pengeby** på skrivebordet. Dobbeltklik på ikonet for at starte serveren og åbne spillet. Luk PowerShell-vinduet, når du vil stoppe serveren.

## Gem data

Vælg **Gem på denne enhed** på spillets startside for at gemme profilen og fremskridtene i browserens lokale lager. Data bliver på den aktuelle browser/enhed; de bliver ikke synkroniseret eller gemt på en server. Vælg **Spil uden at gemme** for at spille uden at gemme profilen.

Alle spillets indholdsfiler leveres lokalt. Der kræves ingen backend eller tredjeparts-login.

Spileksporten indeholder kun vinterbaggrunden og hus 25 til Familiespillet. De manglende sæson- og husvarianter bruger derfor disse eksisterende billeder i stedet for at vise sorte, manglende teksturer.
