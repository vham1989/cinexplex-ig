# Programa UNA publicacion del carrusel navideno. Correr en el SERVIDOR (C:\CLAUDE-PLEX),
# despues de subir las laminas y caption.txt a cinexplex-ig/posts/20261224-navidad.
param([datetime] $Hora = '2026-12-24 18:30')
$ErrorActionPreference = 'Stop'
if ($Hora -le (Get-Date)) { throw "La hora $Hora ya paso" }
$base = 'https://raw.githubusercontent.com/vham1989/cinexplex-ig/main/posts/20261224-navidad'
$dir  = 'C:\CLAUDE-PLEX\state\instagram\2026-12-24-navidad'
$py   = 'C:\Program Files\Python310\python.exe'
$api  = 'C:\CLAUDE-PLEX\scripts\ig_api.py'
$n = '00-portada','01-duro-de-matar','02-el-grinch','03-gremlins','04-el-expreso-polar',
     '05-que-bello-es-vivir','06-el-extrano-mundo-de-jack','07-klaus','08-el-regalo-prometido','09-cierre'
$urls = $n | ForEach-Object { "$base/$_.jpg" }
foreach ($u in $urls) { $null = Invoke-WebRequest $u -Method Head }   # si falta una lamina, corta aca
$null = New-Item -ItemType Directory -Force $dir
Invoke-WebRequest "$base/caption.txt" -OutFile "$dir\caption.txt"
$a = @($api, '--publish', '--caption-file', "$dir\caption.txt") + ($urls | ForEach-Object { '--image-url', $_ })
& $py @a --dry-run
if ($LASTEXITCODE) { throw 'dry-run fallo' }
& $py $api --whoami
if ($LASTEXITCODE) { throw 'token invalido' }
$cmd = '/c ""{0}" {1} > "{2}\publicar.log" 2>&1"' -f $py, ($a -join ' '), $dir
Register-ScheduledTask -TaskName 'CLAUDE-PLEX-IG-Navidad' -Trigger (New-ScheduledTaskTrigger -Once -At $Hora) `
  -Action (New-ScheduledTaskAction -Execute 'cmd.exe' -Argument $cmd) | Out-Null
Get-ScheduledTaskInfo 'CLAUDE-PLEX-IG-Navidad' | Select-Object TaskName, NextRunTime
