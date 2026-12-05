
$ip = Read-Host "Zadej IP adresu reproduktoru Bose"

$stations = @(
    @{id=1; name="Frekvence 1"; uuid="927edba2-7db7-40f2-96bd-8a9316de90f4"}
    @{id=2; name="Evropa 2"; uuid="7cf86499-d207-4522-bb8a-0b5a25f8bb73"}
    @{id=3; name="Radio Blanik"; uuid="5f7c90af-32b5-4c04-8af9-d07642a73250"}
    @{id=4; name="Radiozurnal"; uuid="960c2e1f-0601-11e8-ae97-52543be04c81"}
    @{id=5; name="Hitradio Cerna Hora"; uuid="ea3b7622-08e8-445e-8728-15043d4fdf6a"}
    @{id=6; name="CRo Hradec Kralove"; uuid="322ebb74-fa9f-4786-b7db-44fcb9d8c753"}
)

try {
    $info = Invoke-RestMethod -Uri "http://${ip}:8090/info" -TimeoutSec 5 -ErrorAction Stop
    Write-Host "Reproduktor: $($info.info.name)"
    $confirm = Read-Host "Prepsat vsech 6 predvoleb? (ANO/NE)"
    if ($confirm -ne "ANO") { return }

    foreach ($s in $stations) {
        $body = "<preset id=`"$($s.id)`"><ContentItem source=`"RADIO_BROWSER`" type=`"stationurl`" location=`"/stations/byuuid/$($s.uuid)`" sourceAccount=`"`" isPresetable=`"true`"><itemName>$($s.name)</itemName></ContentItem></preset>"

        Invoke-RestMethod -Uri "http://${ip}:8090/storePreset" -Method Post -ContentType "application/xml" -Body $body -TimeoutSec 10 -ErrorAction Stop | Out-Null

        Write-Host "$($s.id) - $($s.name): OK" -ForegroundColor Green
    }

    Write-Host "Vsech 6 prikazu uspesne provedeno." -ForegroundColor Green
    curl.exe --max-time 5 "http://${ip}:8090/presets"
}
catch {
    Write-Host "CHYBA: $_" -ForegroundColor Red
}
