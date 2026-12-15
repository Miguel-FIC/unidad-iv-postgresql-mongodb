$base = "C:\mongo\UnidadIV"
$backups = "$base\backups"
$log = "$base\evidencias\Laboratorio-4.7\registro_respaldos.txt"

New-Item -ItemType Directory -Force $backups | Out-Null
New-Item -ItemType Directory -Force (Split-Path $log) | Out-Null

"REGISTRO DE RESPALDOS - $(Get-Date)" | Out-File $log -Append

# Respaldo PostgreSQL
$cronometro = [System.Diagnostics.Stopwatch]::StartNew()
& "C:\Program Files\PostgreSQL\16\bin\pg_dump.exe" -U postgres -p 5432 -d bdventas -F c -f "$backups\bdventas_backup.dump"
$codigoPG = $LASTEXITCODE
$cronometro.Stop()
$tamanoPG = if (Test-Path "$backups\bdventas_backup.dump") { (Get-Item "$backups\bdventas_backup.dump").Length } else { 0 }
"PostgreSQL | Fecha: $(Get-Date) | Duracion: $($cronometro.Elapsed.TotalSeconds) segundos | Codigo: $codigoPG | Tamano: $tamanoPG bytes | Ubicacion: $backups\bdventas_backup.dump" | Out-File $log -Append

# Respaldo MongoDB
$cronometro = [System.Diagnostics.Stopwatch]::StartNew()
docker exec mongodb-unidad4 mongodump --db BDventas --archive=/tmp/BDventas_backup.gz --gzip
$codigoMongo = $LASTEXITCODE

if ($codigoMongo -eq 0) {
    docker cp mongodb-unidad4:/tmp/BDventas_backup.gz "$backups\BDventas_backup.gz"
    $codigoMongo = $LASTEXITCODE
}
$cronometro.Stop()
$tamanoMongo = if (Test-Path "$backups\BDventas_backup.gz") { (Get-Item "$backups\BDventas_backup.gz").Length } else { 0 }
"MongoDB | Fecha: $(Get-Date) | Duracion: $($cronometro.Elapsed.TotalSeconds) segundos | Codigo: $codigoMongo | Tamano: $tamanoMongo bytes | Ubicacion: $backups\BDventas_backup.gz" | Out-File $log -Append

"Resultado general: $(if ($codigoPG -eq 0 -and $codigoMongo -eq 0) {'EXITOSO'} else {'REVISAR'})" | Out-File $log -Append
Write-Host "Proceso terminado. Registro: $log"
