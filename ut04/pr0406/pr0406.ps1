$inventarioCrudo = @"
DEV-01 | MAC:00-1A-2B-3C-4D-5E | RAM:512MB | SN:a1b2 | STATUS:ACTIVE
switch_core_02 | MAC:001a.2b3c.4d5f | RAM:2GB | SN:X9Y8Z | STATUS:MAINTENANCE
router-edge-03 | MAC:00-1A-2B-3C-4D-60 | RAM:1024MB | SN:f4e3d2 | STATUS:ACTIVE
core_switch_04 | MAC:00:1a:2b:3c:4d:61 | RAM:4GB | SN:7m8n | STATUS:RETIRED
"@

$lineas = $inventarioCrudo.Split("`n")

$resultado = foreach ($linea in $lineas) {
    $linea = $linea.Trim()
    if ($linea -eq "") {
        continue
    }

    $partes = $linea -split " \| "
    $device = $partes[0].Trim()
    $mac = $partes[1].Trim()
    $ram = $partes[2].Trim()
    $sn = $partes[3].Trim()
    $status = $partes[4].Trim()

    $ram = $ram.Replace("RAM:", "").Trim()
    $status = $status.Replace("STATUS:", "").Trim()

    if ($status -eq "RETIRED") {
        continue
    }

    $device = $device.ToLower().Replace("_", "-")

    $mac = $mac.Replace("MAC:", "").Replace("-", "").Replace(".", "").Replace(":", "").Trim().ToUpper()
    foreach ($i in @(10, 8, 6, 4, 2)) {
        $mac = $mac.Insert($i, ":")
    }

    $sn = $sn.Replace("SN:", "").Trim().ToUpper()
    while ($sn.Length -lt 6) {
        $sn = "0" + $sn
    }

    [PSCustomObject]@{
        Device = $device
        MAC    = $mac
        RAM    = $ram
        SN     = $sn
        Status = $status
    }
}

$resultado | Export-Csv -Path "inventario_red.csv" -Encoding UTF8 -NoTypeInformation